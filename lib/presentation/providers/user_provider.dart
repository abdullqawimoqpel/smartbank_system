import 'package:smartbank_system/domain/entities/currency.dart';
import 'package:smartbank_system/services/local_storage_service.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/bank_account.dart';
import '../../services/bank_service.dart';
import '../../services/bank_service.dart';
import '../../services/two_factor_auth_service.dart';
import 'account_provider.dart';
import '../../services/biometric_auth_service.dart';
import '../../services/secure_storage_service.dart';
import '../../services/fraud_detection_service.dart';
import '../../services/audit_logger.dart';
import '../../services/audit_report_generator.dart';
import '../../services/sync_manager.dart';
import '../../services/realtime_sync_service.dart';
import '../../core/di/injection.dart';
import '../../domain/entities/audit_log.dart';
import '../../core/error/result.dart';

enum LoginStatus { success, requiresTwoFactor, failure }

class UserProvider extends ChangeNotifier {
  final BankService _bankService = getIt<BankService>();
  final FraudDetectionService _fraudDetectionService = getIt<FraudDetectionService>();
  final AuditLogger _auditLogService = getIt<AuditLogger>();
  final SyncManager _syncManager = getIt<SyncManager>();
  final RealtimeSyncService _realtimeSyncService = getIt<RealtimeSyncService>();
  
  // We still inject AccountProvider because it's tied to Flutter's ChangeNotifier lifecycle
  // and might be recreated or listened to specifically in the widget tree.
  final AccountProvider _accountProvider;
  
  final AuditReportGenerator _reportService = getIt<AuditReportGenerator>();
  final BiometricAuthService _biometricService = getIt<BiometricAuthService>();
  final SecureStorageService _secureStorageService = SecureStorageService();

  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isBiometricEnabled = false;

  UserProvider({
    required AccountProvider accountProvider,
  })  : _accountProvider = accountProvider {
    _loadBiometricStatus();
  }

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;
  bool get isBiometricEnabled => _isBiometricEnabled;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isAuditor => _currentUser?.isAuditor ?? false;
  bool get isCustomer => _currentUser?.isCustomer ?? false;

  Future<void> toggleUserBlock(User targetUser) async {
    if (!isAdmin) return;
    final newState = !targetUser.isBlocked;
    await _bankService.updateUserStatus(targetUser.id, newState);
    
    // Log audit
    await _auditLogService.logAdminAction(
      adminId: _currentUser!.id,
      targetUserId: targetUser.id,
      action: newState ? AuditAction.blockUser : AuditAction.unblockUser,
      details: {'reason': 'Admin blocked user'},
    );
    await loadAllUsers();
  }

  Future<void> changeUserRole(User targetUser, UserRole role) async {
    if (!isAdmin) return;
    await _bankService.updateUserRole(targetUser.id, role);
    await _auditLogService.logAdminAction(
      adminId: _currentUser!.id,
      targetUserId: targetUser.id,
      action: AuditAction.updateUserRole,
      details: {'role': role.name, 'reason': 'Admin changed user role'},
    );
    await loadAllUsers();
  }

  FraudDetectionService get fraudService => _fraudDetectionService;
  AuditLogger get auditService => _auditLogService;
  AuditReportGenerator get reportService => _reportService;

  Future<void> _loadBiometricStatus() async {
    _isBiometricEnabled = await _secureStorageService.isBiometricEnabled();
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool enabled, String password) async {
    if (enabled && _currentUser != null) {
      try {
        final res = await _bankService.login(_currentUser!.username, password);
        if (res is Success) {
          await _secureStorageService.saveCredentials(_currentUser!.username, password);
          await _secureStorageService.setBiometricEnabled(true);
          _isBiometricEnabled = true;
        } else {
           throw Exception('invalid_password');
        }
      } catch (e) {
        throw Exception('invalid_password');
      }
    } else {
      await _secureStorageService.setBiometricEnabled(false);
      await _secureStorageService.clearCredentials();
      _isBiometricEnabled = false;
    }
    notifyListeners();
  }

  Future<Map<String, String?>> getStoredCredentials() async {
    return await _secureStorageService.getCredentials();
  }

  Future<LoginStatus> biometricLogin(String localizedReason) async {
    _setLoading(true);
    _clearError();

    try {
      final isAvailableRes = await _biometricService.isBiometricsAvailable();
      if (isAvailableRes is Failure || (isAvailableRes as Success<bool>).data != true) {
        _setError('biometric_not_supported');
        _setLoading(false);
        return LoginStatus.failure;
      }

      final authenticatedRes = await _biometricService.authenticate();
      if (authenticatedRes is Failure || (authenticatedRes as Success<bool>).data != true) {
        _setError('biometric_failed');
        _setLoading(false);
        return LoginStatus.failure;
      }

      final creds = await _secureStorageService.getCredentials();
      final username = creds['username'];
      final password = creds['password'];

      if (username != null && password != null) {
        return await login(username, password);
      } else {
        _setError('no_credentials_stored');
        _setLoading(false);
        return LoginStatus.failure;
      }
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return LoginStatus.failure;
    }
  }

  List<User> _allUsers = [];
  List<User> get allUsers => List.unmodifiable(_allUsers);

  Future<void> loadAllUsers() async {
    final res = await _bankService.getAllUsers();
    if (res is Success<List<User>>) {
      _allUsers = res.data;
      notifyListeners();
    }
  }

  Future<bool> tryAutoLogin() async {
    final savedUsername = await LocalStorageService.getLoggedInUser();
    if (savedUsername == null) return false;

    final res = await _bankService.getUserByUsername(savedUsername);
    if (res is Failure || res.dataOrNull == null) return false;

    final user = res.dataOrNull!;
    _currentUser = user;
    _accountProvider.setAccounts(user.accounts.cast<BankAccount>());
    await loadAllUsers();

    notifyListeners();
    return true;
  }

  Future<LoginStatus> login(String username, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final res = await _bankService.login(username, password);
      if (res is Failure || res.dataOrNull == null) {
        _setError(res is Failure ? (res as Failure).message : 'invalid_credentials');
        _setLoading(false);
        return LoginStatus.failure;
      }

      final user = res.dataOrNull!;
      final secret = user.twoFactorSecret;
      if (secret != null && secret.isNotEmpty) {
        _setLoading(false);
        return LoginStatus.requiresTwoFactor;
      }

      _currentUser = user;
      _accountProvider.setAccounts(user.accounts.cast<BankAccount>());
      await LocalStorageService.saveLoggedInUser(user.username);
      
      _realtimeSyncService.startListening(user.id);
      
      if (_isBiometricEnabled) {
        await _secureStorageService.saveCredentials(username, password);
      }

      await loadAllUsers();
      _setLoading(false);
      return LoginStatus.success;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return LoginStatus.failure;
    }
  }

  Future<void> performFullSync() async {
    if (_currentUser == null) return;
    _setLoading(true);
    await _syncManager.fullSync();
    _setLoading(false);
  }

  Future<bool> verifyTwoFactorCode(
    String username,
    String password,
    String code,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final res = await _bankService.login(username, password);
      if (res is Failure || res.dataOrNull == null) {
        _setError('Invalid username or password');
        _setLoading(false);
        return false;
      }

      final user = res.dataOrNull!;
      final secret = user.twoFactorSecret;
      if (secret == null || secret.isEmpty) {
        _setError('Two-factor authentication is not enabled');
        _setLoading(false);
        return false;
      }

      final isValid = TwoFactorAuthService.verifyCode(secret, code);
      if (!isValid) {
        _setError('Invalid verification code');
        _setLoading(false);
        return false;
      }

      _currentUser = user;
      _accountProvider.setAccounts(user.accounts.cast<BankAccount>());
      await LocalStorageService.saveLoggedInUser(user.username);
      
      if (_isBiometricEnabled) {
        await _secureStorageService.saveCredentials(username, password);
      }

      await loadAllUsers();
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String password,
    required String email,
    required String accountOwnerName,
    required Currency accountCurrency,
    required int initialBalance,
    String accountType = 'checking',
    double interestRate = 5.0,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final res = await _bankService.register(
        username: username,
        password: password,
        email: email,
        accountOwnerName: accountOwnerName,
        accountCurrency: accountCurrency,
        initialBalance: initialBalance,
        accountType: accountType,
        interestRate: interestRate,
      );

      if (res is Success) {
        _setLoading(false);
        return true;
      } else {
        _setError((res as Failure).message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  void logout() {
    _realtimeSyncService.stopListening();
    _currentUser = null;
    _allUsers = [];
    LocalStorageService.clearLoggedInUser();
    _bankService.logout(); 
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}

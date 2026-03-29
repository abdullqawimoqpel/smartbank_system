import '../domain/entities/bank_account.dart';
import '../domain/entities/currency.dart';
import '../domain/entities/savings_account.dart';
import '../domain/entities/user.dart';
import '../domain/repositories/user_repository.dart';
import '../core/error/result.dart';
import '../core/security_service.dart';
import 'firebase_auth_service.dart';
import 'dart:math';

/// خدمة إدارة البنك (المستخدمين والمصادقة).
class BankService {
  final UserRepository _repository;
  final SecurityService _securityService = SecurityService();
  final FirebaseAuthService _firebaseAuthService;

  BankService(this._repository, this._firebaseAuthService);

  FirebaseAuthService get firebaseAuth => _firebaseAuthService;

  Future<Result<User>> register({
    required String username,
    required String password,
    required String email,
    required String accountOwnerName,
    required Currency accountCurrency,
    required int initialBalance,
    String accountType = 'checking',
    double interestRate = 5.0,
  }) async {
    final existingUserResult = await _repository.getUserByUsername(username);
    if (existingUserResult is Success<User?> && existingUserResult.data != null) {
      return const Failure('Username already exists');
    }

    final userId = _generateUserId();
    final List<BankAccount> accounts = [];

    for (var currency in Currency.values) {
      final isRequestedCurrency = currency == accountCurrency;
      final balance = isRequestedCurrency ? initialBalance : 0;
      final accountNumber = _generateAccountNumber();

      if (accountType == 'savings' && isRequestedCurrency) {
        accounts.add(SavingsAccount(
          id: accountNumber,
          ownerName: accountOwnerName,
          currency: currency,
          createdAt: DateTime.now(),
          balance: balance,
          interestRate: interestRate,
        ));
      } else {
        accounts.add(BankAccount(
          id: accountNumber,
          ownerName: accountOwnerName,
          currency: currency,
          createdAt: DateTime.now(),
          balance: balance,
        ));
      }
    }

    // تجزئة كلمة المرور بشكل آمن باستخدام bcrypt
    final passwordHash = SecurityService.hashPassword(password);

    final user = User(
      id: userId,
      username: username,
      passwordHash: passwordHash,
      passwordSalt: '',
      email: email,
      accounts: accounts,
      createdAt: DateTime.now(),
    );

    final saveResult = await _repository.saveUser(user);
    if (saveResult is Failure) return saveResult as Failure<User>;

    // Create Firebase Auth account in background (non-blocking, offline-safe)
    try {
      await _firebaseAuthService.signUp(email, password);
    } catch (_) {}

    return Success(user);
  }

  Future<Result<User>> login(String username, String password) async {
    final res = await _repository.getUserByUsername(username);
    if (res is Failure) return Failure(res.message);
    
    final user = (res as Success<User?>).data;
    if (user == null) {
      return const Failure('User not found');
    }

    if (user.isBlocked) {
      return const Failure('Account is blocked. Please contact support.');
    }
    
    if (SecurityService.verifyPassword(password, user.passwordHash)) {
      if (user.failedLoginCount > 0) {
        await _repository.updateFailedLoginCount(user.id, 0);
      }

      try {
        await _firebaseAuthService.signIn(user.email, password);
      } catch (_) {}

      return Success(user);
    } else {
      final newCount = user.failedLoginCount + 1;
      await _repository.updateFailedLoginCount(user.id, newCount);
      
      if (newCount >= 5) {
        await _repository.updateUserStatus(user.id, true);
        return const Failure('Too many failed attempts. Account blocked.');
      }
      return const Failure('Invalid username or password');
    }
  }

  Future<void> logout() async {
    try {
      await _firebaseAuthService.signOut();
    } catch (_) {}
  }

  Future<Result<void>> updateUserStatus(String userId, bool isBlocked) async {
    return await _repository.updateUserStatus(userId, isBlocked);
  }

  Future<Result<void>> updateUserRole(String userId, UserRole role) async {
    return await _repository.updateUserRole(userId, role);
  }

  Future<Result<List<User>>> getAllUsers() async {
    return await _repository.getAllUsers();
  }

  Future<Result<User?>> getUserByUsername(String username) async {
    return await _repository.getUserByUsername(username);
  }

  String _generateUserId() {
    return 'user_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
  }

  String _generateAccountNumber() {
    final rand = Random();
    String digits = '';
    for (int i = 0; i < 12; i++) {
       digits += rand.nextInt(10).toString();
    }
    return digits;
  }
}

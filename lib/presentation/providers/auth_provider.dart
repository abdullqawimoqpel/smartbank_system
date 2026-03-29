import 'package:flutter/material.dart';
import '../../domain/entities/currency.dart';
import '../../services/auth_service.dart';
import '../../domain/entities/user.dart';
import '../../core/error/result.dart';

/// مزود حالة المصادقة
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  bool _isAuthenticated = false;

  AuthProvider({required AuthService authService}) : _authService = authService;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _isAuthenticated;
  bool get isAdmin => _currentUser?.role == UserRole.admin;

  /// تهيئة المزود والاستماع للتغييرات
  void init() {
    _authService.authStateChanges.listen((user) {
      _currentUser = user;
      _isAuthenticated = user != null;
      notifyListeners();
    });
  }

  /// تسجيل الدخول
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    final result = await _authService.signInWithEmail(email, password);
    if (result is Success) {
      _currentUser = result.data;
      _isAuthenticated = true;
      _setLoading(false);
      return true;
    } else {
      _error = (result as Failure).message;
      _setLoading(false);
      return false;
    }
  }

  /// تسجيل مستخدم جديد
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
    required Currency currency,
    int initialBalance = 0,
    bool isSavings = false,
    double? interestRate,
  }) async {
    _setLoading(true);
    _clearError();

    final result = await _authService.signUp(
      username: username,
      email: email,
      password: password,
      fullName: fullName,
      currency: currency,
      initialBalance: initialBalance,
      isSavings: isSavings,
      interestRate: interestRate,
    );

    if (result is Success) {
      _currentUser = result.data;
      _isAuthenticated = true;
      _setLoading(false);
      return true;
    } else {
      _error = (result as Failure).message;
      _setLoading(false);
      return false;
    }
  }

  /// تسجيل الخروج
  Future<bool> logout() async {
    _setLoading(true);
    final result = await _authService.signOut();
    _setLoading(false);
    if (result is Success) {
      _currentUser = null;
      _isAuthenticated = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// تغيير كلمة المرور
  Future<bool> changePassword(
      String currentPassword, String newPassword) async {
    _setLoading(true);
    final result =
        await _authService.changePassword(currentPassword, newPassword);
    _setLoading(false);
    return result is Success;
  }

  /// حذف الحساب
  Future<bool> deleteAccount() async {
    _setLoading(true);
    final result = await _authService.deleteAccount();
    _setLoading(false);
    if (result is Success) {
      _currentUser = null;
      _isAuthenticated = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/repositories/hybrid_account_repository.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/fraud_alert.dart';
import '../../core/error/result.dart';

/// مزود حالة لوحة تحكم المسؤول
class AdminProvider extends ChangeNotifier {
  final HybridAccountRepository _repository;

  bool _isLoading = false;
  String? _error;

  int _totalUsers = 0;
  int _activeUsers = 0;
  int _blockedUsers = 0;
  int _totalAccounts = 0;
  int _totalTransactions = 0;
  double _totalBalance = 0;
  int _totalCards = 0;
  int _fraudAlerts = 0;

  List<User> _allUsers = [];
  List<User> _recentUsers = [];
  List<FraudAlert> _recentFraudAlerts = [];
  List<FlSpot> _transactionSpots = [];

  AdminProvider({required HybridAccountRepository repository})
      : _repository = repository;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalUsers => _totalUsers;
  int get activeUsers => _activeUsers;
  int get blockedUsers => _blockedUsers;
  int get totalAccounts => _totalAccounts;
  int get totalTransactions => _totalTransactions;
  double get totalBalance => _totalBalance;
  int get totalCards => _totalCards;
  int get fraudAlerts => _fraudAlerts;

  List<User> get allUsers => _allUsers;
  List<User> get recentUsers => _recentUsers;
  List<FraudAlert> get recentFraudAlerts => _recentFraudAlerts;
  List<FlSpot> get transactionSpots => _transactionSpots;

  /// تحميل جميع بيانات لوحة التحكم
  Future<void> loadDashboardData() async {
    _setLoading(true);
    _clearError();

    try {
      // جلب المستخدمين
      final usersResult = await _repository.getAllUsers();
      if (usersResult is Success) {
        _allUsers = usersResult.data;
        _calculateUserStats();
        _recentUsers = _allUsers.take(5).toList();
      }

      // جلب المعاملات (محاكاة)
      _totalTransactions = _allUsers.fold(
          0,
          (sum, u) =>
              sum + u.accounts.fold(0, (s, a) => s + a.transactions.length));
      _totalBalance = _allUsers.fold(
          0.0, (sum, u) => sum + u.accounts.fold(0.0, (s, a) => s + a.balance));
      _totalAccounts = _allUsers.fold(0, (sum, u) => sum + u.accounts.length);
      _totalCards = 0; // سيتم جلبها لاحقاً
      _fraudAlerts = 0; // سيتم جلبها لاحقاً

      // توليد نقاط الرسم البياني (محاكاة)
      _transactionSpots = List.generate(
          7, (i) => FlSpot(i.toDouble(), (i * 10 + 5).toDouble()));

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  /// تحميل جميع المستخدمين
  Future<void> loadAllUsers() async {
    _setLoading(true);
    final result = await _repository.getAllUsers();
    if (result is Success) {
      _allUsers = result.data;
      _calculateUserStats();
    } else {
      _setError((result as Failure).message);
    }
    _setLoading(false);
  }

  /// تحديث حالة المستخدم (حظر/إلغاء حظر)
  Future<bool> toggleUserBlock(String userId) async {
    final user = _allUsers.firstWhere((u) => u.id == userId);
    final newStatus = !user.isBlocked;
    final result = await _repository.updateUserStatus(userId, newStatus);
    if (result is Success) {
      await loadAllUsers();
      return true;
    }
    return false;
  }

  /// تغيير دور المستخدم
  Future<bool> changeUserRole(String userId, UserRole newRole) async {
    final result = await _repository.updateUserRole(userId, newRole);
    if (result is Success) {
      await loadAllUsers();
      return true;
    }
    return false;
  }

  void _calculateUserStats() {
    _totalUsers = _allUsers.length;
    _activeUsers = _allUsers.where((u) => !u.isBlocked).length;
    _blockedUsers = _totalUsers - _activeUsers;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }
}

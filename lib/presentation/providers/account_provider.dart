//import 'package:flutter/material.dart';
//import '../../domain/entities/bank_account.dart';
//import '../../domain/usecases/deposit_usecase.dart';
//import '../../domain/usecases/withdraw_usecase.dart';
//import '../../domain/repositories/account_repository.dart';
//import '../../domain/repositories/transaction_repository.dart';
//import '../../services/currency_service.dart';
//import '../../core/di/injection.dart';
//import '../../core/error/result.dart';
//
//class AccountProvider extends ChangeNotifier {
//  List<BankAccount> _accounts = [];
//  BankAccount? _currentAccount;
//
//  final AccountRepository _repository = getIt<AccountRepository>();
//  final TransactionRepository _transactionRepo = getIt<TransactionRepository>();
//  final CurrencyService _currencyService = getIt<CurrencyService>();
//
//  late final DepositUseCase _depositUseCase;
//  late final WithdrawUseCase _withdrawUseCase;
//
//  bool _isLoading = false;
//  String? _error;
//
//  AccountProvider() {
//    _depositUseCase = DepositUseCase(_repository, _transactionRepo);
//    _withdrawUseCase = WithdrawUseCase(_repository, _transactionRepo);
//  }
//
//  BankAccount? get account => _currentAccount;
//  List<BankAccount> get allAccounts => List.unmodifiable(_accounts);
//  bool get isLoading => _isLoading;
//  String? get error => _error;
//  AccountRepository get repository => _repository;
//
//  void setAccounts(List<BankAccount> accounts, {String? initialAccountId}) {
//    _accounts = accounts;
//    if (initialAccountId != null) {
//      try {
//        _currentAccount = _accounts.firstWhere((acc) => acc.id == initialAccountId);
//      } catch (_) {
//        _currentAccount = _accounts.isNotEmpty ? _accounts.first : null;
//      }
//    } else if (_accounts.isNotEmpty) {
//      _currentAccount = _accounts.first;
//    }
//
//    _setupAccountListeners();
//    notifyListeners();
//  }
//
//  void setAccount(BankAccount account) {
//    if (!_accounts.contains(account)) {
//      _accounts.add(account);
//    }
//    _currentAccount = account;
//    _setupAccountListeners();
//    notifyListeners();
//  }
//
//  void _setupAccountListeners() {
//    for (var acc in _accounts) {
//      acc.updates.listen((update) {
//        notifyListeners();
//      });
//    }
//  }
//
//  void switchAccount(String accountId) {
//    try {
//      final newAccount = _accounts.firstWhere((acc) => acc.id == accountId);
//      if (_currentAccount != newAccount) {
//        _currentAccount = newAccount;
//        notifyListeners();
//      }
//    } catch (_) {}
//  }
//
//  Future<bool> deposit(int amount) async {
//    if (_currentAccount == null) return false;
//    _setLoading(true);
//    _clearError();
//
//    final result = await _depositUseCase.execute(_currentAccount!, amount);
//    _setLoading(false);
//
//    if (result is Success) {
//      return true;
//    } else {
//      _setError((result as Failure).message);
//      return false;
//    }
//  }
//
//  Future<bool> withdraw(int amount) async {
//    if (_currentAccount == null) return false;
//    _setLoading(true);
//    _clearError();
//
//    final result = await _withdrawUseCase.execute(_currentAccount!, amount);
//    _setLoading(false);
//
//    if (result is Success) {
//      return true;
//    } else {
//      _setError((result as Failure).message);
//      return false;
//    }
//  }
//
//  Future<void> refreshBalance() async {
//    if (_currentAccount == null) return;
//
//    final result = await _repository.getAccountById(_currentAccount!.id);
//    if (result is Success && result.data is BankAccount) {
//       final updatedAccount = result.data as BankAccount;
//       final index = _accounts.indexWhere((a) => a.id == updatedAccount.id);
//       if (index != -1) {
//         _accounts[index] = updatedAccount;
//         if (_currentAccount?.id == updatedAccount.id) {
//           _currentAccount = updatedAccount;
//         }
//       }
//       notifyListeners();
//    }
//  }
//
//  void _setLoading(bool value) {
//    _isLoading = value;
//    notifyListeners();
//  }
//
//  void _setError(String message) {
//    _error = message;
//    notifyListeners();
//  }
//
//  void _clearError() {
//    _error = null;
//  }
//
//  @override
//  void dispose() {
//    for (var acc in _accounts) {
//      acc.dispose();
//    }
//    super.dispose();
//  }
//}

import 'package:flutter/material.dart';
import '../../data/repositories/hybrid_account_repository.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/currency.dart';
import '../../services/currency_service.dart';
import '../../services/fraud_detection_service.dart';
import '../../services/location_service.dart';
import '../../core/error/result.dart';

/// مزود حالة الحساب الحالي والمعاملات
class AccountProvider extends ChangeNotifier {
  final HybridAccountRepository _repository;
  final CurrencyService _currencyService;
  final FraudDetectionService _fraudService;
  final LocationService _locationService;

  AccountEntity? _currentAccount;
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  AccountProvider({
    required HybridAccountRepository repository,
    required CurrencyService currencyService,
    required FraudDetectionService fraudService,
    LocationService? locationService,
  })  : _repository = repository,
        _currencyService = currencyService,
        _fraudService = fraudService,
        _locationService = locationService ?? LocationService();

  AccountEntity? get currentAccount => _currentAccount;
  AccountEntity? get account => _currentAccount; // Alias for compatibility
  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get balance => _currentAccount?.balance ?? 0;
  Currency get currency => _currentAccount?.currency ?? Currency.USD;

  /// تعيين قائمة الحسابات واختيار الأول كحساب نشط
  void setAccounts(List<AccountEntity> accounts) {
    if (accounts.isNotEmpty) {
      _currentAccount = accounts.first;
      _loadTransactions(_currentAccount!.id);
      notifyListeners();
    }
  }

  /// تحديث المعاملات للحساب الحالي
  Future<void> refreshTransactions() async {
    if (_currentAccount != null) {
      await _loadTransactions(_currentAccount!.id);
    }
  }

  /// تحميل حساب معين وجلب معاملاته
  Future<void> loadAccount(String accountId) async {
    _setLoading(true);
    _clearError();

    final result = await _repository.getAccountById(accountId);
    if (result is Success) {
      _currentAccount = result.data;
      await _loadTransactions(accountId);
    } else {
      _error = (result as Failure).message;
    }
    _setLoading(false);
  }

  /// جلب المعاملات
  Future<void> _loadTransactions(String accountId) async {
    final result = await _repository.getTransactions(accountId, limit: 50);
    if (result is Success) {
      _transactions = result.data;
    }
  }

  /// إيداع
  Future<bool> deposit(int amount) async {
    if (_currentAccount == null) return false;
    _setLoading(true);

    final position = await _locationService.getCurrentLocation();
    final address = position != null
        ? await _locationService.getAddressFromLatLng(position)
        : null;

    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch,
      accountId: _currentAccount!.id,
      amount: amount,
      type: 'deposit',
      description: 'Cash deposit',
      latitude: position?.latitude,
      longitude: position?.longitude,
      locationAddress: address,
      timestamp: DateTime.now(),
    );

    final result = await _repository.saveTransaction(transaction);
    if (result is Success) {
      _currentAccount!.deposit(amount);
      _transactions = [transaction, ..._transactions];
      _fraudService.analyzeTransaction(transaction);
      _setLoading(false);
      return true;
    } else {
      _error = (result as Failure).message;
      _setLoading(false);
      return false;
    }
  }

  /// سحب
  Future<bool> withdraw(int amount) async {
    if (_currentAccount == null) return false;
    if (amount > _currentAccount!.balance) {
      _error = 'Insufficient balance';
      notifyListeners();
      return false;
    }
    _setLoading(true);

    final position = await _locationService.getCurrentLocation();
    final address = position != null
        ? await _locationService.getAddressFromLatLng(position)
        : null;

    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch,
      accountId: _currentAccount!.id,
      amount: -amount,
      type: 'withdraw',
      description: 'Cash withdrawal',
      latitude: position?.latitude,
      longitude: position?.longitude,
      locationAddress: address,
      timestamp: DateTime.now(),
    );

    final result = await _repository.saveTransaction(transaction);
    if (result is Success) {
      _currentAccount!.withdraw(amount);
      _transactions = [transaction, ..._transactions];
      _fraudService.analyzeTransaction(transaction);
      _setLoading(false);
      return true;
    } else {
      _error = (result as Failure).message;
      _setLoading(false);
      return false;
    }
  }

  /// تحويل إلى حساب آخر
  Future<bool> transfer(AccountEntity toAccount, int amount,
      {String? description}) async {
    if (_currentAccount == null) return false;
    if (amount > _currentAccount!.balance) {
      _error = 'Insufficient balance';
      notifyListeners();
      return false;
    }
    _setLoading(true);

    // تحويل العملة إذا لزم الأمر
    int finalAmount = amount;
    if (_currentAccount!.currency != toAccount.currency) {
      finalAmount = _currencyService.convertInt(
        amount,
        _currentAccount!.currency,
        toAccount.currency,
      );
    }

    final position = await _locationService.getCurrentLocation();
    final address = position != null
        ? await _locationService.getAddressFromLatLng(position)
        : null;

    final fromTransaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch,
      accountId: _currentAccount!.id,
      amount: -amount,
      type: 'transfer',
      description: description ?? 'Transfer to ${toAccount.ownerName}',
      latitude: position?.latitude,
      longitude: position?.longitude,
      locationAddress: address,
      timestamp: DateTime.now(),
    );

    final toTransaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch + 1,
      accountId: toAccount.id,
      amount: finalAmount,
      type: 'transfer',
      description: description ?? 'Transfer from ${_currentAccount!.ownerName}',
      latitude: position?.latitude,
      longitude: position?.longitude,
      locationAddress: address,
      timestamp: DateTime.now(),
    );

    await _repository.saveTransaction(fromTransaction);
    await _repository.saveTransaction(toTransaction);
    _currentAccount!.withdraw(amount);
    _transactions = [fromTransaction, ..._transactions];
    _fraudService.analyzeTransaction(fromTransaction);
    _setLoading(false);
    return true;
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

import 'package:flutter/material.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../../core/di/injection.dart';
import '../../core/error/result.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository _repository = getIt<TransactionRepository>();
  
  // Notice we now update ShowTransactionsUseCase to take TransactionRepository
  // For backwards compatibility we can also fetch strings or mapping.
  // Actually ShowTransactionsUseCase returns List<String> right now!

  List<String> _transactions = [];
  bool _isLoading = false;
  String? _error;

  TransactionProvider();

  List<String> get transactions => List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadTransactions(AccountEntity account) async {
    _setLoading(true);
    _clearError();

    try {
      final res = await _repository.getTransactions(account.id);
      if (res is Success<List<Transaction>>) {
         _transactions = res.data.map((tx) => tx.description ?? 'No description').toList();
      } else {
         _setError(res.messageOrNull ?? 'Unknown error');
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void addTransaction(String transaction) {
    _transactions.insert(0, transaction);
    notifyListeners();
  }

  void clear() {
    _transactions.clear();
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
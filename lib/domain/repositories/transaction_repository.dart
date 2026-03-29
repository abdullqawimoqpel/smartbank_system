import '../entities/transaction.dart';
import '../../core/error/result.dart';

abstract class TransactionRepository {
  Future<Result<void>> saveTransaction(Transaction transaction);
  Future<Result<List<Transaction>>> getTransactions(String accountId, {int limit = 50});
  Future<Result<int>> getAllTransactionsCount();
  Future<Result<List<Map<String, dynamic>>>> getAllSystemTransactions({int limit = 50});
  Future<Result<void>> performTransfer({
    required String fromAccountId,
    required String toAccountId,
    required int amount,
    required String description,
  });
}

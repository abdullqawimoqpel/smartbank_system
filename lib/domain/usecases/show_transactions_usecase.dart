import '../repositories/transaction_repository.dart';
import '../../core/error/result.dart';
import '../entities/transaction.dart';

class ShowTransactionsUseCase {
  final TransactionRepository _repository;

  ShowTransactionsUseCase(this._repository);

  Future<Result<List<Transaction>>> execute(String accountId) async {
    return await _repository.getTransactions(accountId);
  }
}
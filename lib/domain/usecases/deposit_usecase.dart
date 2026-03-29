import '../entities/bank_account.dart';
import '../entities/transaction.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';
import '../../core/error/result.dart';

class DepositUseCase {
  final AccountRepository _accountRepo;
  final TransactionRepository _transactionRepo;

  DepositUseCase(this._accountRepo, this._transactionRepo);

  Future<Result<void>> execute(BankAccount account, int amount) async {
    if (amount <= 0) return const Failure('Amount must be positive');
    
    try {
      account.deposit(amount);
      
      final transaction = Transaction(
        timestamp: DateTime.now(),
        id: DateTime.now().millisecondsSinceEpoch,
        accountId: account.id,
        amount: amount,
        type: 'deposit',
        description: 'Deposited $amount ${account.currency.code}',
      );
      
      final txResult = await _transactionRepo.saveTransaction(transaction);
      if (txResult is Failure) return txResult;
      
      return await _accountRepo.updateAccountBalance(account.id, account.balance);
    } catch (e) {
       return Failure(e.toString());
    }
  }
}
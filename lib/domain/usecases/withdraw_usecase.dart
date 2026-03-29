import '../entities/bank_account.dart';
import '../entities/transaction.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';
import '../../core/error/result.dart';

class WithdrawUseCase {
  final AccountRepository _accountRepo;
  final TransactionRepository _transactionRepo;

  WithdrawUseCase(this._accountRepo, this._transactionRepo);

  Future<Result<void>> execute(BankAccount account, int amount) async {
    if (amount <= 0) return const Failure('Amount must be positive');
    if (account.balance < amount) return const Failure('Insufficient balance');
    
    try {
      account.withdraw(amount);
      
      final transaction = Transaction(
        id: DateTime.now().millisecondsSinceEpoch,
        accountId: account.id,
        amount: -amount,
        type: 'withdraw',
        description: 'Withdrew $amount ${account.currency.code}',
        timestamp: DateTime.now(),
      );
      
      final txResult = await _transactionRepo.saveTransaction(transaction);
      if (txResult is Failure) return txResult;
      
      return await _accountRepo.updateAccountBalance(account.id, account.balance);
    } catch (e) {
       return Failure(e.toString());
    }
  }
}
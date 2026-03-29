import '../entities/bank_account.dart';
import '../repositories/transaction_repository.dart';
import '../../services/currency_service.dart';
import '../exceptions/currency_mismatch_exception.dart';
import '../../core/error/result.dart';

class TransferUseCase {
  final TransactionRepository _transactionRepo;
  final CurrencyService _currencyService;

  TransferUseCase(this._transactionRepo, this._currencyService);

  Future<Result<void>> execute({
    required BankAccount fromAccount,
    required BankAccount toAccount,
    required int amount,
    bool forceConversion = false,
  }) async {
    if (amount <= 0) return const Failure('Amount must be positive');
    if (fromAccount.balance < amount) return const Failure('Insufficient balance');

    int convertedAmount = amount;
    if (fromAccount.currency != toAccount.currency) {
      convertedAmount = _currencyService.convertInt(
        amount,
        fromAccount.currency,
        toAccount.currency,
      );
      
      if (!forceConversion) {
        return Failure(
          'Currency mismatch',
          error: CurrencyMismatchException(
            originalAmount: amount,
            originalCurrency: fromAccount.currency.symbol,
            convertedAmount: convertedAmount,
            convertedCurrency: toAccount.currency.symbol,
          ),
        );
      }
    }

    final description = 'Self-transfer to ${toAccount.currency.code} account';
    
    return await _transactionRepo.performTransfer(
      fromAccountId: fromAccount.id,
      toAccountId: toAccount.id,
      amount: amount,
      description: description,
    );
  }
}

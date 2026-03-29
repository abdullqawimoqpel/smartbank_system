import '../entities/account_entity.dart';

class DisplayBalanceUseCase {
  String execute(AccountEntity account) {
    return 'Balance: ${account.balance} ${account.currency.code}';
  }
}
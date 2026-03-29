import 'currency.dart';
import 'transaction.dart';

abstract class AccountEntity {
  String id;
  String ownerName;
  Currency currency;
  DateTime createdAt;
  int balance;
  List<Transaction> transactions;

  AccountEntity({
    required this.id,
    required this.ownerName,
    required this.currency,
    required this.createdAt,
    required this.balance,
    this.transactions = const [],
  });

  void deposit(int amount);
  void withdraw(int amount);
  void restoreTransactions(List<Transaction> txs);

  @override
  String toString() => 'Account(id: $id, owner: $ownerName, balance: $balance ${currency.symbol})';
}

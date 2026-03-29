import 'dart:async';
import 'account_entity.dart';
import 'transaction.dart';

class BankAccount extends AccountEntity {
  final StreamController<Transaction> _transactionController = StreamController.broadcast();

  BankAccount({
    required super.id,
    required super.ownerName,
    required super.currency,
    required super.createdAt,
    required super.balance,
    super.transactions,
  });

  Stream<Transaction> get onTransaction => _transactionController.stream;

  @override
  void deposit(int amount) {
    if (amount <= 0) throw ArgumentError('Amount must be positive');
    balance += amount;
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch,
      accountId: id,
      amount: amount,
      type: 'deposit',
      timestamp: DateTime.now(),
    );
    transactions = [...transactions, transaction];
    _transactionController.add(transaction);
  }

  @override
  void withdraw(int amount) {
    if (amount <= 0) throw ArgumentError('Amount must be positive');
    if (amount > balance) throw StateError('Insufficient balance');
    balance -= amount;
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch,
      accountId: id,
      amount: -amount,
      type: 'withdraw',
      timestamp: DateTime.now(),
    );
    transactions = [...transactions, transaction];
    _transactionController.add(transaction);
  }

  @override
  void restoreTransactions(List<Transaction> txs) {
    transactions = txs;
    balance = 0;
    for (var tx in txs) {
      balance += tx.amount;
    }
  }

  void dispose() {
    _transactionController.close();
  }
}

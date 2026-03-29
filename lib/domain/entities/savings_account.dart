import 'bank_account.dart';
class SavingsAccount extends BankAccount {
  double interestRate;

  SavingsAccount({
    required super.id,
    required super.ownerName,
    required super.currency,
    required super.createdAt,
    required super.balance,
    required this.interestRate,
    super.transactions,
  });

  void addInterest() {
    int interest = (balance * interestRate / 100).round();
    deposit(interest);
  }

  int calculateExpectedInterest() {
    return (balance * interestRate / 100).round();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerName': ownerName,
      'currency': currency.name,
      'createdAt': createdAt.toIso8601String(),
      'balance': balance,
      'accountType': 'savings',
      'interestRate': interestRate,
    };
  }
}

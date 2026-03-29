import 'transaction.dart';

class TaxReport {
  final String userId;
  final int year;
  final double totalIncome;
  final double totalExpenses;
  final double netIncome;
  final double taxPayable;
  final List<Transaction> transactions;

  TaxReport({
    required this.userId,
    required this.year,
    required this.totalIncome,
    required this.totalExpenses,
    required this.netIncome,
    required this.taxPayable,
    required this.transactions,
  });
}

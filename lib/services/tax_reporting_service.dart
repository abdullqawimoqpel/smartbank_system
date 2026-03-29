import '../data/repositories/hybrid_account_repository.dart';
import '../domain/entities/transaction.dart';
import '../core/error/result.dart';
import 'export_service.dart';

import '../domain/entities/tax_report.dart';

/// خدمة حساب التقارير الضريبية
class TaxReportingService {
  final HybridAccountRepository _transactionRepository;
  final ExportService _exportService;

  TaxReportingService({
    required HybridAccountRepository transactionRepository,
    required ExportService exportService,
  })  : _transactionRepository = transactionRepository,
        _exportService = exportService;

  Future<TaxReport> generateAnnualTaxReport(String userId, int year) async {
    final startDate = DateTime(year, 1, 1);
    final endDate = DateTime(year, 12, 31);
    final transactions = await _getTransactions(userId, startDate, endDate);

    final income = transactions
        .where((t) => t.type == 'deposit' || t.type == 'transfer_in')
        .fold<double>(0, (sum, t) => sum + t.amount);
    final expenses = transactions
        .where((t) => t.type == 'withdraw' || t.type == 'transfer_out')
        .fold<double>(0, (sum, t) => sum + t.amount.abs());
    final netIncome = income - expenses;
    final tax = _calculateTax(netIncome);

    return TaxReport(
      userId: userId,
      year: year,
      totalIncome: income,
      totalExpenses: expenses,
      netIncome: netIncome,
      taxPayable: tax,
      transactions: transactions,
    );
  }

  double _calculateTax(double netIncome) {
    if (netIncome <= 0) return 0;
    if (netIncome <= 10000) return netIncome * 0.05;
    if (netIncome <= 50000) return 500 + (netIncome - 10000) * 0.10;
    if (netIncome <= 100000) return 4500 + (netIncome - 50000) * 0.15;
    return 12000 + (netIncome - 100000) * 0.20;
  }

  Future<List<Transaction>> _getTransactions(String userId, DateTime start, DateTime end) async {
    final result = await _transactionRepository.getTransactions(userId);
    if (result is Success<List<Transaction>>) {
      return result.data.where((t) => t.timestamp.isAfter(start) && t.timestamp.isBefore(end)).toList();
    }
    return [];
  }
}

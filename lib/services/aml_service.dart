import 'dart:math';
import '../core/error/result.dart';
import '../data/repositories/hybrid_account_repository.dart';
import '../domain/entities/transaction.dart';
import 'fraud_detection_service.dart';
import 'audit_logger.dart';
import '../domain/entities/currency.dart';
import '../domain/entities/aml_report.dart';

/// خدمة مكافحة غسيل الأموال (Anti-Money Laundering)
class AMLService {
  final HybridAccountRepository _transactionRepository;
  final HybridAccountRepository _userRepository;
  final FraudDetectionService _fraudService;
  final AuditLogger _auditLogger;

  AMLService({
    required HybridAccountRepository transactionRepository,
    required HybridAccountRepository userRepository,
    required FraudDetectionService fraudService,
    required AuditLogger auditLogger,
  })  : _transactionRepository = transactionRepository,
        _userRepository = userRepository,
        _fraudService = fraudService,
        _auditLogger = auditLogger;

  Future<AMLReport> analyzeUser(String userId) async {
    final transactions = await _getUserTransactions(userId);
    final alerts = <AMLAlert>[];

    final patternAlert = _analyzeTransactionPattern(transactions);
    if (patternAlert != null) alerts.add(patternAlert);

    for (var tx in transactions) {
      if (await _isSuspiciousCounterparty(tx.accountId)) {
        alerts.add(AMLAlert(
          type: AMLAlertType.suspiciousCounterparty,
          transaction: tx,
          reason: 'Transaction with suspicious counterparty',
        ));
      }
    }

    if (_hasStructuringPattern(transactions)) {
      alerts.add(AMLAlert(
        type: AMLAlertType.structuring,
        reason: 'Possible structuring pattern detected',
      ));
    }

    return AMLReport(
      userId: userId,
      alerts: alerts,
      riskScore: _calculateRiskScore(alerts),
      timestamp: DateTime.now(),
    );
  }

  Future<AMLReport> analyzeTransaction(Transaction transaction) async {
    final userResult = await _userRepository.getUserByUsername(transaction.accountId);
    final alerts = <AMLAlert>[];

    if (transaction.amount > 10000) {
      alerts.add(AMLAlert(
        type: AMLAlertType.largeAmount,
        transaction: transaction,
        reason: 'Transaction amount exceeds threshold',
      ));
    }

    if (userResult is Success && userResult.data != null && userResult.data!.accounts.isNotEmpty && userResult.data!.accounts.first.currency != 'USD') {
      alerts.add(AMLAlert(
        type: AMLAlertType.foreignCurrency,
        transaction: transaction,
        reason: 'Account uses foreign currency',
      ));
    }

    if (await _isHighRiskJurisdiction(transaction.accountId)) {
      alerts.add(AMLAlert(
        type: AMLAlertType.highRiskJurisdiction,
        transaction: transaction,
        reason: 'Transfer to high-risk jurisdiction',
      ));
    }

    return AMLReport(
      userId: transaction.accountId,
      alerts: alerts,
      riskScore: _calculateRiskScore(alerts),
      timestamp: DateTime.now(),
    );
  }

  Future<bool> _isSuspiciousCounterparty(String accountId) async => false;
  Future<bool> _isHighRiskJurisdiction(String accountId) async => false;

  Future<List<Transaction>> _getUserTransactions(String userId) async {
    final result = await _transactionRepository.getTransactions(userId);
    return result is Success<List<Transaction>> ? result.data : [];
  }

  AMLAlert? _analyzeTransactionPattern(List<Transaction> transactions) {
    if (transactions.length < 10) return null;
    final amounts = transactions.map((t) => t.amount.toDouble()).toList();
    final avg = amounts.reduce((a, b) => a + b) / amounts.length;
    final variance = amounts.map((a) => (a - avg) * (a - avg)).reduce((a, b) => a + b) / amounts.length;
    final stdDev = sqrt(variance);
    if (stdDev < avg * 0.1) {
      return AMLAlert(
        type: AMLAlertType.regularPattern,
        reason: 'Unusually regular transaction pattern detected',
      );
    }
    return null;
  }

  bool _hasStructuringPattern(List<Transaction> transactions) {
    final grouped = <DateTime, List<Transaction>>{};
    for (var tx in transactions) {
      final date = DateTime(tx.timestamp.year, tx.timestamp.month, tx.timestamp.day);
      grouped.putIfAbsent(date, () => []).add(tx);
    }
    for (var dayTx in grouped.values) {
      if (dayTx.length > 5) {
        final total = dayTx.fold<double>(0, (sum, t) => sum + t.amount);
        if (total > 8000 && total < 10000) return true;
      }
    }
    return false;
  }

  double _calculateRiskScore(List<AMLAlert> alerts) {
    const weights = {
      AMLAlertType.largeAmount: 25.0,
      AMLAlertType.structuring: 30.0,
      AMLAlertType.suspiciousCounterparty: 40.0,
      AMLAlertType.foreignCurrency: 10.0,
      AMLAlertType.highRiskJurisdiction: 35.0,
      AMLAlertType.regularPattern: 15.0,
    };
    double score = 0;
    for (var alert in alerts) {
      score += weights[alert.type] ?? 10.0;
    }
    return score.clamp(0, 100);
  }
}

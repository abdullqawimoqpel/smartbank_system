import '../domain/entities/transaction.dart';
import '../domain/entities/fraud_alert.dart';
import '../data/repositories/hybrid_account_repository.dart';
import '../core/utils/logger.dart';
import '../core/error/result.dart';
import 'location_service.dart';

/// خدمة كشف الاحتيال باستخدام عدة معايير (موقع، مبلغ، تكرار، وقت)
class FraudDetectionService {
  final HybridAccountRepository _repository;
  final LocationService _locationService;

  static const double _MAX_DISTANCE_KM = 100.0;
  static const int _MAX_AMOUNT_MULTIPLIER = 5;
  static const int _MAX_TRANSACTIONS_PER_HOUR = 10;
  static const int _SUSPICIOUS_TIME_START = 23; // 11 مساءً
  static const int _SUSPICIOUS_TIME_END = 5;   // 5 صباحاً

  FraudDetectionService({
    required HybridAccountRepository repository,
    required LocationService locationService,
  })  : _repository = repository,
        _locationService = locationService;

  /// تحليل معاملة والكشف عن احتمالية الاحتيال
  Future<FraudAlert?> analyzeTransaction(Transaction transaction) async {
    try {
      final recent = await _getRecentTransactions(transaction.accountId);
      // فحص الموقع غير المعتاد
      final locationAlert = await _checkUnusualLocation(transaction, recent);
      if (locationAlert != null) return locationAlert;
      // فحص المبلغ الكبير غير المعتاد
      final amountAlert = _checkUnusualAmount(transaction, recent);
      if (amountAlert != null) return amountAlert;
      // فحص كثافة المعاملات
      final frequencyAlert = _checkTransactionFrequency(transaction, recent);
      if (frequencyAlert != null) return frequencyAlert;
      // فحص الوقت المشبوه
      final timeAlert = _checkSuspiciousTime(transaction);
      if (timeAlert != null) return timeAlert;
      return null;
    } catch (e) {
      AppLogger.e('Error analyzing transaction', error: e);
      return null;
    }
  }

  Future<FraudAlert?> _checkUnusualLocation(
    Transaction transaction,
    List<Transaction> recent,
  ) async {
    if (transaction.latitude == null || transaction.longitude == null) return null;
    final lastTxWithLocation = recent
        .where((t) => t.latitude != null && t.longitude != null)
        .firstOrNull;
    if (lastTxWithLocation != null) {
      final distance = _locationService.calculateDistance(
        lastTxWithLocation.latitude!,
        lastTxWithLocation.longitude!,
        transaction.latitude!,
        transaction.longitude!,
      );
      if (distance > _MAX_DISTANCE_KM) {
        return FraudAlert(
          id: DateTime.now().millisecondsSinceEpoch,
          accountId: transaction.accountId,
          reason: 'Unusual location change',
          amount: transaction.amount.toDouble(),
          latitude: transaction.latitude,
          longitude: transaction.longitude,
          timestamp: DateTime.now(),
          isResolved: false,
        );
      }
    }
    return null;
  }

  FraudAlert? _checkUnusualAmount(
    Transaction transaction,
    List<Transaction> recent,
  ) {
    if (recent.isEmpty) return null;
    final average = recent
        .map((t) => t.amount.abs())
        .reduce((a, b) => a + b) / recent.length;
    if (transaction.amount.abs() > average * _MAX_AMOUNT_MULTIPLIER) {
      return FraudAlert(
        id: DateTime.now().millisecondsSinceEpoch,
        accountId: transaction.accountId,
        reason: 'Unusually large amount',
        amount: transaction.amount.toDouble(),
        timestamp: DateTime.now(),
        isResolved: false,
      );
    }
    return null;
  }

  FraudAlert? _checkTransactionFrequency(
    Transaction transaction,
    List<Transaction> recent,
  ) {
    final oneHourAgo = transaction.timestamp.subtract(const Duration(hours: 1));
    final recentCount = recent
        .where((t) => t.timestamp.isAfter(oneHourAgo))
        .length;
    if (recentCount >= _MAX_TRANSACTIONS_PER_HOUR) {
      return FraudAlert(
        id: DateTime.now().millisecondsSinceEpoch,
        accountId: transaction.accountId,
        reason: 'High transaction frequency',
        amount: transaction.amount.toDouble(),
        timestamp: DateTime.now(),
        isResolved: false,
      );
    }
    return null;
  }

  FraudAlert? _checkSuspiciousTime(Transaction transaction) {
    final hour = transaction.timestamp.hour;
    if (hour >= _SUSPICIOUS_TIME_START || hour <= _SUSPICIOUS_TIME_END) {
      return FraudAlert(
        id: DateTime.now().millisecondsSinceEpoch,
        accountId: transaction.accountId,
        reason: 'Transaction at suspicious time',
        amount: transaction.amount.toDouble(),
        timestamp: DateTime.now(),
        isResolved: false,
      );
    }
    return null;
  }

  Future<List<Transaction>> _getRecentTransactions(String accountId) async {
    final result = await _repository.getTransactions(accountId, limit: 10);
    return result is Success<List<Transaction>> ? result.data : [];
  }

  Future<Result<List<FraudAlert>>> getAlerts() async {
    // TODO: Fetch from actual repository
    return const Success([]);
  }

  Future<Result<void>> resolveAlert(int alertId) async {
    // TODO: Update in actual repository
    return const Success(null);
  }
}

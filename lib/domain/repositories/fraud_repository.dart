import '../entities/fraud_alert.dart';
import '../../core/error/result.dart';

abstract class FraudRepository {
  Future<Result<void>> saveFraudAlert(FraudAlert alert);
  Future<Result<void>> saveFraudAlertEntry(FraudAlert alert);
  Future<Result<List<FraudAlert>>> getFraudAlerts();
  Future<Result<void>> resolveFraudAlert(String alertId);
}

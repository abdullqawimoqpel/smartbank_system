import 'transaction.dart';

enum AMLAlertType {
  largeAmount,
  structuring,
  suspiciousCounterparty,
  foreignCurrency,
  highRiskJurisdiction,
  regularPattern,
}

class AMLAlert {
  final AMLAlertType type;
  final Transaction? transaction;
  final String reason;

  AMLAlert({required this.type, this.transaction, required this.reason});

  Map<String, dynamic> toJson() => {
    'type': type.index,
    'transaction': transaction?.toJson(),
    'reason': reason,
  };

  factory AMLAlert.fromJson(Map<String, dynamic> json) => AMLAlert(
    type: AMLAlertType.values[json['type']],
    transaction: json['transaction'] != null ? Transaction.fromJson(json['transaction']) : null,
    reason: json['reason'],
  );
}

class AMLReport {
  final String userId;
  final List<AMLAlert> alerts;
  final double riskScore;
  final DateTime timestamp;

  AMLReport({
    required this.userId,
    required this.alerts,
    required this.riskScore,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'alerts': alerts.map((a) => a.toJson()).toList(),
    'riskScore': riskScore,
    'timestamp': timestamp.toIso8601String(),
  };

  factory AMLReport.fromJson(Map<String, dynamic> json) => AMLReport(
    userId: json['userId'],
    alerts: (json['alerts'] as List).map((a) => AMLAlert.fromJson(a)).toList(),
    riskScore: (json['riskScore'] as num).toDouble(),
    timestamp: DateTime.parse(json['timestamp']),
  );
}

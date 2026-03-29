class FraudAlert {
  final int id;
  final String accountId;
  final String reason;
  final double? amount;
  final double? latitude;
  final double? longitude;
  final DateTime timestamp;
  final bool isResolved;
  final DateTime? resolvedAt;

  FraudAlert({
    required this.id,
    required this.accountId,
    required this.reason,
    this.amount,
    this.latitude,
    this.longitude,
    required this.timestamp,
    this.isResolved = false,
    this.resolvedAt,
  });

  factory FraudAlert.fromJson(Map<String, dynamic> json) {
    return FraudAlert(
      id: json['id'],
      accountId: json['accountId'],
      reason: json['reason'],
      amount: json['amount']?.toDouble(),
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
      isResolved: json['isResolved'] ?? false,
      resolvedAt: json['resolvedAt'] != null ? DateTime.parse(json['resolvedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'accountId': accountId,
    'reason': reason,
    'amount': amount,
    'latitude': latitude,
    'longitude': longitude,
    'timestamp': timestamp.toIso8601String(),
    'isResolved': isResolved,
    'resolvedAt': resolvedAt?.toIso8601String(),
  };
}

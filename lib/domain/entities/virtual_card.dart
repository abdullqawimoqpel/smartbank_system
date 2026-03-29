class VirtualCard {
  final String id;
  final String accountId;
  final String cardNumber;
  final String cvv;
  final String expiryDate;
  final String cardHolderName;
  final String status; // 'active', 'frozen', 'expired'
  final int colorIndex;
  final String pin;
  final DateTime createdAt;

  VirtualCard({
    required this.id,
    required this.accountId,
    required this.cardNumber,
    required this.cvv,
    required this.expiryDate,
    required this.cardHolderName,
    required this.status,
    this.colorIndex = 0,
    required this.pin,
    required this.createdAt,
  });

  factory VirtualCard.fromJson(Map<String, dynamic> json) {
    return VirtualCard(
      id: json['id'],
      accountId: json['accountId'],
      cardNumber: json['cardNumber'],
      cvv: json['cvv'],
      expiryDate: json['expiryDate'],
      cardHolderName: json['cardHolderName'],
      status: json['status'],
      colorIndex: json['colorIndex'] ?? 0,
      pin: json['pin'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accountId': accountId,
      'cardNumber': cardNumber,
      'cvv': cvv,
      'expiryDate': expiryDate,
      'cardHolderName': cardHolderName,
      'status': status,
      'colorIndex': colorIndex,
      'pin': pin,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  VirtualCard copyWith({
    String? cardNumber,
    String? cvv,
    String? expiryDate,
    String? status,
    String? pin,
  }) {
    return VirtualCard(
      id: id,
      accountId: accountId,
      cardNumber: cardNumber ?? this.cardNumber,
      cvv: cvv ?? this.cvv,
      expiryDate: expiryDate ?? this.expiryDate,
      cardHolderName: cardHolderName,
      status: status ?? this.status,
      colorIndex: colorIndex,
      pin: pin ?? this.pin,
      createdAt: createdAt,
    );
  }

  bool get isActive => status == 'active';
  bool get isFrozen => status == 'frozen';
  bool get isExpired => status == 'expired';
}

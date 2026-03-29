class Beneficiary {
  final String id;
  final String userId;
  final String targetUserId;
  final String? nickname;
  final DateTime createdAt;

  Beneficiary({
    required this.id,
    required this.userId,
    required this.targetUserId,
    this.nickname,
    required this.createdAt,
  });

  factory Beneficiary.fromJson(Map<String, dynamic> json) {
    return Beneficiary(
      id: json['id'],
      userId: json['userId'],
      targetUserId: json['targetUserId'],
      nickname: json['nickname'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'targetUserId': targetUserId,
      'nickname': nickname,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

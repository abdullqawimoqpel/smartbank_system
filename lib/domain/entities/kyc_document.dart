enum KYCDocumentType { nationalId, passport, drivingLicense, proofOfAddress }
enum KYCStatus { pending, approved, rejected, expired }
enum KYCLevel { basic, verified, premium }

class KYCDocument {
  final String id;
  final String userId;
  final KYCDocumentType type;
  final String documentUrl;
  final KYCStatus status;
  final DateTime submittedAt;
  final DateTime? reviewedAt;
  final String? rejectionReason;

  KYCDocument({
    required this.id,
    required this.userId,
    required this.type,
    required this.documentUrl,
    required this.status,
    required this.submittedAt,
    this.reviewedAt,
    this.rejectionReason,
  });

  KYCDocument copyWith({
    KYCStatus? status,
    DateTime? reviewedAt,
    String? rejectionReason,
  }) {
    return KYCDocument(
      id: id,
      userId: userId,
      type: type,
      documentUrl: documentUrl,
      status: status ?? this.status,
      submittedAt: submittedAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'type': type.index,
    'documentUrl': documentUrl,
    'status': status.index,
    'submittedAt': submittedAt.toIso8601String(),
    'reviewedAt': reviewedAt?.toIso8601String(),
    'rejectionReason': rejectionReason,
  };

  factory KYCDocument.fromJson(Map<String, dynamic> json) => KYCDocument(
    id: json['id'],
    userId: json['userId'],
    type: KYCDocumentType.values[json['type']],
    documentUrl: json['documentUrl'],
    status: KYCStatus.values[json['status']],
    submittedAt: DateTime.parse(json['submittedAt']),
    reviewedAt: json['reviewedAt'] != null ? DateTime.parse(json['reviewedAt']) : null,
    rejectionReason: json['rejectionReason'],
  );
}

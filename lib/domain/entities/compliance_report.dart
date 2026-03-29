import 'aml_report.dart';
import 'kyc_document.dart';

class ComplianceReport {
  final String id;
  final String officerId;
  final DateTime startDate;
  final DateTime endDate;
  final int totalAMLAlerts;
  final int highRiskAlerts;
  final int pendingKYC;
  final int approvedKYC;
  final int rejectedKYC;
  final List<AMLReport> alerts;
  final List<KYCDocument> kycSubmissions;
  final DateTime generatedAt;

  ComplianceReport({
    required this.id,
    required this.officerId,
    required this.startDate,
    required this.endDate,
    required this.totalAMLAlerts,
    required this.highRiskAlerts,
    required this.pendingKYC,
    required this.approvedKYC,
    required this.rejectedKYC,
    required this.alerts,
    required this.kycSubmissions,
    required this.generatedAt,
  });
}

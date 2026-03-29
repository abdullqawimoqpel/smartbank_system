import 'package:uuid/uuid.dart';
import 'aml_service.dart';
import 'kyc_service.dart';
import 'audit_logger.dart';
import 'notification_service.dart';
import '../domain/entities/audit_log.dart';

import '../domain/entities/compliance_report.dart';
import '../domain/entities/aml_report.dart';
import '../domain/entities/kyc_document.dart';

/// خدمة مسؤول الامتثال (توليد تقارير الامتثال)
class ComplianceOfficerService {
  final AMLService _amlService;
  final KYCService _kycService;
  final AuditLogger _auditLogger;
  final NotificationService _notificationService;

  ComplianceOfficerService({
    required AMLService amlService,
    required KYCService kycService,
    required AuditLogger auditLogger,
    required NotificationService notificationService,
  })  : _amlService = amlService,
        _kycService = kycService,
        _auditLogger = auditLogger,
        _notificationService = notificationService;

  Future<ComplianceReport> generateComplianceReport({
    required DateTime startDate,
    required DateTime endDate,
    required String officerId,
  }) async {
    final alerts = await _getAMLAlerts(startDate, endDate);
    final kycSubmissions = await _getKYCSubmissions(startDate, endDate);
    
    final report = ComplianceReport(
      id: const Uuid().v4(),
      officerId: officerId,
      startDate: startDate,
      endDate: endDate,
      totalAMLAlerts: alerts.length,
      highRiskAlerts: alerts.where((a) => a.riskScore > 70).length,
      pendingKYC: kycSubmissions.where((k) => k.status == KYCStatus.pending).length,
      approvedKYC: kycSubmissions.where((k) => k.status == KYCStatus.approved).length,
      rejectedKYC: kycSubmissions.where((k) => k.status == KYCStatus.rejected).length,
      alerts: alerts,
      kycSubmissions: kycSubmissions,
      generatedAt: DateTime.now(),
    );
    await _saveReport(report);
    return report;
  }

  Future<List<AMLReport>> _getAMLAlerts(DateTime start, DateTime end) async {
    // In a real app, fetch from repository. For now, returning empty or mocked.
    return [];
  }

  Future<List<KYCDocument>> _getKYCSubmissions(DateTime start, DateTime end) async {
    // In a real app, fetch from repository.
    return [];
  }

  Future<void> _saveReport(ComplianceReport report) async {
    await _auditLogger.log(
      userId: report.officerId,
      action: AuditAction.systemSettingChange, // Assuming a suitable action
      details: {'reportId': report.id, 'type': 'compliance_report'},
    );
  }
}

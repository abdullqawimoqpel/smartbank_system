//import '../domain/entities/fraud_alert.dart';
//import '../core/utils/logger.dart';
//
//enum AuditAction {
//  login,
//  logout,
//  transaction,
//  accountLock,
//  accountUnlock,
//  kycSubmit,
//  kycReview,
//  systemSettingChange,
//}
//
//class AuditLogger {
//  Future<void> log({
//    required String userId,
//    required AuditAction action,
//    Map<String, dynamic>? details,
//  }) async {
//    AppLogger.i('AUDIT: User $userId performed ${action.name}. Details: $details');
//    // Save to persistent audit log
//  }
//
//  Future<void> logFraudAlert(FraudAlert alert) async {
//    AppLogger.w('FRAUD DETECTED: ${alert.reason} on account ${alert.accountId}');
//    await log(
//      userId: alert.accountId,
//      action: AuditAction.systemSettingChange,
//      details: {'reason': alert.reason, 'alertId': alert.id},
//    );
//  }
//
//  Future<void> logTransfer({
//    required String userId,
//    required String fromAccount,
//    required String toAccount,
//    required double amount,
//    required String currency,
//  }) async {
//    AppLogger.i('TRANSFER: User $userId sent $amount $currency from $fromAccount to $toAccount');
//    await log(
//      userId: userId,
//      action: AuditAction.transaction,
//      details: {
//        'from': fromAccount,
//        'to': toAccount,
//        'amount': amount,
//        'currency': currency,
//      },
//    );
//  }
//}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../domain/entities/audit_log.dart';
import '../domain/entities/fraud_alert.dart';
import '../domain/repositories/audit_repository.dart';
import '../core/device/device_info_service.dart';
import '../core/utils/logger.dart';
import '../core/error/result.dart';

/// خدمة تسجيل التدقيق لتسجيل الأحداث الهامة في النظام.
class AuditLogger {
  final AuditRepository _repository;
  final DeviceInfoService _deviceInfo;

  AuditLogger({
    required AuditRepository repository,
    required DeviceInfoService deviceInfo,
  })  : _repository = repository,
        _deviceInfo = deviceInfo;

  /// تسجيل حدث عام.
  Future<void> log({
    required String userId,
    required AuditAction action,
    Map<String, dynamic> details = const {},
    String? adminId,
  }) async {
    try {
      final ipAddress = await _getIpAddress();
      final deviceInfo = await _deviceInfo.getDeviceInfo();

      final log = AuditLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        userId: userId,
        adminId: adminId,
        action: action,
        details: details,
        ipAddress: ipAddress,
        deviceInfo: deviceInfo,
      );

      await _repository.saveAuditLog(log);
      AppLogger.i('Audit log created: ${action.name} for user $userId');
    } catch (e, s) {
      AppLogger.e('Error creating audit log', error: e, stackTrace: s);
    }
  }

  /// تسجيل محاولة تسجيل الدخول.
  Future<void> logLogin(String userId, bool success) async {
    await log(
      userId: userId,
      action: success ? AuditAction.login : AuditAction.loginFailed,
      details: {'success': success},
    );
  }

  /// تسجيل عملية تحويل.
  Future<void> logTransfer({
    required String userId,
    required String fromAccount,
    required String toAccount,
    required double amount,
    required String currency,
  }) async {
    await log(
      userId: userId,
      action: AuditAction.transfer,
      details: {
        'fromAccount': fromAccount,
        'toAccount': toAccount,
        'amount': amount,
        'currency': currency,
      },
    );
  }

  /// تسجيل إجراء إداري.
  Future<void> logAdminAction({
    required String adminId,
    required String targetUserId,
    required AuditAction action,
    Map<String, dynamic> details = const {},
  }) async {
    await log(
      userId: targetUserId,
      adminId: adminId,
      action: action,
      details: details,
    );
  }

  /// تسجيل تنبيه احتيال.
  Future<void> logFraudAlert(FraudAlert alert) async {
    await log(
      userId: alert.accountId,
      action: AuditAction.systemSettingChange,
      details: {
        'fraudAlertId': alert.id,
        'reason': alert.reason,
        'amount': alert.amount,
      },
    );
  }

  Future<String> _getIpAddress() async {
    // في بيئة حقيقية، يمكن الحصول على IP عبر API خارجي.
    return 'unknown';
  }

  /// استرجاع سجلات التدقيق
  Future<Result<List<AuditLog>>> getLogs() async {
    return await _repository.getAuditLogs();
  }
}

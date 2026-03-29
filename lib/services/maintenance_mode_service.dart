import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'notification_service.dart';

/// خدمة إدارة وضع الصيانة (عن بعد عبر Firebase Remote Config)
class MaintenanceModeService {
  final FirebaseRemoteConfig _remoteConfig;
  final FlutterSecureStorage _storage;
  final NotificationService _notificationService;

  MaintenanceModeService({
    required FirebaseRemoteConfig remoteConfig,
    required FlutterSecureStorage storage,
    required NotificationService notificationService,
  })  : _remoteConfig = remoteConfig,
        _storage = storage,
        _notificationService = notificationService;

  /// التحقق من وضع الصيانة (أولاً من Remote Config، ثم التجاوز المحلي)
  Future<bool> isMaintenanceMode() async {
    try {
      final isRemoteMaintenance = _remoteConfig.getBool('maintenance_mode');
      final localOverride = await _getLocalOverride();
      return localOverride ?? isRemoteMaintenance;
    } catch (e) {
      return false;
    }
  }

  /// الحصول على رسالة الصيانة
  Future<String?> getMaintenanceMessage() async {
    try {
      return _remoteConfig.getString('maintenance_message');
    } catch (e) {
      return 'System is under maintenance. Please try again later.';
    }
  }

  /// الحصول على وقت انتهاء الصيانة
  Future<DateTime?> getMaintenanceEndTime() async {
    try {
      final endTimeStr = _remoteConfig.getString('maintenance_end');
      if (endTimeStr.isEmpty) return null;
      return DateTime.parse(endTimeStr);
    } catch (e) {
      return null;
    }
  }

  /// تفعيل وضع الصيانة (للمسؤول)
  Future<void> enableMaintenanceMode(String reason, {DateTime? endTime}) async {
    await _setLocalOverride(true);
    await _notificationService.sendLocalNotification(
      title: 'Maintenance Mode Enabled',
      body: 'System maintenance: $reason',
      channelId: 'security_channel',
    );
  }

  /// تعطيل وضع الصيانة
  Future<void> disableMaintenanceMode() async {
    await _setLocalOverride(null);
  }

  Future<bool?> _getLocalOverride() async {
    final value = await _storage.read(key: 'maintenance_override');
    if (value == null) return null;
    return value == 'true';
  }

  Future<void> _setLocalOverride(bool? value) async {
    if (value == null) {
      await _storage.delete(key: 'maintenance_override');
    } else {
      await _storage.write(key: 'maintenance_override', value: value.toString());
    }
  }
}

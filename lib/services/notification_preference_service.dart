import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// خدمة إدارة تفضيلات الإشعارات (تفعيل/تعطيل أنواع محددة)
class NotificationPreferenceService {
  final FlutterSecureStorage _storage;

  NotificationPreferenceService({required FlutterSecureStorage storage}) : _storage = storage;

  Future<void> setPreference(String userId, NotificationType type, bool enabled) async {
    final prefs = await getPreferences(userId);
    prefs[type.name] = enabled;
    await _storage.write(key: 'notif_prefs_$userId', value: jsonEncode(prefs));
  }

  Future<Map<String, bool>> getPreferences(String userId) async {
    final data = await _storage.read(key: 'notif_prefs_$userId');
    if (data == null) return _getDefaults();
    return Map<String, bool>.from(jsonDecode(data));
  }

  Future<bool> isEnabled(String userId, NotificationType type) async {
    final prefs = await getPreferences(userId);
    return prefs[type.name] ?? true;
  }

  Map<String, bool> _getDefaults() {
    return {
      NotificationType.transaction.name: true,
      NotificationType.security.name: true,
      NotificationType.marketing.name: false,
      NotificationType.system.name: true,
    };
  }
}

enum NotificationType { transaction, security, marketing, system }

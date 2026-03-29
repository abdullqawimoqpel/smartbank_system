//import '../core/utils/logger.dart';
//
//class NotificationService {
//  Future<void> sendLocalNotification({
//    required String title,
//    required String body,
//    String? channelId,
//  }) async {
//    AppLogger.i('NOTIFICATION [${channelId ?? 'default'}]: $title - $body');
//    // Integration with flutter_local_notifications could go here
//  }
//}


import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// خدمة الإشعارات المحلية (لإظهار الإشعارات داخل التطبيق).
class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications;

  NotificationService() : _notifications = FlutterLocalNotificationsPlugin() {
    _initialize();
  }

  void _initialize() {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    _notifications.initialize(settings);
  }

  /// إرسال إشعار محلي فوري.
  Future<void> sendLocalNotification({
    required String title,
    required String body,
    String? payload,
    String channelId = 'transactions_channel',
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId == 'security_channel' ? 'Security Alerts' : 'Transactions',
      importance:
          channelId == 'security_channel' ? Importance.max : Importance.high,
      priority: channelId == 'security_channel'
          ? Priority.high
          : Priority.defaultPriority,
    );

    const iosDetails = DarwinNotificationDetails();
    final platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecond,
      title,
      body,
      platformDetails,
      payload: payload,
    );
  }

  /// إرسال إشعار مجدول.
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
    String channelId = 'transactions_channel',
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId == 'security_channel' ? 'Security Alerts' : 'Transactions',
      importance:
          channelId == 'security_channel' ? Importance.max : Importance.high,
    );
    const iosDetails = DarwinNotificationDetails();
    final platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.schedule(
      id,
      title,
      body,
      scheduledTime,
      platformDetails,
      payload: payload,
    );
  }

  /// إلغاء إشعار محدد.
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  /// إلغاء جميع الإشعارات.
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}

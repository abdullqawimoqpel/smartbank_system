import 'package:firebase_messaging/firebase_messaging.dart';
import '../core/utils/logger.dart';
import 'notification_service.dart';

/// مدير إشعارات Push باستخدام Firebase Cloud Messaging
class PushNotificationManager {
  final FirebaseMessaging _fcm;
  final NotificationService _notificationService;

  PushNotificationManager({
    required FirebaseMessaging fcm,
    required NotificationService notificationService,
  })  : _fcm = fcm,
        _notificationService = notificationService;

  Future<void> initialize() async {
    // طلب الإذن
    final settings = await _fcm.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      AppLogger.i('Push notifications authorized');
      
      // معالجة الرسائل في المقدمة
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _notificationService.sendLocalNotification(
          title: message.notification?.title ?? 'New Message',
          body: message.notification?.body ?? '',
          channelId: 'push_channel',
        );
      });

      // الحصول على التوكن
      final token = await _fcm.getToken();
      AppLogger.i('FCM Token: $token');
      // TODO: إرسال التوكن إلى الخادم
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:kiddo_shared/services/push_notification_service.dart';
import 'package:kiddo_shared/services/logger.dart';

/// Thin facade over [PushNotificationService] for local notifications and
/// device-token sync. All Firebase Messaging is handled exclusively by
/// [PushNotificationService] to avoid duplicate listeners.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static bool _localInitialized = false;

  /// Initialize local notifications only (no Firebase Messaging).
  /// Firebase Messaging is initialized by [PushNotificationService].
  static Future<void> initialize() async {
    if (_localInitialized || kIsWeb) return;

    try {
      await _localNotifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      _localInitialized = true;
    } catch (e) {
      Logger.warning('Local notifications init skipped: $e');
    }
  }

  static int _notificationId = 0;

  /// Show a local notification (in-app reward feedback).
  static Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_localInitialized) return;
    try {
      _notificationId++;
      await _localNotifications.show(
        _notificationId,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'kiddo_updates',
            'KidDo Updates',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: payload,
      );
    } catch (e) {
      Logger.error('Failed to show local notification: $e');
    }
  }

  /// Sync the current FCM token with the backend.
  /// Delegates to [PushNotificationService] which owns the token.
  static Future<void> syncDeviceToken() async {
    try {
      final pushService = PushNotificationService();
      if (pushService.isInitialized && pushService.fcmToken != null) {
        await pushService.registerToken();
      }
    } catch (e) {
      Logger.warning('Failed to sync notification token: $e');
    }
  }
}

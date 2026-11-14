import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/models/app_notification.dart';
import 'package:kiddo_shared/services/notification_inbox_service.dart';
import 'package:kiddo_shared/services/push_notification_service.dart';

void main() {
  setUp(() {
    ApiService.setToken(null);
    NotificationInboxService.instance.reset();
  });

  group('AppNotification', () {
    test('parses the inbox payload', () {
      final item = AppNotification.fromJson({
        'id': 'n1',
        'category': 'task_new',
        'title': 'New quest',
        'body': 'Read for 20 minutes',
        'data': {'taskId': 't1', 'deep_link': 'kiddo://task-journey'},
        'readAt': null,
        'createdAt': '2026-11-14T10:00:00.000Z',
      });

      expect(item.id, 'n1');
      expect(item.category, 'task_new');
      expect(item.title, 'New quest');
      expect(item.body, 'Read for 20 minutes');
      expect(item.data['taskId'], 't1');
      expect(item.deepLink, 'kiddo://task-journey');
      expect(item.isRead, isFalse);
      expect(item.createdAt.toUtc(), DateTime.utc(2026, 11, 14, 10));
    });

    test('missing optional fields stay safe', () {
      final item = AppNotification.fromJson({
        'id': 'n2',
        'category': 'system',
        'title': 'Hello',
      });

      expect(item.body, '');
      expect(item.data, isEmpty);
      expect(item.deepLink, isNull);
      expect(item.readAt, isNull);
      expect(item.isRead, isFalse);
      expect(item.createdAt.millisecondsSinceEpoch, 0);
    });
  });

  test('signed-out inbox calls do not hit the API', () async {
    expect(ApiService.hasToken, isFalse);
    expect(await NotificationInboxService.instance.refreshUnreadCount(), 0);
    expect(NotificationInboxService.instance.unreadCount.value, 0);
  });

  test('reset clears a stale badge from the previous account', () {
    NotificationInboxService.instance.unreadCount.value = 7;
    NotificationInboxService.instance.reset();
    expect(NotificationInboxService.instance.unreadCount.value, 0);
  });

  test('notification routes fall back to the category', () {
    expect(
      PushNotificationService.routeForNotification(category: 'task_approved'),
      '/task-journey',
    );
    expect(
      PushNotificationService.routeForNotification(category: 'unknown'),
      isNull,
    );
    expect(
      PushNotificationService.routeForNotification(
        deepLink: 'kiddo://shop',
        category: 'system',
      ),
      '/shop',
    );
  });
}

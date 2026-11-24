import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_shared/services/push_notification_service.dart';

void main() {
  group('PushNotificationService.routeFromDeepLink', () {
    test('accepts allowlisted app and bare routes', () {
      expect(
        PushNotificationService.routeFromDeepLink('kiddo://task-journey'),
        '/task-journey',
      );
      expect(
        PushNotificationService.routeFromDeepLink(
          'https://kid-do.app/school?x=1',
        ),
        '/school',
      );
      expect(
        PushNotificationService.routeFromDeepLink('/daily-journey'),
        '/daily-journey',
      );
    });

    test('rejects unknown routes instead of navigating anywhere', () {
      expect(
        PushNotificationService.routeFromDeepLink(
          'https://evil.example/account',
        ),
        isNull,
      );
      expect(
        PushNotificationService.routeFromDeepLink('kiddo://store-item-detail'),
        isNull,
      );
    });

    test('falls back to an allowlisted route based on category', () {
      expect(
        PushNotificationService.routeFromDeepLink(
          'https://evil.example/whatever',
          category: 'task_approved',
        ),
        '/task-journey',
      );
      expect(
        PushNotificationService.routeFromDeepLink(null, category: 'unknown'),
        isNull,
      );
    });
  });
}

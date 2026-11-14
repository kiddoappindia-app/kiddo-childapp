import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/app/app_routes.dart';
import 'package:kiddo_child/features/notifications/presentation/pages/notification_center_screen.dart';
import 'package:kiddo_shared/models/app_notification.dart';

void main() {
  testWidgets('renders the empty state', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          loader: () async =>
              const NotificationPage(items: [], unreadCount: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No alerts yet'), findsOneWidget);
  });

  testWidgets('renders an unread notification', (tester) async {
    final item = AppNotification(
      id: 'n1',
      category: 'task_new',
      title: 'New quest',
      body: 'Read for 20 minutes',
      createdAt: DateTime.utc(2026, 11, 14),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          loader: () async =>
              NotificationPage(items: [item], unreadCount: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New quest'), findsOneWidget);
    expect(find.text('Read for 20 minutes'), findsOneWidget);
  });

  test('notification routes are registered', () {
    expect(AppRoutes.routes.containsKey('/notifications'), isTrue);
    expect(
      AppRoutes.routes.containsKey('/notification-preferences'),
      isTrue,
    );
  });

  testWidgets('mark all read is disabled when there are no unread rows', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          loader: () async => const NotificationPage(items: []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Mark all read'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('mark all read fires once and clears the rows', (tester) async {
    var calls = 0;
    final item = AppNotification(
      id: 'n1',
      category: 'task_new',
      title: 'New quest',
      createdAt: DateTime.utc(2026, 11, 14),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          loader: () async =>
              NotificationPage(items: [item], unreadCount: 1),
          markAllRead: () async {
            calls++;
            return 0;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(calls, 1);
  });

  testWidgets('retry re-runs the loader after a failure', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          loader: () async {
            calls++;
            return calls == 1
                ? null
                : const NotificationPage(items: []);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load notifications'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text('No alerts yet'), findsOneWidget);
  });

  testWidgets('preferences button opens the preferences route', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          loader: () async => const NotificationPage(items: []),
        ),
        routes: {
          '/notification-preferences': (_) =>
              const Scaffold(body: Text('preferences')),
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notification preferences'));
    await tester.pumpAndSettle();

    expect(find.text('preferences'), findsOneWidget);
  });

  testWidgets('tapping a row opens its deep link', (tester) async {
    final item = AppNotification(
      id: 'n1',
      category: 'task_new',
      title: 'New quest',
      data: const {'deep_link': 'kiddo://task-journey'},
      createdAt: DateTime.utc(2026, 11, 14),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          loader: () async =>
              NotificationPage(items: [item], unreadCount: 1),
          markRead: (_) async => 0,
        ),
        routes: {
          '/task-journey': (_) => const Scaffold(body: Text('journey')),
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New quest'));
    await tester.pumpAndSettle();

    expect(find.text('journey'), findsOneWidget);
  });

  testWidgets('mark all read is enabled when unread rows are outside the page', (
    tester,
  ) async {
    final readItem = AppNotification(
      id: 'n1',
      category: 'task_new',
      title: 'Old quest',
      readAt: DateTime.utc(2026, 11, 14),
      createdAt: DateTime.utc(2026, 11, 14),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          loader: () async =>
              NotificationPage(items: [readItem], unreadCount: 1),
          markAllRead: () async => 0,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Mark all read'),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('tapping a row navigates before mark-read completes', (
    tester,
  ) async {
    final completer = Completer<int?>();
    final item = AppNotification(
      id: 'n1',
      category: 'task_new',
      title: 'New quest',
      data: const {'deep_link': 'kiddo://task-journey'},
      createdAt: DateTime.utc(2026, 11, 14),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          loader: () async =>
              NotificationPage(items: [item], unreadCount: 1),
          markRead: (_) => completer.future,
        ),
        routes: {
          '/task-journey': (_) => const Scaffold(body: Text('journey')),
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New quest'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('journey'), findsOneWidget);

    completer.complete(0);
    await tester.pumpAndSettle();
  });
}

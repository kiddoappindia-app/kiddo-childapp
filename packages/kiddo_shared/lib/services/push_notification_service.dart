import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../api/api_service.dart';
import '../api/endpoints.dart';
import 'event_bus.dart';
import 'local_cache.dart';
import 'logger.dart';
import 'notification_inbox_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  Logger.info('[PushNotification] Background message received: ${message.messageId}');
}

typedef PushDeepLinkHandler = void Function(String route);

class PushNotificationService extends ChangeNotifier {
  static final PushNotificationService _instance = PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  /// The app installs this after it owns a Navigator. Only routes returned by
  /// [routeFromDeepLink] are ever dispatched.
  static PushDeepLinkHandler? onNavigate;
  static String? _pendingRoute;

  /// Routes that exist in the child app and are safe to open from a push.
  static const Set<String> allowedDeepLinkRoutes = {
    '/child-dashboard',
    '/school',
    '/games',
    '/shop',
    '/settings',
    '/task-journey',
    '/achievements-v2',
    '/streaks',
    '/leaderboard',
    '/notifications',
    '/pet-care',
    '/virtual-home',
    '/world-map',
    '/daily-journey',
    '/event-participation',
    '/quest-map',
    '/store-v2',
    '/avatar-studio',
    '/inventory',
  };

  static const Map<String, String> _categoryRoutes = {
    'task_completed': '/task-journey',
    'task_approved': '/task-journey',
    'task_rejected': '/task-journey',
    'task_new': '/task-journey',
    'task_reminder': '/task-journey',
    'reward_approved': '/shop',
    'reward_rejected': '/shop',
    'reward_redeemed': '/shop',
    'achievement_unlocked': '/achievements-v2',
    'low_wallet': '/shop',
    'daily_summary': '/daily-journey',
    'weekly_summary': '/streaks',
    'reminder': '/notifications',
    'system': '/notifications',
  };

  /// Resolves a raw deep link (`kiddo://task-journey`, a full https URL, or a
  /// bare `/route`) to an allowlisted app route. Unknown targets fall back to
  /// a route inferred from the notification category, or return null.
  static String? routeFromDeepLink(String? raw, {String? category}) {
    final value = raw?.trim();
    if (value != null && value.isNotEmpty) {
      String path = '';
      final uri = Uri.tryParse(value);
      if (uri != null) {
        if (uri.scheme == 'kiddo' || uri.scheme == 'kiddochild') {
          path = uri.host.isNotEmpty ? '/${uri.host}${uri.path}' : uri.path;
        } else if (uri.hasScheme) {
          path = uri.path;
        } else {
          path = uri.path.isNotEmpty ? uri.path : value.split('?').first;
        }
      }
      if (path.isNotEmpty) {
        var route = path.startsWith('/') ? path : '/$path';
        while (route.length > 1 && route.endsWith('/')) {
          route = route.substring(0, route.length - 1);
        }
        if (allowedDeepLinkRoutes.contains(route)) return route;
      }
    }
    return _categoryRoutes[category];
  }

  static void queuePendingRoute(String route) {
    if (allowedDeepLinkRoutes.contains(route)) _pendingRoute = route;
  }

  static String? takePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }

  bool _authenticated = false;

  FirebaseMessaging? _messagingInstance;
  FirebaseMessaging? get _messaging {
    if (!_isFirebaseAvailable) return null;
    return _messagingInstance ??= FirebaseMessaging.instance;
  }

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
  final EventBus _eventBus = EventBus();
  final LocalCache _cache = LocalCache();
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  bool _initialized = false;
  bool _permissionsGranted = false;

  String? get fcmToken => _fcmToken;
  bool get isInitialized => _initialized;
  bool get permissionsGranted => _permissionsGranted;

  StreamSubscription<RemoteMessage>? _foregroundSubscription;

  static const Map<String, String> _categoryTitles = {
    'task_completed': 'Task Completed',
    'task_approved': 'Task Approved',
    'task_rejected': 'Task Rejected',
    'task_new': 'New Task',
    'task_reminder': 'Task Reminder',
    'reward_approved': 'Reward Approved',
    'reward_rejected': 'Reward Rejected',
    'reward_redeemed': 'Reward Redeemed',
    'achievement_unlocked': 'Achievement Unlocked',
    'low_wallet': 'Low Balance',
    'daily_summary': 'Daily Summary',
    'weekly_summary': 'Weekly Summary',
    'reminder': 'Reminder',
    'system': 'System Update',
  };

  Future<void> initialize() async {
    if (_initialized) return;

    if (!_isFirebaseAvailable) {
      Logger.info('[PushNotification] Firebase not initialized. Skipping.');
      return;
    }

    try {
      final messaging = _messaging;
      if (messaging == null) return;

      // Initialize local notifications
      await _localNotifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );

      // Android: create the default channel before FCM can deliver to it
      // (must match com.google.firebase.messaging.default_notification_channel_id).
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        try {
          await _localNotifications
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.createNotificationChannel(
            const AndroidNotificationChannel(
              'kiddo_updates',
              'KidDo Updates',
              description: 'Task, reward and approval notifications from KidDo.',
              importance: Importance.max,
            ),
          );
        } catch (e) {
          Logger.warning('[PushNotification] Channel creation skipped: $e');
        }
      }

      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        criticalAlert: false,
        carPlay: false,
        announcement: false,
      );

      _permissionsGranted = true;

      _fcmToken = await messaging.getToken();

      messaging.onTokenRefresh.listen((token) {
        _fcmToken = token;
        if (_authenticated) _registerToken(token);
        notifyListeners();
      });

      PushNotificationService.registerBackgroundHandler();

      _foregroundSubscription = FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationOpened);

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationOpened(initialMessage);
      }

      _initialized = true;

      // Auth restoration and FCM initialization race during startup. Whichever
      // completes last registers the token exactly once.
      if (_authenticated && _fcmToken != null) {
        await _registerToken(_fcmToken!);
      }
      notifyListeners();
    } catch (e) {
      Logger.error('[PushNotification] Initialization error: $e');
    }
  }

  /// Marks the current session as authenticated. Safe to call before
  /// [initialize]: the token is registered as soon as FCM is ready.
  ///
  /// The network call is fire-and-forget so a slow FCM/API round-trip never
  /// delays a child login or dashboard transition.
  Future<void> setAuthenticated(bool value) async {
    _authenticated = value;
    if (!value || !_initialized) return;
    unawaited(_registerCurrentToken());
  }

  Future<void> _registerCurrentToken() async {
    try {
      _fcmToken ??= await _messaging?.getToken();
      final token = _fcmToken;
      if (token != null && token.isNotEmpty) {
        await _registerToken(token);
      }
    } catch (e) {
      Logger.warning('[PushNotification] Token registration skipped: $e');
    }
  }

  /// Removes the device token from the server (best effort), deletes the
  /// Firebase token and clears cached notification state for the next child.
  Future<void> unregisterToken() async {
    _authenticated = false;
    _pendingRoute = null;
    try {
      await ApiService.delete(Endpoints.notificationUnregister);
    } catch (e) {
      Logger.warning('[PushNotification] Server token unregister skipped: $e');
    }
    try {
      await _messaging?.deleteToken();
    } catch (e) {
      Logger.warning('[PushNotification] Firebase token delete skipped: $e');
    }
    _fcmToken = null;
    try {
      await _localNotifications.cancelAll();
    } catch (_) {
      // Local notification plugin may not be initialized on this platform.
    }
    await _cache.remove('notifications');
    notifyListeners();
  }

  /// Clears in-app notification history when a different child signs in.
  Future<void> resetSessionState() async {
    await _cache.remove('notifications');
    notifyListeners();
  }

  void _handleForegroundMessage(RemoteMessage message) {
    Logger.info('[PushNotification] Foreground message: ${message.messageId}');

    final data = message.data;
    final category = data['category'] ?? 'system';
    final title = _categoryTitles[category] ?? message.notification?.title ?? 'Notification';
    final body = message.notification?.body ?? data['body'] ?? '';

    // Show local notification for foreground messages
    _showLocalNotification(title: title, body: body);

    _eventBus.emit(EventType.notificationNew, data: {
      'id': message.messageId,
      'category': category,
      'title': title,
      'body': body,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
    });

    _cacheNotification(message);
    unawaited(NotificationInboxService.instance.refreshUnreadCount());
  }

  void _handleNotificationOpened(RemoteMessage message) {
    Logger.info('[PushNotification] Notification opened: ${message.messageId}');

    final data = message.data;
    final deepLink = data['deep_link'];
    final category = data['category'];

    _eventBus.emit(EventType.notificationNew, data: {
      'id': message.messageId,
      'category': category,
      'deepLink': deepLink,
      'data': data,
      'opened': true,
    });

    if (deepLink != null) {
      _navigateToDeepLink(deepLink, category: category);
    } else if (category != null) {
      _navigateToDeepLink('', category: category);
    }

    unawaited(NotificationInboxService.instance.refreshUnreadCount());
  }

  /// Resolves a notification-center row to an allowlisted app route.
  static String? routeForNotification({String? deepLink, String? category}) =>
      routeFromDeepLink(deepLink, category: category);

  void _navigateToDeepLink(String deepLink, {String? category}) {
    final route = routeFromDeepLink(deepLink, category: category);
    if (route == null) {
      Logger.warning('[PushNotification] Ignoring non-allowlisted link');
      return;
    }

    final handler = onNavigate;
    if (handler == null) {
      // The app has not installed its navigator yet (cold start).
      queuePendingRoute(route);
      return;
    }

    try {
      handler(route);
    } catch (e) {
      Logger.warning('[PushNotification] Deep link dispatch failed: $e');
      queuePendingRoute(route);
    }
  }

  void _cacheNotification(RemoteMessage message) {
    final data = message.data;
    final notification = {
      'id': message.messageId,
      'category': data['category'] ?? 'system',
      'title': message.notification?.title ?? data['title'] ?? '',
      'body': message.notification?.body ?? data['body'] ?? '',
      'data': data,
      'receivedAt': DateTime.now().toIso8601String(),
      'read': false,
    };

    final cached = _cache.get<List>('notifications') ?? [];
    cached.insert(0, notification);
    if (cached.length > 100) cached.removeLast();
    _cache.put('notifications', cached, ttl: const Duration(days: 7));
  }

  static int _localNotificationId = 0;

  /// Show a local notification (used for foreground FCM messages and in-app rewards).
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      _localNotificationId++;
      await _localNotifications.show(
        _localNotificationId,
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
      Logger.error('[PushNotification] Failed to show local notification: $e');
    }
  }

  /// Public method to show a local notification (in-app reward feedback).
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    await _showLocalNotification(title: title, body: body, payload: payload);
  }

  Future<void> _registerToken(String token) async {
    try {
      await ApiService.post(
        Endpoints.notificationsRegister,
        body: {
          'notificationToken': token,
          'platform': defaultTargetPlatform.name,
        },
      );
    } catch (e) {
      Logger.warning('[PushNotification] Failed to register token: $e');
    }
  }

  Future<void> registerToken() async {
    await setAuthenticated(true);
  }

  /// Registers the FCM background message handler. Call once from bootstrap
  /// (before runApp) so notifications are handled when the app is terminated.
  static void registerBackgroundHandler() {
    try {
      if (Firebase.apps.isEmpty) return;
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    } catch (e) {
      Logger.warning('[PushNotification] Background handler registration skipped: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    final messaging = _messaging;
    if (messaging == null) return;
    try {
      await messaging.unsubscribeFromTopic(topic);
      Logger.info('[PushNotification] Unsubscribed from topic: $topic');
    } catch (e) {
      Logger.warning('[PushNotification] Failed to unsubscribe from $topic: $e');
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    final messaging = _messaging;
    if (messaging == null) return;
    try {
      await messaging.subscribeToTopic(topic);
      Logger.info('[PushNotification] Subscribed to topic: $topic');
    } catch (e) {
      Logger.warning('[PushNotification] Failed to subscribe to $topic: $e');
    }
  }

  Future<void> subscribeToFamilyTopics(String familyId) async {
    await subscribeToTopic('family_$familyId');
  }

  Future<void> unsubscribeFromFamilyTopics(String familyId) async {
    await unsubscribeFromTopic('family_$familyId');
  }

  Future<void> markNotificationRead(String notificationId) async {
    _eventBus.emit(EventType.notificationRead, data: {'notificationId': notificationId});
  }

  List<Map<String, dynamic>> getCachedNotifications() {
    final cached = _cache.get<List>('notifications');
    if (cached == null) return [];
    return cached.cast<Map<String, dynamic>>();
  }

  int getUnreadCount() {
    final notifications = getCachedNotifications();
    return notifications.where((n) => n['read'] != true).length;
  }

  @override
  void dispose() {
    _foregroundSubscription?.cancel();
    super.dispose();
  }
}

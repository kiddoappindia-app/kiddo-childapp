import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:kiddo_child/app/app_providers.dart';
import 'package:kiddo_child/app/app.dart';
import 'package:kiddo_child/generated/firebase_options.dart';
import 'package:kiddo_shared/services/notification_service.dart';
import 'package:kiddo_shared/services/push_notification_service.dart';

/// Boots notifications after the first frame so permission prompts or a slow
/// FCM token fetch can never block app startup. Safe on web/desktop — the
/// services self-detect when Firebase is unavailable and skip.
Future<void> _initNotifications() async {
  try {
    await PushNotificationService().initialize();
    await NotificationService.initialize();
  } catch (e) {
    if (kDebugMode) debugPrint('[Bootstrap] Notification init skipped: $e');
  }
}

Future<void> bootstrapApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    if (kDebugMode) debugPrint('[Bootstrap] dotenv load skipped: $e');
  }

  // Single Firebase initialization point for the entire app.
  // Kid login is code/PIN/QR based and does not need Firebase.
  // On web we skip Firebase entirely; on mobile it enables push + parent paths.
  if (!kIsWeb) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      // Must be registered before runApp so FCM messages are handled when the
      // app is backgrounded or terminated.
      PushNotificationService.registerBackgroundHandler();
    } catch (e) {
      // Child login is code/PIN based and does not require Firebase. Never
      // abort before runApp: a missing/unsupported Firebase config must
      // degrade to "Firebase unavailable" instead of a blank app.
      if (kDebugMode) debugPrint('[Bootstrap] Firebase init skipped: $e');
    }
  }

  runApp(
    AppProviders.wrap(child: const KiddoChildApp()),
  );

  // Fire-and-forget: never blocks the first frame.
  unawaited(_initNotifications());
}

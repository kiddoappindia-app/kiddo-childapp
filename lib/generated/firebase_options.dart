import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static const String _webApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'AIzaSyDXgFUY795C_7iYV7CnBeOVpo2T2yHI3fM',
  );
  static const String _webAuthDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
    defaultValue: 'kiddoapp-india.firebaseapp.com',
  );
  static const String _webProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'kiddoapp-india',
  );
  static const String _webStorageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
    defaultValue: 'kiddoapp-india.firebasestorage.app',
  );
  static const String _webMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
    defaultValue: '16467957516',
  );
  static const String _webAppId = String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '1:16467957516:web:235e7d46b5f74803c99b29',
  );
  static const String _webMeasurementId = String.fromEnvironment(
    'FIREBASE_MEASUREMENT_ID',
    defaultValue: 'G-3VZZP31681',
  );

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for iOS in this project.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for macOS in this project.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for Windows in this project.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for Linux in this project.',
        );
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for Fuchsia in this project.',
        );
    }
  }

  static final FirebaseOptions web = FirebaseOptions(
    apiKey: _webApiKey,
    appId: _webAppId,
    messagingSenderId: _webMessagingSenderId,
    projectId: _webProjectId,
    authDomain: _webAuthDomain,
    storageBucket: _webStorageBucket,
    measurementId: _webMeasurementId.isNotEmpty ? _webMeasurementId : null,
  );

  static final FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCekWn-Wmx57EhW5dqiQuKnEyIdXDbAQMo',
    appId: '1:16467957516:android:f072ab756ac7c10dc99b29',
    messagingSenderId: '16467957516',
    projectId: 'kiddoapp-india',
    storageBucket: 'kiddoapp-india.firebasestorage.app',
  );
}

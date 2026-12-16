import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();

  static String get environment =>
      dotenv.env['APP_ENV'] ?? 'development';

  static bool get isDevelopment {
    final env = environment.toLowerCase();
    return env == 'development' || env == 'dev';
  }

  static bool get isProduction {
    final env = environment.toLowerCase();
    return env == 'production' || env == 'prod';
  }

  /// Release channel this build belongs to: `normal` or `beta`.
  /// Set at build time: flutter build apk --dart-define=APP_CHANNEL=beta
  static const String channel = String.fromEnvironment(
    'APP_CHANNEL',
    defaultValue: 'normal',
  );

  /// API base URL. Read from .env with compile-time override and sensible defaults.
  /// Override at build time: flutter run --dart-define=API_BASE_URL=https://...
  static String get apiBaseUrl {
    // 1. Compile-time override (highest priority)
    const compileTime = String.fromEnvironment('API_BASE_URL');
    if (compileTime.isNotEmpty) return compileTime;

    // 2. .env file override
    final envUrl = dotenv.env['API_BASE_URL'];
    if (envUrl != null && envUrl.isNotEmpty) return envUrl;

    // 3. Environment-based defaults
    return 'https://kiddo-backend-950978285173.asia-south1.run.app/api/v1';
  }

  /// WebSocket URL. Derived from API base URL or overridden via .env.
  static String get socketUrl {
    // 1. .env override
    final envUrl = dotenv.env['SOCKET_URL'];
    if (envUrl != null && envUrl.isNotEmpty) return envUrl;

    // 2. Derive from API base URL
    return apiBaseUrl.replaceAll('/api/v1', '');
  }

  /// Firebase project ID for client-side config.
  static String get firebaseProjectId =>
      dotenv.env['FIREBASE_PROJECT_ID'] ?? 'kiddoapp-india';

  /// Public site that hosts the app downloads and the release manifest.
  static String get siteUrl {
    const compileTime = String.fromEnvironment('SITE_URL');
    if (compileTime.isNotEmpty) return compileTime;

    final envUrl = dotenv.env['SITE_URL'];
    if (envUrl != null && envUrl.isNotEmpty) return envUrl;

    return 'https://kiddoapp.in';
  }

  /// Release manifest used by the in-app update check. Published by the web app
  /// (`npm run apps:sync` regenerates it with every build).
  static String get appReleasesUrl {
    const compileTime = String.fromEnvironment('APP_RELEASES_URL');
    if (compileTime.isNotEmpty) return compileTime;

    final envUrl = dotenv.env['APP_RELEASES_URL'];
    if (envUrl != null && envUrl.isNotEmpty) return envUrl;

    return '$siteUrl/app-releases.json';
  }
}

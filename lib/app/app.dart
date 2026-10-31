import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/constants/app_identifiers.dart';
import 'package:kiddo_shared/services/push_notification_service.dart';
import 'package:kiddo_shared/theme/quest_atlas_theme.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/app_update_watcher.dart';
import 'package:kiddo_child/app/app_routes.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';

class KiddoChildApp extends StatefulWidget {
  const KiddoChildApp({super.key});

  @override
  State<KiddoChildApp> createState() => _KiddoChildAppState();
}

class _KiddoChildAppState extends State<KiddoChildApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    PushNotificationService.onNavigate = _openPushRoute;
    // A cold-start notification can arrive before the first frame. Flush it
    // once the Navigator exists and the session has been restored.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pending = PushNotificationService.takePendingRoute();
      if (pending != null) _openPushRoute(pending);
    });
  }

  void _openPushRoute(String route) {
    if (!mounted) {
      PushNotificationService.queuePendingRoute(route);
      return;
    }
    final navigator = _navigatorKey.currentState;
    if (navigator == null || !navigator.mounted) {
      PushNotificationService.queuePendingRoute(route);
      return;
    }
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isLoggedIn) return;
    navigator.pushNamed(route);
  }

  @override
  void dispose() {
    PushNotificationService.onNavigate = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KidDo!',
      debugShowCheckedModeBanner: false,
      theme: QuestAtlasTheme.lightTheme,
      darkTheme: QuestAtlasTheme.darkTheme,
      themeMode: ThemeMode.light,
      themeAnimationCurve: KidTokens.ease,
      themeAnimationDuration: KidTokens.durationNormal,
      navigatorKey: _navigatorKey,
      initialRoute: AppRoutes.splash,
      routes: AppRoutes.routes,
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Page not found')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'This screen is not available yet.\n(${settings.name ?? 'unknown'})',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
      // Checks the published release manifest after the first frame and offers
      // the newest build when the device is behind.
      builder: (context, child) => _AuthSessionWatcher(
        navigatorKey: _navigatorKey,
        child: AppUpdateWatcher(
          appId: AppIdentifiers.child,
          navigatorKey: _navigatorKey,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Returns to the login screen whenever the session ends — the settings/dashboard
/// log out, an expired refresh token or a 401 all funnel through [AuthProvider].
class _AuthSessionWatcher extends StatefulWidget {
  const _AuthSessionWatcher({required this.navigatorKey, required this.child});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<_AuthSessionWatcher> createState() => _AuthSessionWatcherState();
}

class _AuthSessionWatcherState extends State<_AuthSessionWatcher> {
  AuthProvider? _auth;
  bool _wasLoggedIn = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!identical(auth, _auth)) {
      _auth?.removeListener(_handleAuthChanged);
      _auth = auth..addListener(_handleAuthChanged);
      _wasLoggedIn = auth.isLoggedIn;
    }
  }

  void _handleAuthChanged() {
    final auth = _auth;
    if (auth == null) return;

    final isLoggedIn = auth.isLoggedIn;
    if (_wasLoggedIn && !isLoggedIn) {
      final navigator = widget.navigatorKey.currentState;
      if (navigator != null && navigator.mounted) {
        navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
      }
    } else if (!_wasLoggedIn && isLoggedIn) {
      // A notification opened during login is deferred until the new session
      // exists; deliver it exactly once now.
      final pending = PushNotificationService.takePendingRoute();
      final navigator = widget.navigatorKey.currentState;
      if (pending != null && navigator != null && navigator.mounted) {
        navigator.pushNamed(pending);
      }
    }
    _wasLoggedIn = isLoggedIn;
  }

  @override
  void dispose() {
    _auth?.removeListener(_handleAuthChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

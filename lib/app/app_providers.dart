import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/theme/theme_engine.dart';
import 'package:kiddo_shared/theme/theme_manager.dart';
import 'package:kiddo_shared/services/connectivity_service.dart';
import 'package:kiddo_shared/services/event_bus.dart';
import 'package:kiddo_shared/services/local_cache.dart';
import 'package:kiddo_shared/services/socket_manager.dart';
import 'package:kiddo_shared/services/offline_queue_manager.dart';
import 'package:kiddo_shared/services/sync_manager.dart';
import 'package:kiddo_shared/services/push_notification_service.dart';
import 'package:kiddo_shared/services/notification_inbox_service.dart';
import 'package:kiddo_shared/services/session_manager.dart';
import 'package:kiddo_shared/services/device_presence_service.dart';
import 'package:kiddo_shared/services/background_sync_service.dart';
import 'package:kiddo_shared/services/security_service.dart';
import 'package:kiddo_shared/services/monitoring_service.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/wallet_provider.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/store_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_inventory_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_shop_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_studio_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/shop_provider.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_child/features/school/presentation/controllers/school_provider.dart';
import 'package:kiddo_child/features/tasks/presentation/controllers/child_task_provider.dart';
import 'package:kiddo_child/features/store/presentation/controllers/child_store_provider.dart';
import 'package:kiddo_child/features/achievements/presentation/controllers/child_achievement_provider.dart';
import 'package:kiddo_child/features/streaks/presentation/controllers/child_streak_provider.dart';
import 'package:kiddo_child/features/avatar/data/repositories/avatar_repository.dart';

class AppProviders {
  AppProviders._();

  static Widget wrap({required Widget child}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeEngine()),
        ChangeNotifierProvider(create: (_) => ThemeManager()),
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
        ChangeNotifierProvider(create: (_) => EventBus()),
        ChangeNotifierProvider(create: (_) => LocalCache()),
        ChangeNotifierProvider(create: (_) => SocketManager()),
        ChangeNotifierProvider(create: (_) => OfflineQueueManager()),
        ChangeNotifierProvider(create: (_) => SyncManager()),
        ChangeNotifierProvider(create: (_) => PushNotificationService()),
        ChangeNotifierProvider(create: (_) => SessionManager()),
        ChangeNotifierProvider(create: (_) => DevicePresenceService()),
        ChangeNotifierProvider(create: (_) => BackgroundSyncService()),
        ChangeNotifierProvider(create: (_) => SecurityService()),
        ChangeNotifierProvider(create: (_) => MonitoringService()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => StoreProvider()),
        ChangeNotifierProvider(create: (_) => ShopProvider()),
        ChangeNotifierProvider(create: (_) => AvatarInventoryProvider()),
        ChangeNotifierProvider(create: (ctx) => AvatarProvider(ctx.read<AuthProvider>())),
        ChangeNotifierProvider(create: (ctx) => AvatarStudioProvider(ctx.read<AuthProvider>())),
        ChangeNotifierProvider(create: (ctx) => AvatarShopProvider(ctx.read<AuthProvider>())),
        ChangeNotifierProvider(create: (_) => SchoolProvider()),
        ChangeNotifierProvider(
          create: (ctx) => GamificationProvider(
            ctx.read<AuthProvider>(),
            ctx.read<WalletProvider>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => ChildTaskProvider()),
        ChangeNotifierProvider(create: (_) => ChildStoreProvider()),
        ChangeNotifierProvider(create: (_) => ChildAchievementProvider()),
        ChangeNotifierProvider(create: (_) => ChildStreakProvider()),
      ],
      child: _SessionScopedReset(child: child),
    );
  }
}

/// Clears every child-scoped provider and static cache when the AuthProvider
/// session key changes (login, logout, or a different child on this device).
class _SessionScopedReset extends StatefulWidget {
  const _SessionScopedReset({required this.child});

  final Widget child;

  @override
  State<_SessionScopedReset> createState() => _SessionScopedResetState();
}

class _SessionScopedResetState extends State<_SessionScopedReset> {
  AuthProvider? _auth;
  String? _sessionKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final auth = context.read<AuthProvider>();
    if (identical(auth, _auth)) return;

    _auth?.removeListener(_handleAuthChanged);
    _auth = auth..addListener(_handleAuthChanged);
    _sessionKey = auth.sessionKey;
    if (_sessionKey != null) {
      unawaited(context.read<PushNotificationService>().setAuthenticated(true));
    }
  }

  void _handleAuthChanged() {
    final auth = _auth;
    if (auth == null) return;

    final next = auth.sessionKey;
    if (next == _sessionKey) return;

    final hadSession = _sessionKey != null;
    _sessionKey = next;
    if (!hadSession && next == null) return;

    _resetChildScopedState(loggedIn: next != null);
  }

  void _resetChildScopedState({required bool loggedIn}) {
    // Every provider that caches server data for one child must be cleared.
    context.read<GamificationProvider>().reset();
    context.read<AvatarProvider>().reset();
    context.read<AvatarStudioProvider>().reset();
    context.read<AvatarInventoryProvider>().reset();
    context.read<AvatarShopProvider>().reset();
    context.read<ChildStoreProvider>().reset();
    context.read<ChildTaskProvider>().reset();
    context.read<ChildAchievementProvider>().reset();
    context.read<ChildStreakProvider>().reset();
    context.read<SchoolProvider>().reset();
    context.read<WalletProvider>().reset();
    context.read<StoreProvider>().reset();

    AvatarRepository.clearCache();
    unawaited(context.read<LocalCache>().clear());

    NotificationInboxService.instance.reset();

    final push = context.read<PushNotificationService>();
    unawaited(push.resetSessionState());
    if (loggedIn) {
      unawaited(push.setAuthenticated(true));
    }
  }

  @override
  void dispose() {
    _auth?.removeListener(_handleAuthChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

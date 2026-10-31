import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'connectivity_service.dart';
import 'sync_manager.dart';
import 'offline_queue_manager.dart';
import 'push_notification_service.dart';
import 'session_manager.dart';
import 'device_presence_service.dart';
import 'local_cache.dart';

class BackgroundSyncService extends ChangeNotifier {
  static final BackgroundSyncService _instance = BackgroundSyncService._internal();
  factory BackgroundSyncService() => _instance;
  BackgroundSyncService._internal();

  final ConnectivityService _connectivity = ConnectivityService();
  final SyncManager _syncManager = SyncManager();
  final OfflineQueueManager _offlineQueue = OfflineQueueManager();
  final PushNotificationService _pushService = PushNotificationService();
  final SessionManager _sessionManager = SessionManager();
  final DevicePresenceService _presenceService = DevicePresenceService();
  final LocalCache _cache = LocalCache();

  Timer? _backgroundTimer;
  Timer? _tokenRefreshTimer;
  Timer? _presenceTimer;
  bool _isActive = false;
  bool _initialized = false;
  DateTime? _lastBackgroundSync;
  int _syncCount = 0;

  bool get isActive => _isActive;
  DateTime? get lastBackgroundSync => _lastBackgroundSync;
  int get syncCount => _syncCount;

  static const MethodChannel _channel = MethodChannel('com.kiddo/background_sync');

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    _setupBackgroundChannel();
    _startPeriodicTasks();
  }

  void _setupBackgroundChannel() {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onBackgroundFetch':
          await _performBackgroundSync();
          break;
        case 'onAppBackground':
          await _onAppBackground();
          break;
        case 'onAppForeground':
          await _onAppForeground();
          break;
      }
    });
  }

  void _startPeriodicTasks() {
    _backgroundTimer?.cancel();
    _backgroundTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      if (_connectivity.isConnected) {
        _performBackgroundSync();
      }
    });

    _tokenRefreshTimer?.cancel();
    _tokenRefreshTimer = Timer.periodic(const Duration(minutes: 30), (_) {
      _refreshToken();
    });

    _presenceTimer?.cancel();
    _presenceTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _updatePresence();
    });
  }

  Future<void> _performBackgroundSync() async {
    if (!_connectivity.isConnected) return;

    try {
      _isActive = true;
      _lastBackgroundSync = DateTime.now();
      _syncCount++;
      notifyListeners();

      await _offlineQueue.processQueue();
      await _syncManager.syncNow();
      await _pushService.registerToken();

      _cache.setLastSyncTime('background', DateTime.now());
    } catch (e) {
      if (kDebugMode) debugPrint('[BackgroundSync] Error: $e');
    } finally {
      _isActive = false;
      notifyListeners();
    }
  }

  Future<void> _refreshToken() async {
    try {
      final sessionInfo = _sessionManager.getSessionInfo();
      if (sessionInfo['state'] == 'authenticated') {
        await _sessionManager.refreshAccessToken();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[BackgroundSync] Token refresh error: $e');
    }
  }

  Future<void> _updatePresence() async {
    try {
      await _presenceService.reportPresence(isOnline: true);
    } catch (e) {
      if (kDebugMode) debugPrint('[BackgroundSync] Presence update error: $e');
    }
  }

  Future<void> _onAppBackground() async {
    if (kDebugMode) debugPrint('[BackgroundSync] App went to background');
    await _presenceService.reportPresence(isOnline: true);
  }

  Future<void> _onAppForeground() async {
    if (kDebugMode) debugPrint('[BackgroundSync] App came to foreground');
    if (_connectivity.isConnected) {
      await _performBackgroundSync();
    }
    await _presenceService.reportPresence(isOnline: true);
  }

  Future<void> syncNow() async {
    await _performBackgroundSync();
  }

  Future<void> forceTokenRefresh() async {
    await _refreshToken();
  }

  Map<String, dynamic> getStats() {
    return {
      'isActive': _isActive,
      'lastBackgroundSync': _lastBackgroundSync?.toIso8601String(),
      'syncCount': _syncCount,
      'connectivityState': _connectivity.state.name,
      'syncState': _syncManager.state.name,
      'pendingQueue': _offlineQueue.pendingCount,
    };
  }

  @override
  void dispose() {
    _backgroundTimer?.cancel();
    _tokenRefreshTimer?.cancel();
    _presenceTimer?.cancel();
    super.dispose();
  }
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import '../api/api_service.dart';
import '../api/endpoints.dart';
import '../storage/secure_storage.dart';
import '../storage/encrypted_shared_prefs.dart';
import 'event_bus.dart';
import 'socket_manager.dart';
import 'local_cache.dart';
import 'offline_queue_manager.dart';
import 'push_notification_service.dart';

enum SessionState {
  uninitialized,
  loading,
  authenticated,
  expired,
  error,
}

class SessionManager extends ChangeNotifier {
  static final SessionManager _instance = SessionManager._internal();
  factory SessionManager() => _instance;
  SessionManager._internal();

  final EventBus _eventBus = EventBus();
  final SocketManager _socketManager = SocketManager();
  final LocalCache _cache = LocalCache();
  final OfflineQueueManager _offlineQueue = OfflineQueueManager();
  final PushNotificationService _pushService = PushNotificationService();
  final EncryptedSharedPreferences _encryptedPrefs = EncryptedSharedPreferences();

  SessionState _state = SessionState.uninitialized;
  String? _accessToken;
  String? _refreshToken;
  String? _userId;
  String? _familyId;
  String? _userRole;
  DateTime? _tokenExpiresAt;
  Timer? _refreshTimer;

  SessionState get state => _state;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  String? get userId => _userId;
  String? get familyId => _familyId;
  String? get userRole => _userRole;
  bool get isAuthenticated => _state == SessionState.authenticated;
  bool get isParent => _userRole == 'parent';
  bool get isChild => _userRole == 'child';

  Stream<SessionState> get stateStream => _stateController.stream;
  final _stateController = StreamController<SessionState>.broadcast();

  Future<void> initialize() async {
    _updateState(SessionState.loading);

    try {
      await _restoreSession();
    } catch (e) {
      if (kDebugMode) debugPrint('[SessionManager] Initialization error: $e');
      _updateState(SessionState.error);
    }
  }

  Future<void> _restoreSession() async {
    _accessToken = await SecureStorage.readToken();
    _refreshToken = await SecureStorage.readRefreshToken();
    _userId = await _encryptedPrefs.getString('user_id');
    _familyId = await _encryptedPrefs.getString('family_id');
    _userRole = await _encryptedPrefs.getString('user_role');

    if (_accessToken == null || _refreshToken == null) {
      _updateState(SessionState.expired);
      return;
    }

    final expiresAtStr = await _encryptedPrefs.getString('token_expires_at');
    if (expiresAtStr != null) {
      _tokenExpiresAt = DateTime.parse(expiresAtStr);
      if (_tokenExpiresAt!.isBefore(DateTime.now())) {
        final refreshed = await refreshAccessToken();
        if (!refreshed) {
          _updateState(SessionState.expired);
          return;
        }
      }
    }

    ApiService.setToken(_accessToken!);
    _scheduleTokenRefresh();

    await _initializeInfrastructure();
    _updateState(SessionState.authenticated);
  }

  Future<void> _initializeInfrastructure() async {
    await _cache.initialize();
    await _offlineQueue.initialize();
    await _pushService.initialize();

    _socketManager.initialize(_accessToken!, familyId: _familyId);
    _socketManager.connect();

    if (_familyId != null) {
      _socketManager.joinFamilyRoom(_familyId!);
      await _pushService.subscribeToFamilyTopics(_familyId!);
    }

    await _pushService.registerToken();
    await _offlineQueue.processQueue();
  }

  Future<bool> refreshAccessToken() async {
    if (_refreshToken == null) return false;

    try {
      final response = await ApiService.post(
        Endpoints.authRefresh,
        body: {'refreshToken': _refreshToken},
      );

      if (response != null && response['data'] != null) {
        final data = response['data'];
        _accessToken = data['accessToken'];
        _refreshToken = data['refreshToken'];
        _tokenExpiresAt = DateTime.parse(data['expiresAt']);

        await SecureStorage.saveToken(_accessToken!);
        await SecureStorage.saveRefreshToken(_refreshToken!);
        await _encryptedPrefs.setString('token_expires_at', _tokenExpiresAt!.toIso8601String());

        ApiService.setToken(_accessToken!);
        _socketManager.updateAuthToken(_accessToken!);
        _scheduleTokenRefresh();

        _eventBus.emit(EventType.sessionRefreshed);
        return true;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[SessionManager] Token refresh failed: $e');
    }

    _eventBus.emit(EventType.sessionExpired);
    return false;
  }

  void _scheduleTokenRefresh() {
    _refreshTimer?.cancel();
    if (_tokenExpiresAt == null) return;

    final refreshAt = _tokenExpiresAt!.subtract(const Duration(minutes: 5));
    final delay = refreshAt.difference(DateTime.now());

    if (delay.isNegative) {
      refreshAccessToken();
    } else {
      _refreshTimer = Timer(delay, () {
        refreshAccessToken();
      });
    }
  }

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required DateTime expiresAt,
    required String userId,
    required String familyId,
    required String role,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _tokenExpiresAt = expiresAt;
    _userId = userId;
    _familyId = familyId;
    _userRole = role;

    await SecureStorage.saveToken(accessToken);
    await SecureStorage.saveRefreshToken(refreshToken);
    await _encryptedPrefs.setString('user_id', userId);
    await _encryptedPrefs.setString('family_id', familyId);
    await _encryptedPrefs.setString('user_role', role);
    await _encryptedPrefs.setString('token_expires_at', expiresAt.toIso8601String());

    ApiService.setToken(accessToken);
    _scheduleTokenRefresh();

    await _initializeInfrastructure();
    _updateState(SessionState.authenticated);
  }

  Future<void> logout() async {
    try {
      if (_refreshToken != null) {
        await ApiService.post(
          '/auth/logout',
          body: {'refreshToken': _refreshToken},
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[SessionManager] Logout API error: $e');
    }

    await _clearSession();
  }

  Future<void> _clearSession() async {
    _refreshTimer?.cancel();
    _socketManager.disconnect();
    await _pushService.unsubscribeFromFamilyTopics(_familyId ?? '');
    await SecureStorage.clearAuth();
    await _encryptedPrefs.remove('user_id');
    await _encryptedPrefs.remove('family_id');
    await _encryptedPrefs.remove('user_role');
    await _encryptedPrefs.remove('token_expires_at');
    await _cache.clear();
    await _offlineQueue.removeCompleted();

    _accessToken = null;
    _refreshToken = null;
    _userId = null;
    _familyId = null;
    _userRole = null;
    _tokenExpiresAt = null;

    _updateState(SessionState.expired);
  }

  void _updateState(SessionState newState) {
    if (_state == newState) return;
    _state = newState;
    _stateController.add(newState);
    notifyListeners();
  }

  Map<String, dynamic> getSessionInfo() {
    return {
      'state': _state.name,
      'userId': _userId,
      'familyId': _familyId,
      'role': _userRole,
      'hasAccessToken': _accessToken != null,
      'hasRefreshToken': _refreshToken != null,
      'tokenExpiresAt': _tokenExpiresAt?.toIso8601String(),
      'socketConnected': _socketManager.isConnected,
    };
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _stateController.close();
    super.dispose();
  }
}

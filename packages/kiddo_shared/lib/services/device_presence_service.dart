import 'dart:async';
import 'package:flutter/foundation.dart';
import '../api/api_service.dart';
import '../api/endpoints.dart';
import 'event_bus.dart';
import 'socket_manager.dart';
import 'connectivity_service.dart';

class DevicePresenceService extends ChangeNotifier {
  static final DevicePresenceService _instance = DevicePresenceService._internal();
  factory DevicePresenceService() => _instance;
  DevicePresenceService._internal();

  final EventBus _eventBus = EventBus();
  final SocketManager _socketManager = SocketManager();
  final ConnectivityService _connectivity = ConnectivityService();

  Timer? _heartbeatTimer;
  Timer? _presenceCheckTimer;
  bool _isOnline = false;
  String? _deviceId;
  String? _currentUserId;
  DateTime? _lastSeenAt;
  Map<String, dynamic>? _deviceInfo;

  final Map<String, Map<String, dynamic>> _onlineDevices = {};

  bool get isOnline => _isOnline;
  String? get deviceId => _deviceId;
  DateTime? get lastSeenAt => _lastSeenAt;
  Map<String, Map<String, dynamic>> get onlineDevices => Map.unmodifiable(_onlineDevices);

  Stream<Map<String, dynamic>> get presenceStream => _presenceController.stream;
  final _presenceController = StreamController<Map<String, dynamic>>.broadcast();

  Future<void> initialize({
    required String userId,
    required String deviceId,
    required Map<String, dynamic> deviceInfo,
  }) async {
    _currentUserId = userId;
    _deviceId = deviceId;
    _deviceInfo = deviceInfo;
    _isOnline = true;
    _lastSeenAt = DateTime.now();

    await _registerDevice();
    _startHeartbeat();
    _startPresenceCheck();

    _eventBus.on(EventType.deviceOnline, _handleDeviceOnline);
    _eventBus.on(EventType.deviceOffline, _handleDeviceOffline);

    _connectivity.connectionStream.listen((connected) {
      if (connected) {
        _goOnline();
      } else {
        _goOffline();
      }
    });
  }

  Future<void> _registerDevice() async {
    if (_deviceId == null || _deviceInfo == null) return;

    try {
      await ApiService.post(
        Endpoints.deviceRegister(_deviceId!),
        body: {
          'deviceId': _deviceId,
          'name': _deviceInfo!['name'],
          'platform': _deviceInfo!['platform'],
          'osVersion': _deviceInfo!['osVersion'],
          'appVersion': _deviceInfo!['appVersion'],
          'pushToken': _deviceInfo!['pushToken'],
        },
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[DevicePresence] Registration error: $e');
    }
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _sendHeartbeat();
    });
  }

  void _sendHeartbeat() {
    if (!_isOnline || _deviceId == null) return;

    _lastSeenAt = DateTime.now();
    _socketManager.sendDeviceOnline({
      'deviceId': _deviceId,
      'userId': _currentUserId,
      'timestamp': _lastSeenAt!.toIso8601String(),
      'isOnline': true,
    });
  }

  void _startPresenceCheck() {
    _presenceCheckTimer?.cancel();
    _presenceCheckTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkPresence();
    });
  }

  void _checkPresence() {
    final now = DateTime.now();
    final staleThreshold = const Duration(minutes: 5);

    _onlineDevices.removeWhere((deviceId, info) {
      final lastSeen = DateTime.parse(info['lastSeen'] ?? now.toIso8601String());
      final isStale = now.difference(lastSeen) > staleThreshold;
      if (isStale) {
        _eventBus.emit(EventType.deviceOffline, data: {'deviceId': deviceId});
      }
      return isStale;
    });
  }

  void _handleDeviceOnline(dynamic event) {
    final data = event.data;
    final deviceId = data['deviceId'];
    if (deviceId != null && deviceId != _deviceId) {
      _onlineDevices[deviceId] = {
        ...data,
        'lastSeen': DateTime.now().toIso8601String(),
      };
      _presenceController.add({'event': 'online', 'deviceId': deviceId, 'data': data});
      notifyListeners();
    }
  }

  void _handleDeviceOffline(dynamic event) {
    final data = event.data;
    final deviceId = data['deviceId'];
    if (deviceId != null) {
      _onlineDevices.remove(deviceId);
      _presenceController.add({'event': 'offline', 'deviceId': deviceId, 'data': data});
      notifyListeners();
    }
  }

  void _goOnline() {
    _isOnline = true;
    _sendHeartbeat();
    notifyListeners();
  }

  void _goOffline() {
    _isOnline = false;
    notifyListeners();
  }

  Future<void> reportPresence({required bool isOnline}) async {
    _isOnline = isOnline;
    _lastSeenAt = DateTime.now();

    _socketManager.sendDeviceOnline({
      'deviceId': _deviceId,
      'userId': _currentUserId,
      'timestamp': _lastSeenAt!.toIso8601String(),
      'isOnline': isOnline,
    });

    notifyListeners();
  }

  Map<String, dynamic> getDevicePresence(String deviceId) {
    return _onlineDevices[deviceId] ?? {'isOnline': false};
  }

  List<Map<String, dynamic>> getAllOnlineDevices() {
    return _onlineDevices.values.toList();
  }

  Map<String, dynamic> getStats() {
    return {
      'isOnline': _isOnline,
      'deviceId': _deviceId,
      'lastSeenAt': _lastSeenAt?.toIso8601String(),
      'onlineDevicesCount': _onlineDevices.length,
      'onlineDevices': _onlineDevices.keys.toList(),
    };
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel();
    _presenceCheckTimer?.cancel();
    _presenceController.close();
    _eventBus.off(EventType.deviceOnline, _handleDeviceOnline);
    _eventBus.off(EventType.deviceOffline, _handleDeviceOffline);
    super.dispose();
  }
}

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';
import 'event_bus.dart';
import 'connectivity_service.dart';

enum SocketConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

class SocketManager extends ChangeNotifier {
  static final SocketManager _instance = SocketManager._internal();
  factory SocketManager() => _instance;
  SocketManager._internal();

  io.Socket? _socket;
  SocketConnectionState _state = SocketConnectionState.disconnected;
  String? _authToken;
  String? _familyId;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 10;
  static const int _baseReconnectDelay = 1000;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;
  DateTime? _lastConnectedAt;
  DateTime? _lastHeartbeatAt;
  final List<Map<String, dynamic>> _pendingEvents = [];

  SocketConnectionState get state => _state;
  bool get isConnected => _state == SocketConnectionState.connected;
  bool get isDisconnected => _state == SocketConnectionState.disconnected;
  DateTime? get lastConnectedAt => _lastConnectedAt;
  DateTime? get lastHeartbeatAt => _lastHeartbeatAt;
  int get reconnectAttempts => _reconnectAttempts;

  Stream<SocketConnectionState> get stateStream => _stateController.stream;
  final _stateController = StreamController<SocketConnectionState>.broadcast();

  Stream<Map<String, dynamic>> get eventStream => _eventController.stream;
  final _eventController = StreamController<Map<String, dynamic>>.broadcast();

  final EventBus _eventBus = EventBus();
  final ConnectivityService _connectivity = ConnectivityService();

  void initialize(String authToken, {String? familyId}) {
    _authToken = authToken;
    _familyId = familyId;

    _connectivity.connectionStream.listen((connected) {
      if (connected && !isConnected) {
        reconnect();
      } else if (!connected) {
        _updateState(SocketConnectionState.disconnected);
      }
    });
  }

  void connect() {
    if (_socket != null && _socket!.connected) return;

    _updateState(SocketConnectionState.connecting);

    _socket = io.io(
      AppConfig.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(5000)
          .setAuth({'token': _authToken})
          .build(),
    );

    _socket!.onConnect((_) {
      _reconnectAttempts = 0;
      _lastConnectedAt = DateTime.now();
      _updateState(SocketConnectionState.connected);
      _authenticate();
      _startHeartbeat();
      _flushPendingEvents();

      _eventBus.emit(EventType.connectivityChanged, data: {'connected': true}, source: 'socket');
    });

    _socket!.onDisconnect((_) {
      _updateState(SocketConnectionState.disconnected);
      _stopHeartbeat();

      _eventBus.emit(EventType.connectivityChanged, data: {'connected': false}, source: 'socket');
    });

    _socket!.onConnectError((error) {
      if (kDebugMode) debugPrint('[SocketManager] Connection error: $error');
      _updateState(SocketConnectionState.error);
      _attemptReconnect();
    });

    _socket!.onError((error) {
      if (kDebugMode) debugPrint('[SocketManager] Socket error: $error');
      _updateState(SocketConnectionState.error);
    });

    _socket!.onReconnect((_) {
      _reconnectAttempts = 0;
      _updateState(SocketConnectionState.connected);
      _authenticate();
      _startHeartbeat();
      _flushPendingEvents();

      _eventBus.emit(EventType.connectivityChanged, data: {'connected': true, 'reconnected': true}, source: 'socket');
    });

    _socket!.onReconnectError((error) {
      if (kDebugMode) debugPrint('[SocketManager] Reconnect error: $error');
      _attemptReconnect();
    });

    _socket!.onReconnectAttempt((attempt) {
      if (kDebugMode) debugPrint('[SocketManager] Reconnect attempt $attempt');
      _updateState(SocketConnectionState.reconnecting);
    });

    _socket!.onReconnectFailed((_) {
      if (kDebugMode) debugPrint('[SocketManager] Reconnect failed after $_reconnectAttempts attempts');
      _updateState(SocketConnectionState.error);
      _attemptReconnect();
    });

    _setupEventListeners();
  }

  void _authenticate() {
    _socket?.emit('authenticate', {
      'token': _authToken,
      'familyId': _familyId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  void _startHeartbeat() {
    _stopHeartbeat();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (isConnected) {
        _lastHeartbeatAt = DateTime.now();
        _socket?.emit('heartbeat', {
          'timestamp': _lastHeartbeatAt!.toIso8601String(),
        });
      }
    });
  }

  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  void _setupEventListeners() {
    final eventNames = [
      'task:created', 'task:updated', 'task:completed', 'task:approved', 'task:deleted',
      'wallet:updated', 'wallet:credited', 'wallet:debited',
      'reward:approved', 'reward:rejected', 'reward:redeemed',
      'notification:new', 'notification:read',
      'device:online', 'device:offline',
      'child:online', 'child:offline',
      'family:updated', 'family:member_joined', 'family:member_left',
      'sync:update', 'sync:conflict',
      'pong',
    ];

    for (final eventName in eventNames) {
      _socket?.on(eventName, (data) {
        final eventData = {
          'event': eventName,
          'data': data,
          'timestamp': DateTime.now().toIso8601String(),
        };
        _eventController.add(eventData);
        _routeEvent(eventName, data);
      });
    }
  }

  void _routeEvent(String eventName, dynamic data) {
    final Map<String, dynamic> eventData = data is Map<String, dynamic> ? data : {'payload': data};

    switch (eventName) {
      case 'task:created':
        _eventBus.emit(EventType.taskCreated, data: eventData, source: 'socket');
        break;
      case 'task:updated':
        _eventBus.emit(EventType.taskUpdated, data: eventData, source: 'socket');
        break;
      case 'task:completed':
        _eventBus.emit(EventType.taskCompleted, data: eventData, source: 'socket');
        break;
      case 'task:approved':
        _eventBus.emit(EventType.taskApproved, data: eventData, source: 'socket');
        break;
      case 'task:deleted':
        _eventBus.emit(EventType.taskDeleted, data: eventData, source: 'socket');
        break;
      case 'wallet:updated':
        _eventBus.emit(EventType.walletUpdated, data: eventData, source: 'socket');
        break;
      case 'wallet:credited':
        _eventBus.emit(EventType.walletCredited, data: eventData, source: 'socket');
        break;
      case 'wallet:debited':
        _eventBus.emit(EventType.walletDebited, data: eventData, source: 'socket');
        break;
      case 'reward:approved':
        _eventBus.emit(EventType.rewardApproved, data: eventData, source: 'socket');
        break;
      case 'reward:rejected':
        _eventBus.emit(EventType.rewardRejected, data: eventData, source: 'socket');
        break;
      case 'reward:redeemed':
        _eventBus.emit(EventType.rewardRedeemed, data: eventData, source: 'socket');
        break;
      case 'notification:new':
        _eventBus.emit(EventType.notificationNew, data: eventData, source: 'socket');
        break;
      case 'device:online':
        _eventBus.emit(EventType.deviceOnline, data: eventData, source: 'socket');
        break;
      case 'device:offline':
        _eventBus.emit(EventType.deviceOffline, data: eventData, source: 'socket');
        break;
      case 'child:online':
        _eventBus.emit(EventType.childOnline, data: eventData, source: 'socket');
        break;
      case 'child:offline':
        _eventBus.emit(EventType.childOffline, data: eventData, source: 'socket');
        break;
      case 'family:updated':
        _eventBus.emit(EventType.familyUpdated, data: eventData, source: 'socket');
        break;
      case 'pong':
        break;
    }
  }

  void _attemptReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      if (kDebugMode) debugPrint('[SocketManager] Max reconnect attempts reached');
      _updateState(SocketConnectionState.error);
      return;
    }

    final delay = _baseReconnectDelay * (1 << _reconnectAttempts);
    final maxDelay = 30000;
    final actualDelay = delay > maxDelay ? maxDelay : delay;

    _reconnectAttempts++;
    _updateState(SocketConnectionState.reconnecting);

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(milliseconds: actualDelay), () {
      if (!isConnected && !_connectivity.isDisconnected) {
        connect();
      }
    });
  }

  void reconnect() {
    disconnect();
    _reconnectAttempts = 0;
    connect();
  }

  void emit(String event, Map<String, dynamic> data) {
    if (isConnected) {
      _socket?.emit(event, data);
    } else {
      _pendingEvents.add({'event': event, 'data': data});
      if (kDebugMode) debugPrint('[SocketManager] Queued event: $event (socket not connected)');
    }
  }

  void joinFamilyRoom(String familyId) {
    _familyId = familyId;
    if (isConnected) {
      emit('family:join', {'familyId': familyId});
    }
  }

  void leaveFamilyRoom(String familyId) {
    if (isConnected) {
      emit('family:leave', {'familyId': familyId});
    }
    _familyId = null;
  }

  void sendDeviceOnline(Map<String, dynamic> deviceInfo) {
    emit('device:online', deviceInfo);
  }

  void sendHeartbeat() {
    if (isConnected) {
      _lastHeartbeatAt = DateTime.now();
      emit('heartbeat', {'timestamp': _lastHeartbeatAt!.toIso8601String()});
    }
  }

  void updateAuthToken(String token) {
    _authToken = token;
  }

  void _flushPendingEvents() {
    for (final pending in _pendingEvents) {
      final event = pending['event'] as String;
      final data = pending['data'] as Map<String, dynamic>;
      if (kDebugMode) debugPrint('[SocketManager] Flushing queued event: $event');
      _socket?.emit(event, data);
    }
    _pendingEvents.clear();
  }

  void _updateState(SocketConnectionState newState) {
    if (_state == newState) return;
    _state = newState;
    _stateController.add(newState);
    notifyListeners();
  }

  void disconnect() {
    _stopHeartbeat();
    _reconnectTimer?.cancel();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _updateState(SocketConnectionState.disconnected);
  }

  @override
  void dispose() {
    disconnect();
    _stateController.close();
    _eventController.close();
    super.dispose();
  }
}

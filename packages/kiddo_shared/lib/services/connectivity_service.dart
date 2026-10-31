import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

enum ConnectivityState {
  connected,
  disconnected,
  limited,
  syncing,
}

class ConnectivityService extends ChangeNotifier {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<dynamic>? _subscription;
  ConnectivityState _state = ConnectivityState.connected;
  ConnectivityState _previousState = ConnectivityState.connected;
  DateTime? _lastConnectedAt;
  DateTime? _lastDisconnectedAt;
  int _disconnectedDuration = 0;

  ConnectivityState get state => _state;
  bool get isConnected => _state == ConnectivityState.connected;
  bool get isDisconnected => _state == ConnectivityState.disconnected;
  bool get isLimited => _state == ConnectivityState.limited;
  bool get isSyncing => _state == ConnectivityState.syncing;
  ConnectivityState get previousState => _previousState;
  DateTime? get lastConnectedAt => _lastConnectedAt;
  DateTime? get lastDisconnectedAt => _lastDisconnectedAt;
  int get disconnectedDurationSeconds => _disconnectedDuration;

  Stream<ConnectivityState> get stateStream => _stateController.stream;
  final _stateController = StreamController<ConnectivityState>.broadcast();

  Stream<bool> get connectionStream => _connectionController.stream;
  final _connectionController = StreamController<bool>.broadcast();

  Future<void> initialize() async {
    final results = await _connectivity.checkConnectivity();
    if (results.isNotEmpty) {
      _updateState(results.first);
    }

    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      if (results.isNotEmpty) {
        _updateState(results.first);
      }
    });
  }

  void _updateState(ConnectivityResult result) {
    _previousState = _state;

    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.ethernet:
      case ConnectivityResult.vpn:
        _state = ConnectivityState.connected;
        _lastConnectedAt = DateTime.now();
        _disconnectedDuration = 0;
        break;
      case ConnectivityResult.bluetooth:
      case ConnectivityResult.other:
      case ConnectivityResult.satellite:
        _state = ConnectivityState.limited;
        break;
      case ConnectivityResult.none:
        _state = ConnectivityState.disconnected;
        _lastDisconnectedAt = DateTime.now();
        if (_lastConnectedAt != null) {
          _disconnectedDuration = DateTime.now().difference(_lastConnectedAt!).inSeconds;
        }
        break;
    }

    _stateController.add(_state);
    _connectionController.add(isConnected);
    notifyListeners();
  }

  void setSyncing() {
    _previousState = _state;
    _state = ConnectivityState.syncing;
    _stateController.add(_state);
    notifyListeners();
  }

  void clearSyncing() {
    _updateStateFromActual();
  }

  void _updateStateFromActual() async {
    final results = await _connectivity.checkConnectivity();
    if (results.isNotEmpty) {
      _updateState(results.first);
    }
  }

  Future<bool> checkConnection() async {
    final results = await _connectivity.checkConnectivity();
    return results.isNotEmpty && results.first != ConnectivityResult.none;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _stateController.close();
    _connectionController.close();
    super.dispose();
  }
}

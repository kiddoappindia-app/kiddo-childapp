import 'dart:async';
import 'package:flutter/foundation.dart';
import '../api/api_service.dart';
import '../api/endpoints.dart';
import 'event_bus.dart';
import 'connectivity_service.dart';
import 'local_cache.dart';
import 'offline_queue_manager.dart';

enum SyncState {
  idle,
  syncing,
  error,
  conflict,
}

class SyncConflict {
  final String entityType;
  final String entityId;
  final Map<String, dynamic> localData;
  final Map<String, dynamic> serverData;
  final DateTime localTimestamp;
  final DateTime serverTimestamp;
  final ConflictPolicy policy;
  final String? resolution;
  final Map<String, dynamic>? resolvedData;

  SyncConflict({
    required this.entityType,
    required this.entityId,
    required this.localData,
    required this.serverData,
    required this.localTimestamp,
    required this.serverTimestamp,
    required this.policy,
    this.resolution,
    this.resolvedData,
  });
}

class SyncManager extends ChangeNotifier {
  static final SyncManager _instance = SyncManager._internal();
  factory SyncManager() => _instance;
  SyncManager._internal();

  final EventBus _eventBus = EventBus();
  final ConnectivityService _connectivity = ConnectivityService();
  final LocalCache _cache = LocalCache();
  final OfflineQueueManager _offlineQueue = OfflineQueueManager();

  SyncState _state = SyncState.idle;
  DateTime? _lastSyncAt;
  DateTime? _lastFullSyncAt;
  Timer? _periodicSyncTimer;
  final List<SyncConflict> _conflicts = [];
  final Map<String, DateTime> _domainLastSync = {};
  bool _initialized = false;

  SyncState get state => _state;
  DateTime? get lastSyncAt => _lastSyncAt;
  DateTime? get lastFullSyncAt => _lastFullSyncAt;
  List<SyncConflict> get conflicts => List.unmodifiable(_conflicts);
  bool get hasConflicts => _conflicts.isNotEmpty;

  Stream<SyncState> get stateStream => _stateController.stream;
  final _stateController = StreamController<SyncState>.broadcast();

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    _connectivity.connectionStream.listen((connected) {
      if (connected) {
        syncNow();
      }
    });
  }

  Future<void> syncNow() async {
    if (_state == SyncState.syncing || !_connectivity.isConnected) return;

    _updateState(SyncState.syncing);
    _eventBus.emit(EventType.syncStarted);

    try {
      await _uploadPendingChanges();
      await _downloadLatestChanges();
      await _processPendingQueue();

      _lastSyncAt = DateTime.now();
      _updateState(SyncState.idle);
      _eventBus.emit(EventType.syncCompleted, data: {
        'timestamp': _lastSyncAt!.toIso8601String(),
      });
    } catch (e) {
      if (kDebugMode) debugPrint('[SyncManager] Sync error: $e');
      _updateState(SyncState.error);
      _eventBus.emit(EventType.syncFailed, data: {'error': e.toString()});
    }
  }

  Future<void> syncDomain(String domain) async {
    if (!_connectivity.isConnected) return;

    try {
      final lastSync = _domainLastSync[domain];
      final endpoint = lastSync != null
          ? '${Endpoints.syncDomain(domain)}?since=${lastSync.toIso8601String()}'
          : Endpoints.syncDomain(domain);
      final response = await ApiService.get(endpoint);

      if (response != null && response['data'] != null) {
        await _mergeDomainData(domain, response['data']);
        _domainLastSync[domain] = DateTime.now();
        _cache.setLastSyncTime(domain, DateTime.now());
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[SyncManager] Domain sync error for $domain: $e');
    }
  }

  Future<void> _uploadPendingChanges() async {
    final pending = _offlineQueue.pendingOperations;
    for (final _ in pending) {
      if (!_connectivity.isConnected) break;
      await _offlineQueue.processQueue();
    }
  }

  Future<void> _downloadLatestChanges() async {
    final domains = ['tasks', 'rewards', 'wallet', 'family', 'notifications', 'permissions'];
    for (final domain in domains) {
      if (!_connectivity.isConnected) break;
      await syncDomain(domain);
    }
  }

  Future<void> _processPendingQueue() async {
    if (_offlineQueue.hasPendingOperations) {
      await _offlineQueue.processQueue();
    }
  }

  Future<void> _mergeDomainData(String domain, Map<String, dynamic> serverData) async {
    final localData = _cache.get<Map<String, dynamic>>(domain);

    if (localData == null) {
      _cache.put(domain, serverData);
      return;
    }

    final conflict = _detectConflict(domain, localData, serverData);
    if (conflict != null) {
      _conflicts.add(conflict);
      _eventBus.emit(EventType.syncConflict, data: {
        'entityType': conflict.entityType,
        'entityId': conflict.entityId,
      });

      final resolved = _resolveConflict(conflict);
      if (resolved != null) {
        _cache.put(domain, resolved);
        _conflicts.removeWhere((c) => c.entityId == conflict.entityId);
      }
    } else {
      _cache.put(domain, serverData);
    }
  }

  SyncConflict? _detectConflict(String domain, Map<String, dynamic> local, Map<String, dynamic> server) {
    final localVersion = local['version'] ?? 0;
    final serverVersion = server['version'] ?? 0;

    if (localVersion != serverVersion) {
      final localTimestamp = local['updatedAt'] != null
          ? DateTime.parse(local['updatedAt'])
          : DateTime.fromMillisecondsSinceEpoch(0);
      final serverTimestamp = server['updatedAt'] != null
          ? DateTime.parse(server['updatedAt'])
          : DateTime.fromMillisecondsSinceEpoch(0);

      return SyncConflict(
        entityType: domain,
        entityId: server['id'] ?? domain,
        localData: local,
        serverData: server,
        localTimestamp: localTimestamp,
        serverTimestamp: serverTimestamp,
        policy: ConflictPolicy.lastWriteWins,
      );
    }

    return null;
  }

  Map<String, dynamic>? _resolveConflict(SyncConflict conflict) {
    switch (conflict.policy) {
      case ConflictPolicy.lastWriteWins:
        if (conflict.serverTimestamp.isAfter(conflict.localTimestamp)) {
          return conflict.serverData;
        }
        return conflict.localData;

      case ConflictPolicy.serverWins:
        return conflict.serverData;

      case ConflictPolicy.parentWins:
        final isParent = conflict.localData['role'] == 'parent';
        return isParent ? conflict.localData : conflict.serverData;

      case ConflictPolicy.childWins:
        final isChild = conflict.localData['role'] == 'child';
        return isChild ? conflict.localData : conflict.serverData;

      case ConflictPolicy.manualResolve:
        return null;
    }
  }

  void resolveConflictManually(String entityId, Map<String, dynamic> resolvedData) {
    _conflicts.removeWhere((c) => c.entityId == entityId);
    _eventBus.emit(EventType.syncCompleted, data: {
      'manualResolution': true,
      'entityId': entityId,
    });
    notifyListeners();
  }

  void startPeriodicSync({Duration interval = const Duration(minutes: 5)}) {
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = Timer.periodic(interval, (_) {
      if (_connectivity.isConnected && _state != SyncState.syncing) {
        syncNow();
      }
    });
  }

  void stopPeriodicSync() {
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = null;
  }

  void _updateState(SyncState newState) {
    if (_state == newState) return;
    _state = newState;
    _stateController.add(newState);
    notifyListeners();
  }

  Map<String, dynamic> getStats() {
    return {
      'state': _state.name,
      'lastSyncAt': _lastSyncAt?.toIso8601String(),
      'lastFullSyncAt': _lastFullSyncAt?.toIso8601String(),
      'domainLastSync': _domainLastSync.map((k, v) => MapEntry(k, v.toIso8601String())),
      'conflicts': _conflicts.length,
      'pendingQueue': _offlineQueue.pendingCount,
    };
  }

  @override
  void dispose() {
    _periodicSyncTimer?.cancel();
    _stateController.close();
    super.dispose();
  }
}

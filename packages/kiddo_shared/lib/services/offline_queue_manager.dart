import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'event_bus.dart';
import 'connectivity_service.dart';

enum QueueOperationStatus {
  pending,
  processing,
  completed,
  failed,
  cancelled,
}

enum ConflictPolicy {
  lastWriteWins,
  parentWins,
  childWins,
  serverWins,
  manualResolve,
}

class QueueOperation {
  final String id;
  final String type;
  final String endpoint;
  final String method;
  final Map<String, dynamic>? body;
  final Map<String, dynamic>? queryParams;
  final ConflictPolicy conflictPolicy;
  final int retryCount;
  final int maxRetries;
  final DateTime createdAt;
  final DateTime? processedAt;
  final DateTime? completedAt;
  final QueueOperationStatus status;
  final String? errorMessage;
  final String? entityId;
  final String? entityType;
  final String? clientId;

  QueueOperation({
    String? id,
    required this.type,
    required this.endpoint,
    required this.method,
    this.body,
    this.queryParams,
    this.conflictPolicy = ConflictPolicy.lastWriteWins,
    this.retryCount = 0,
    this.maxRetries = 3,
    DateTime? createdAt,
    this.processedAt,
    this.completedAt,
    this.status = QueueOperationStatus.pending,
    this.errorMessage,
    this.entityId,
    this.entityType,
    this.clientId,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'endpoint': endpoint,
    'method': method,
    'body': body,
    'queryParams': queryParams,
    'conflictPolicy': conflictPolicy.name,
    'retryCount': retryCount,
    'maxRetries': maxRetries,
    'createdAt': createdAt.toIso8601String(),
    'processedAt': processedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'status': status.name,
    'errorMessage': errorMessage,
    'entityId': entityId,
    'entityType': entityType,
    'clientId': clientId,
  };

  factory QueueOperation.fromJson(Map<String, dynamic> json) {
    return QueueOperation(
      id: json['id'],
      type: json['type'],
      endpoint: json['endpoint'],
      method: json['method'],
      body: json['body'],
      queryParams: json['queryParams'],
      conflictPolicy: ConflictPolicy.values.firstWhere(
        (e) => e.name == json['conflictPolicy'],
        orElse: () => ConflictPolicy.lastWriteWins,
      ),
      retryCount: json['retryCount'] ?? 0,
      maxRetries: json['maxRetries'] ?? 3,
      createdAt: DateTime.parse(json['createdAt']),
      processedAt: json['processedAt'] != null ? DateTime.parse(json['processedAt']) : null,
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
      status: QueueOperationStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => QueueOperationStatus.pending,
      ),
      errorMessage: json['errorMessage'],
      entityId: json['entityId'],
      entityType: json['entityType'],
      clientId: json['clientId'],
    );
  }

  QueueOperation copyWith({
    QueueOperationStatus? status,
    int? retryCount,
    String? errorMessage,
    DateTime? processedAt,
    DateTime? completedAt,
  }) {
    return QueueOperation(
      id: id,
      type: type,
      endpoint: endpoint,
      method: method,
      body: body,
      queryParams: queryParams,
      conflictPolicy: conflictPolicy,
      retryCount: retryCount ?? this.retryCount,
      maxRetries: maxRetries,
      createdAt: createdAt,
      processedAt: processedAt ?? this.processedAt,
      completedAt: completedAt ?? this.completedAt,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      entityId: entityId,
      entityType: entityType,
      clientId: clientId,
    );
  }
}

typedef OperationExecutor = Future<bool> Function(QueueOperation operation);

class OfflineQueueManager extends ChangeNotifier {
  static final OfflineQueueManager _instance = OfflineQueueManager._internal();
  factory OfflineQueueManager() => _instance;
  OfflineQueueManager._internal();

  final List<QueueOperation> _queue = [];
  final Map<String, OperationExecutor> _executors = {};
  final EventBus _eventBus = EventBus();
  final ConnectivityService _connectivity = ConnectivityService();
  Timer? _processingTimer;
  bool _isProcessing = false;
  bool _initialized = false;
  SharedPreferences? _prefs;

  List<QueueOperation> get queue => List.unmodifiable(_queue);
  List<QueueOperation> get pendingOperations =>
      _queue.where((op) => op.status == QueueOperationStatus.pending).toList();
  bool get isProcessing => _isProcessing;
  bool get hasPendingOperations => pendingOperations.isNotEmpty;
  int get pendingCount => pendingOperations.length;

  Future<void> initialize() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    await _loadQueue();
    _startProcessingTimer();
    _initialized = true;

    _connectivity.connectionStream.listen((connected) {
      if (connected && hasPendingOperations) {
        processQueue();
      }
    });
  }

  void registerExecutor(String type, OperationExecutor executor) {
    _executors[type] = executor;
  }

  Future<String> enqueue({
    required String type,
    required String endpoint,
    required String method,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParams,
    ConflictPolicy conflictPolicy = ConflictPolicy.lastWriteWins,
    String? entityId,
    String? entityType,
    int maxRetries = 3,
  }) async {
    final operation = QueueOperation(
      type: type,
      endpoint: endpoint,
      method: method,
      body: body,
      queryParams: queryParams,
      conflictPolicy: conflictPolicy,
      entityId: entityId,
      entityType: entityType,
      maxRetries: maxRetries,
      clientId: const Uuid().v4(),
    );

    _queue.add(operation);
    await _persistQueue();
    notifyListeners();

    _eventBus.emit(EventType.queueItemAdded, data: {
      'operationId': operation.id,
      'type': type,
    });

    if (_connectivity.isConnected) {
      processQueue();
    }

    return operation.id;
  }

  Future<void> processQueue() async {
    if (_isProcessing || !_connectivity.isConnected) return;

    _isProcessing = true;
    notifyListeners();

    final pending = pendingOperations;
    for (final operation in pending) {
      if (!_connectivity.isConnected) break;

      await _processOperation(operation);
    }

    _isProcessing = false;
    notifyListeners();
  }

  Future<void> _processOperation(QueueOperation operation) async {
    if (operation.retryCount >= operation.maxRetries) {
      _updateOperation(operation, status: QueueOperationStatus.failed, errorMessage: 'Max retries exceeded');
      return;
    }

    _updateOperation(operation, status: QueueOperationStatus.processing, processedAt: DateTime.now());
    _eventBus.emit(EventType.queueItemRetrying, data: {'operationId': operation.id});

    final executor = _executors[operation.type];
    if (executor == null) {
      _updateOperation(operation, status: QueueOperationStatus.failed, errorMessage: 'No executor registered for type: ${operation.type}');
      return;
    }

    try {
      final success = await executor(operation);
      if (success) {
        _updateOperation(operation, status: QueueOperationStatus.completed, completedAt: DateTime.now());
        _eventBus.emit(EventType.queueItemCompleted, data: {'operationId': operation.id});
      } else {
        _retryOperation(operation, 'Executor returned false');
      }
    } catch (e) {
      _retryOperation(operation, e.toString());
    }
  }

  void _retryOperation(QueueOperation operation, String error) {
    final newRetryCount = operation.retryCount + 1;
    if (newRetryCount >= operation.maxRetries) {
      _updateOperation(operation, status: QueueOperationStatus.failed, errorMessage: error);
      _eventBus.emit(EventType.queueItemFailed, data: {
        'operationId': operation.id,
        'error': error,
      });
    } else {
      _updateOperation(operation, status: QueueOperationStatus.pending, retryCount: newRetryCount, errorMessage: error);
    }
  }

  void _updateOperation(QueueOperation operation, {
    QueueOperationStatus? status,
    int? retryCount,
    String? errorMessage,
    DateTime? processedAt,
    DateTime? completedAt,
  }) {
    final index = _queue.indexWhere((op) => op.id == operation.id);
    if (index == -1) return;

    _queue[index] = operation.copyWith(
      status: status,
      retryCount: retryCount,
      errorMessage: errorMessage,
      processedAt: processedAt,
      completedAt: completedAt,
    );

    _persistQueue();
    notifyListeners();
  }

  Future<void> cancelOperation(String operationId) async {
    final index = _queue.indexWhere((op) => op.id == operationId);
    if (index == -1) return;

    _queue[index] = _queue[index].copyWith(status: QueueOperationStatus.cancelled);
    await _persistQueue();
    notifyListeners();
  }

  Future<void> removeCompleted() async {
    _queue.removeWhere((op) => op.status == QueueOperationStatus.completed || op.status == QueueOperationStatus.cancelled);
    await _persistQueue();
    notifyListeners();
  }

  List<QueueOperation> getFailedOperations() {
    return _queue.where((op) => op.status == QueueOperationStatus.failed).toList();
  }

  Future<void> retryFailed() async {
    for (final op in getFailedOperations()) {
      _updateOperation(op, status: QueueOperationStatus.pending, retryCount: 0);
    }
    if (_connectivity.isConnected) {
      processQueue();
    }
  }

  void _startProcessingTimer() {
    _processingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (hasPendingOperations && _connectivity.isConnected && !_isProcessing) {
        processQueue();
      }
    });
  }

  Future<void> _persistQueue() async {
    try {
      final jsonList = _queue.map((op) => op.toJson()).toList();
      final jsonStr = jsonEncode(jsonList);
      await _prefs?.setString('offline_queue', jsonStr);
    } catch (e) {
      if (kDebugMode) debugPrint('[OfflineQueue] Failed to persist queue: $e');
    }
  }

  Future<void> _loadQueue() async {
    try {
      final jsonStr = _prefs?.getString('offline_queue');
      if (jsonStr != null) {
        final jsonList = jsonDecode(jsonStr) as List;
        _queue.clear();
        for (final item in jsonList) {
          final op = QueueOperation.fromJson(item as Map<String, dynamic>);
          if (op.status == QueueOperationStatus.pending || op.status == QueueOperationStatus.processing) {
            _queue.add(op.copyWith(status: QueueOperationStatus.pending));
          }
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[OfflineQueue] Failed to load queue: $e');
    }
  }

  Map<String, dynamic> getStats() {
    final completed = _queue.where((op) => op.status == QueueOperationStatus.completed).length;
    final failed = _queue.where((op) => op.status == QueueOperationStatus.failed).length;
    final pending = pendingOperations.length;
    final cancelled = _queue.where((op) => op.status == QueueOperationStatus.cancelled).length;

    return {
      'total': _queue.length,
      'pending': pending,
      'processing': _queue.where((op) => op.status == QueueOperationStatus.processing).length,
      'completed': completed,
      'failed': failed,
      'cancelled': cancelled,
      'registeredExecutors': _executors.keys.toList(),
    };
  }

  @override
  void dispose() {
    _processingTimer?.cancel();
    super.dispose();
  }
}

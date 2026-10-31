import 'dart:async';
import 'package:flutter/foundation.dart';

enum EventType {
  // Family
  familyJoined,
  familyLeft,
  familyUpdated,
  // Tasks
  taskCreated,
  taskUpdated,
  taskCompleted,
  taskApproved,
  taskDeleted,
  // Wallet
  walletUpdated,
  walletCredited,
  walletDebited,
  // Rewards
  rewardApproved,
  rewardRejected,
  rewardRedeemed,
  // Notifications
  notificationNew,
  notificationRead,
  // Presence
  deviceOnline,
  deviceOffline,
  childOnline,
  childOffline,
  // Sync
  syncStarted,
  syncCompleted,
  syncFailed,
  syncConflict,
  // Queue
  queueItemAdded,
  queueItemCompleted,
  queueItemFailed,
  queueItemRetrying,
  // Session
  sessionRefreshed,
  sessionExpired,
  sessionRevoked,
  // Connectivity
  connectivityChanged,
  connectivityRestored,
}

class DomainEvent {
  final EventType type;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final String? source;

  DomainEvent({
    required this.type,
    this.data = const {},
    DateTime? timestamp,
    this.source,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  String toString() => 'DomainEvent(${type.name}, data: $data, source: $source)';
}

class EventBus extends ChangeNotifier {
  static final EventBus _instance = EventBus._internal();
  factory EventBus() => _instance;
  EventBus._internal();

  final _controller = StreamController<DomainEvent>.broadcast();
  final Map<EventType, List<Function(DomainEvent)>> _handlers = {};
  final List<DomainEvent> _eventHistory = [];
  final int _maxHistorySize = 100;
  bool _enabled = true;

  Stream<DomainEvent> get stream => _controller.stream;
  bool get enabled => _enabled;

  void emit(EventType type, {Map<String, dynamic> data = const {}, String? source}) {
    if (!_enabled) return;

    final event = DomainEvent(type: type, data: data, source: source);
    _eventHistory.add(event);

    if (_eventHistory.length > _maxHistorySize) {
      _eventHistory.removeAt(0);
    }

    _controller.add(event);

    final handlers = _handlers[type];
    if (handlers != null) {
      for (final handler in handlers) {
        try {
          handler(event);
        } catch (e) {
          if (kDebugMode) debugPrint('[EventBus] Error in handler for ${type.name}: $e');
        }
      }
    }
  }

  void on(EventType type, Function(DomainEvent) handler) {
    _handlers[type] ??= [];
    _handlers[type]!.add(handler);
  }

  void off(EventType type, Function(DomainEvent) handler) {
    _handlers[type]?.remove(handler);
  }

  void onAny(Function(DomainEvent) handler) {
    _handlers[EventType.values.first] ??= [];
    _handlers[EventType.values.first]!.add(handler);
  }

  List<DomainEvent> getHistory({EventType? type, int? limit}) {
    var events = _eventHistory.toList();
    if (type != null) {
      events = events.where((e) => e.type == type).toList();
    }
    if (limit != null && events.length > limit) {
      events = events.sublist(events.length - limit);
    }
    return events;
  }

  void clearHistory() {
    _eventHistory.clear();
  }

  void pause() {
    _enabled = false;
  }

  void resume() {
    _enabled = true;
  }

  @override
  void dispose() {
    _controller.close();
    _handlers.clear();
    _eventHistory.clear();
    super.dispose();
  }
}

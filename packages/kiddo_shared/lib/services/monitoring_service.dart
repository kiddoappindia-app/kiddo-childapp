import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math';
import 'package:flutter/foundation.dart';

enum LogLevel {
  debug,
  info,
  warning,
  error,
  fatal,
}

class LogEntry {
  final LogLevel level;
  final String message;
  final String? tag;
  final dynamic error;
  final StackTrace? stackTrace;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  LogEntry({
    required this.level,
    required this.message,
    this.tag,
    this.error,
    this.stackTrace,
    DateTime? timestamp,
    this.metadata,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  String toString() => '[${level.name.toUpperCase()}] ${tag != null ? '[$tag] ' : ''}$message';
}

class PerformanceMetric {
  final String name;
  final Duration duration;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  PerformanceMetric({
    required this.name,
    required this.duration,
    DateTime? timestamp,
    this.metadata,
  }) : timestamp = timestamp ?? DateTime.now();
}

class MonitoringService extends ChangeNotifier {
  static final MonitoringService _instance = MonitoringService._internal();
  factory MonitoringService() => _instance;
  MonitoringService._internal();

  final List<LogEntry> _logs = [];
  final List<PerformanceMetric> _metrics = [];
  final Map<String, List<Duration>> _socketMetrics = {};
  final Map<String, List<Duration>> _syncMetrics = {};
  final Map<String, int> _notificationMetrics = {};
  final Map<String, int> _queueMetrics = {};
  final Map<String, int> _connectionMetrics = {};

  static const int _maxLogSize = 1000;
  static const int _maxMetricSize = 500;
  bool _initialized = false;

  List<LogEntry> get logs => List.unmodifiable(_logs);
  List<PerformanceMetric> get metrics => List.unmodifiable(_metrics);

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    info('MonitoringService initialized', tag: 'System');
  }

  void debug(String message, {String? tag, Map<String, dynamic>? metadata}) {
    _log(LogLevel.debug, message, tag: tag, metadata: metadata);
  }

  void info(String message, {String? tag, Map<String, dynamic>? metadata}) {
    _log(LogLevel.info, message, tag: tag, metadata: metadata);
  }

  void warning(String message, {String? tag, Map<String, dynamic>? metadata}) {
    _log(LogLevel.warning, message, tag: tag, metadata: metadata);
  }

  void error(String message, {String? tag, dynamic error, StackTrace? stackTrace, Map<String, dynamic>? metadata}) {
    _log(LogLevel.error, message, tag: tag, error: error, stackTrace: stackTrace, metadata: metadata);
  }

  void fatal(String message, {String? tag, dynamic error, StackTrace? stackTrace, Map<String, dynamic>? metadata}) {
    _log(LogLevel.fatal, message, tag: tag, error: error, stackTrace: stackTrace, metadata: metadata);
  }

  void _log(LogLevel level, String message, {String? tag, dynamic error, StackTrace? stackTrace, Map<String, dynamic>? metadata}) {
    final entry = LogEntry(
      level: level,
      message: message,
      tag: tag,
      error: error,
      stackTrace: stackTrace,
      metadata: metadata,
    );

    _logs.add(entry);
    if (_logs.length > _maxLogSize) {
      _logs.removeAt(0);
    }

    if (kDebugMode) {
      developer.log(
        message,
        name: tag ?? 'KidDo',
        level: level.index,
        error: error,
        stackTrace: stackTrace,
      );
    }

    notifyListeners();
  }

  void recordPerformance(String name, Duration duration, {Map<String, dynamic>? metadata}) {
    final metric = PerformanceMetric(
      name: name,
      duration: duration,
      metadata: metadata,
    );

    _metrics.add(metric);
    if (_metrics.length > _maxMetricSize) {
      _metrics.removeAt(0);
    }

    if (kDebugMode) {
      developer.log(
        'Performance: $name completed in ${duration.inMilliseconds}ms',
        name: 'Performance',
      );
    }
  }

  T measurePerformance<T>(String name, T Function() fn) {
    final stopwatch = Stopwatch()..start();
    try {
      final result = fn();
      stopwatch.stop();
      recordPerformance(name, stopwatch.elapsed);
      return result;
    } catch (e) {
      stopwatch.stop();
      recordPerformance(name, stopwatch.elapsed, metadata: {'error': e.toString()});
      rethrow;
    }
  }

  Future<T> measurePerformanceAsync<T>(String name, Future<T> Function() fn) async {
    final stopwatch = Stopwatch()..start();
    try {
      final result = await fn();
      stopwatch.stop();
      recordPerformance(name, stopwatch.elapsed);
      return result;
    } catch (e) {
      stopwatch.stop();
      recordPerformance(name, stopwatch.elapsed, metadata: {'error': e.toString()});
      rethrow;
    }
  }

  void recordSocketMetric(String event, Duration latency) {
    _socketMetrics[event] ??= [];
    _socketMetrics[event]!.add(latency);
    if (_socketMetrics[event]!.length > 100) {
      _socketMetrics[event]!.removeAt(0);
    }
  }

  void recordSyncMetric(String domain, Duration duration) {
    _syncMetrics[domain] ??= [];
    _syncMetrics[domain]!.add(duration);
    if (_syncMetrics[domain]!.length > 50) {
      _syncMetrics[domain]!.removeAt(0);
    }
  }

  void recordNotificationMetric(String category, {required bool delivered}) {
    _notificationMetrics['total'] = (_notificationMetrics['total'] ?? 0) + 1;
    if (delivered) {
      _notificationMetrics['delivered'] = (_notificationMetrics['delivered'] ?? 0) + 1;
    } else {
      _notificationMetrics['failed'] = (_notificationMetrics['failed'] ?? 0) + 1;
    }
  }

  void recordQueueMetric(String operation, {required bool success}) {
    _queueMetrics['total'] = (_queueMetrics['total'] ?? 0) + 1;
    if (success) {
      _queueMetrics['success'] = (_queueMetrics['success'] ?? 0) + 1;
    } else {
      _queueMetrics['failed'] = (_queueMetrics['failed'] ?? 0) + 1;
    }
  }

  void recordConnectionEvent(String event) {
    _connectionMetrics[event] = (_connectionMetrics[event] ?? 0) + 1;
  }

  Map<String, dynamic> getSocketStats() {
    final stats = <String, dynamic>{};
    for (final entry in _socketMetrics.entries) {
      final durations = entry.value;
      final avgMs = durations.map((d) => d.inMilliseconds).reduce((a, b) => a + b) / durations.length;
      stats[entry.key] = {
        'count': durations.length,
        'avgLatencyMs': avgMs.round(),
        'minLatencyMs': durations.map((d) => d.inMilliseconds).reduce(min),
        'maxLatencyMs': durations.map((d) => d.inMilliseconds).reduce(max),
      };
    }
    return stats;
  }

  Map<String, dynamic> getSyncStats() {
    final stats = <String, dynamic>{};
    for (final entry in _syncMetrics.entries) {
      final durations = entry.value;
      final avgMs = durations.map((d) => d.inMilliseconds).reduce((a, b) => a + b) / durations.length;
      stats[entry.key] = {
        'count': durations.length,
        'avgDurationMs': avgMs.round(),
      };
    }
    return stats;
  }

  Map<String, dynamic> getNotificationStats() {
    return Map.from(_notificationMetrics);
  }

  Map<String, dynamic> getQueueStats() {
    return Map.from(_queueMetrics);
  }

  Map<String, dynamic> getConnectionStats() {
    return Map.from(_connectionMetrics);
  }

  Map<String, dynamic> getPerformanceStats() {
    if (_metrics.isEmpty) return {};

    final groupedMetrics = <String, List<Duration>>{};
    for (final metric in _metrics) {
      groupedMetrics[metric.name] ??= [];
      groupedMetrics[metric.name]!.add(metric.duration);
    }

    final stats = <String, dynamic>{};
    for (final entry in groupedMetrics.entries) {
      final durations = entry.value;
      final avgMs = durations.map((d) => d.inMilliseconds).reduce((a, b) => a + b) / durations.length;
      stats[entry.key] = {
        'count': durations.length,
        'avgMs': avgMs.round(),
        'minMs': durations.map((d) => d.inMilliseconds).reduce(min),
        'maxMs': durations.map((d) => d.inMilliseconds).reduce(max),
      };
    }
    return stats;
  }

  List<LogEntry> getRecentLogs({int limit = 50, LogLevel? minLevel}) {
    var filtered = _logs.toList();
    if (minLevel != null) {
      filtered = filtered.where((l) => l.level.index >= minLevel.index).toList();
    }
    if (filtered.length > limit) {
      filtered = filtered.sublist(filtered.length - limit);
    }
    return filtered;
  }

  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }

  void clearMetrics() {
    _metrics.clear();
    _socketMetrics.clear();
    _syncMetrics.clear();
    _notificationMetrics.clear();
    _queueMetrics.clear();
    _connectionMetrics.clear();
    notifyListeners();
  }

  Map<String, dynamic> getFullReport() {
    return {
      'logs': {
        'total': _logs.length,
        'byLevel': {
          'debug': _logs.where((l) => l.level == LogLevel.debug).length,
          'info': _logs.where((l) => l.level == LogLevel.info).length,
          'warning': _logs.where((l) => l.level == LogLevel.warning).length,
          'error': _logs.where((l) => l.level == LogLevel.error).length,
          'fatal': _logs.where((l) => l.level == LogLevel.fatal).length,
        },
      },
      'performance': getPerformanceStats(),
      'socket': getSocketStats(),
      'sync': getSyncStats(),
      'notifications': getNotificationStats(),
      'queue': getQueueStats(),
      'connection': getConnectionStats(),
    };
  }
}

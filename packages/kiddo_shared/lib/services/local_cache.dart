import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheEntry<T> {
  final T data;
  final DateTime cachedAt;
  final Duration ttl;
  final String key;

  CacheEntry({
    required this.data,
    required this.cachedAt,
    required this.ttl,
    required this.key,
  });

  bool get isExpired => DateTime.now().difference(cachedAt) > ttl;

  Map<String, dynamic> toJson() => {
    'data': data,
    'cachedAt': cachedAt.toIso8601String(),
    'ttl': ttl.inSeconds,
    'key': key,
  };

  factory CacheEntry.fromJson(Map<String, dynamic> json, T Function(dynamic) fromData) {
    return CacheEntry(
      data: fromData(json['data']),
      cachedAt: DateTime.parse(json['cachedAt']),
      ttl: Duration(seconds: json['ttl']),
      key: json['key'],
    );
  }
}

class LocalCache extends ChangeNotifier {
  static final LocalCache _instance = LocalCache._internal();
  factory LocalCache() => _instance;
  LocalCache._internal();

  SharedPreferences? _prefs;
  final Map<String, CacheEntry> _memoryCache = {};
  final Map<String, DateTime> _lastSyncAt = {};
  bool _initialized = false;

  final Map<String, Duration> _defaultTTLs = {
    'tasks': const Duration(minutes: 5),
    'rewards': const Duration(minutes: 5),
    'wallet': const Duration(minutes: 2),
    'family': const Duration(minutes: 10),
    'notifications': const Duration(minutes: 1),
    'permissions': const Duration(minutes: 15),
    'avatar': const Duration(hours: 1),
    'profile': const Duration(minutes: 10),
  };

  Future<void> initialize() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    await _loadMemoryCache();
    _initialized = true;
  }

  Future<void> _loadMemoryCache() async {
    final keys = _prefs?.getKeys() ?? {};
    for (final key in keys) {
      if (key.startsWith('cache_')) {
        try {
          final jsonStr = _prefs?.getString(key);
          if (jsonStr != null) {
            final json = jsonDecode(jsonStr) as Map<String, dynamic>;
            final cacheKey = key.substring(6);
            final entry = CacheEntry.fromJson(json, (data) => data);
            if (!entry.isExpired) {
              _memoryCache[cacheKey] = entry;
            } else {
              await _prefs?.remove(key);
            }
          }
        } catch (e) {
          await _prefs?.remove(key);
        }
      }
    }
  }

  Future<void> put<T>(String key, T data, {Duration? ttl}) async {
    final effectiveTTL = ttl ?? _defaultTTLs[key.split('_').first] ?? const Duration(minutes: 5);
    final entry = CacheEntry<T>(
      data: data,
      cachedAt: DateTime.now(),
      ttl: effectiveTTL,
      key: key,
    );

    _memoryCache[key] = entry;
    await _persistCache(key, entry);
    notifyListeners();
  }

  T? get<T>(String key) {
    final entry = _memoryCache[key];
    if (entry == null) return null;
    if (entry.isExpired) {
      _memoryCache.remove(key);
      _prefs?.remove('cache_$key');
      return null;
    }
    return entry.data as T?;
  }

  Future<void> remove(String key) async {
    _memoryCache.remove(key);
    await _prefs?.remove('cache_$key');
    notifyListeners();
  }

  Future<void> clear() async {
    final keys = _prefs?.getKeys() ?? {};
    for (final key in keys) {
      if (key.startsWith('cache_')) {
        await _prefs?.remove(key);
      }
    }
    _memoryCache.clear();
    notifyListeners();
  }

  Future<void> _persistCache<T>(String key, CacheEntry<T> entry) async {
    try {
      final json = jsonEncode(entry.toJson());
      await _prefs?.setString('cache_$key', json);
    } catch (e) {
      if (kDebugMode) debugPrint('[LocalCache] Failed to persist cache for $key: $e');
    }
  }

  void setLastSyncTime(String domain, DateTime time) {
    _lastSyncAt[domain] = time;
  }

  DateTime? getLastSyncTime(String domain) {
    return _lastSyncAt[domain];
  }

  bool needsSync(String domain, {Duration? maxAge}) {
    final lastSync = _lastSyncAt[domain];
    if (lastSync == null) return true;
    final age = maxAge ?? _defaultTTLs[domain] ?? const Duration(minutes: 5);
    return DateTime.now().difference(lastSync) > age;
  }

  int get size => _memoryCache.length;

  Map<String, dynamic> getStats() {
    int expiredCount = 0;
    for (final entry in _memoryCache.values) {
      if (entry.isExpired) expiredCount++;
    }
    return {
      'totalEntries': _memoryCache.length,
      'expiredEntries': expiredCount,
      'activeEntries': _memoryCache.length - expiredCount,
      'persistedKeys': _prefs?.getKeys().where((k) => k.startsWith('cache_')).length ?? 0,
    };
  }
}

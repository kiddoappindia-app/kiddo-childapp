import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecurityService extends ChangeNotifier {
  static final SecurityService _instance = SecurityService._internal();
  factory SecurityService() => _instance;
  SecurityService._internal();

  /// Non-reversible short identifier used in debug logs. Child, event and
  /// session identifiers must never be printed verbatim.
  static String _redact(String value) {
    if (value.isEmpty) return '<empty>';
    final digest = sha256.convert(utf8.encode(value)).toString();
    return 'redacted:${digest.substring(0, 8)}';
  }

  SharedPreferences? _prefs;
  final Map<String, List<DateTime>> _requestTimestamps = {};
  final Set<String> _processedEventIds = {};
  final Map<String, DateTime> _tokenIssuedAt = {};
  bool _initialized = false;

  static const int _maxRequestsPerMinute = 60;
  static const int _maxPinAttempts = 5;
  static const Duration _pinLockDuration = Duration(minutes: 15);
  static const Duration _tokenMaxAge = Duration(hours: 24);

  Future<void> initialize() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    await _loadProcessedEvents();
    _initialized = true;
  }

  bool checkRateLimit(String identifier) {
    final now = DateTime.now();
    final timestamps = _requestTimestamps[identifier] ?? [];

    final recentTimestamps = timestamps.where(
      (t) => now.difference(t).inSeconds < 60,
    ).toList();

    if (recentTimestamps.length >= _maxRequestsPerMinute) {
      if (kDebugMode) {
        debugPrint('[Security] Rate limit exceeded for: ${_redact(identifier)}');
      }
      return false;
    }

    recentTimestamps.add(now);
    _requestTimestamps[identifier] = recentTimestamps;
    return true;
  }

  bool isDuplicateEvent(String eventId) {
    if (_processedEventIds.contains(eventId)) {
      if (kDebugMode) {
        debugPrint('[Security] Duplicate event detected: ${_redact(eventId)}');
      }
      return true;
    }

    _processedEventIds.add(eventId);
    if (_processedEventIds.length > 10000) {
      final toRemove = _processedEventIds.take(5000).toList();
      _processedEventIds.removeAll(toRemove);
    }
    _saveProcessedEvents();
    return false;
  }

  String generateClientId() {
    final random = Random.secure();
    final values = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(values);
  }

  String signPayload(Map<String, dynamic> payload, String secret) {
    final jsonStr = jsonEncode(payload);
    final hmac = Hmac(sha256, utf8.encode(secret));
    final digest = hmac.convert(utf8.encode(jsonStr));
    return digest.toString();
  }

  bool verifySignature(Map<String, dynamic> payload, String signature, String secret) {
    final expectedSignature = signPayload(payload, secret);
    return expectedSignature == signature;
  }

  bool isTokenValid(String token) {
    final issuedAt = _tokenIssuedAt[token];
    if (issuedAt == null) return false;
    return DateTime.now().difference(issuedAt) < _tokenMaxAge;
  }

  void recordTokenIssued(String token) {
    _tokenIssuedAt[token] = DateTime.now();
  }

  void revokeToken(String token) {
    _tokenIssuedAt.remove(token);
  }

  Future<bool> checkPinAttempts(String userId) async {
    final key = 'pin_attempts_$userId';
    final lockedUntil = _prefs?.getString('pin_locked_$userId');

    if (lockedUntil != null) {
      final lockTime = DateTime.parse(lockedUntil);
      if (DateTime.now().isBefore(lockTime)) {
        if (kDebugMode) {
          debugPrint('[Security] Account locked for user: ${_redact(userId)}');
        }
        return false;
      } else {
        await _prefs?.remove(key);
        await _prefs?.remove('pin_locked_$userId');
      }
    }

    return true;
  }

  Future<void> recordPinAttempt(String userId, {required bool success}) async {
    final key = 'pin_attempts_$userId';
    if (success) {
      await _prefs?.remove(key);
      await _prefs?.remove('pin_locked_$userId');
      return;
    }

    final attempts = (_prefs?.getInt(key) ?? 0) + 1;
    await _prefs?.setInt(key, attempts);

    if (attempts >= _maxPinAttempts) {
      final lockUntil = DateTime.now().add(_pinLockDuration);
      await _prefs?.setString('pin_locked_$userId', lockUntil.toIso8601String());
      if (kDebugMode) {
        debugPrint(
          '[Security] Account locked for user: ${_redact(userId)} '
          'until $lockUntil',
        );
      }
    }
  }

  bool validateQueueIntegrity(List<Map<String, dynamic>> queue) {
    for (final operation in queue) {
      final id = operation['id'];
      final timestamp = operation['createdAt'];
      final signature = operation['signature'];

      if (id == null || timestamp == null) {
        if (kDebugMode) {
          debugPrint('[Security] Queue tamper detected: missing fields');
        }
        return false;
      }

      if (signature != null) {
        final payload = Map<String, dynamic>.from(operation)..remove('signature');
        if (!verifySignature(payload, signature, 'queue_secret')) {
          if (kDebugMode) {
            debugPrint('[Security] Queue tamper detected: invalid signature');
          }
          return false;
        }
      }
    }
    return true;
  }

  String hashRefreshToken(String token) {
    return sha256.convert(utf8.encode(token)).toString();
  }

  Future<void> _loadProcessedEvents() async {
    final events = _prefs?.getStringList('processed_events') ?? [];
    _processedEventIds.addAll(events);
  }

  Future<void> _saveProcessedEvents() async {
    final eventsList = _processedEventIds.toList();
    if (eventsList.length > 5000) {
      await _prefs?.setStringList('processed_events', eventsList.sublist(eventsList.length - 5000));
    } else {
      await _prefs?.setStringList('processed_events', eventsList);
    }
  }

  Map<String, dynamic> getSecurityStats() {
    return {
      'processedEvents': _processedEventIds.length,
      'trackedTokens': _tokenIssuedAt.length,
      'rateLimitedIdentifiers': _requestTimestamps.length,
    };
  }
}

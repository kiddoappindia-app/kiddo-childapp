import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kiddo_shared/services/logger.dart';

/// Secure key/value storage for auth sessions.
///
/// Every operation is failure-tolerant: a broken keystore (corrupted values,
/// missing desktop/web plugin) must never crash or hang app startup — reads
/// return null and writes/deletes are best-effort.
class SecureStorage {
  SecureStorage._();

  static const _storage = FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _refreshTokenKey = 'auth_refresh_token';
  static const _userKey = 'auth_user';
  static const _teacherTokenKey = 'teacher_token';
  static const _teacherKey = 'teacher_data';

  static Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      Logger.warning('SecureStorage read failed for "$key": $e');
      return null;
    }
  }

  static Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      Logger.warning('SecureStorage write failed for "$key": $e');
    }
  }

  static Future<void> _delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      Logger.warning('SecureStorage delete failed for "$key": $e');
    }
  }

  static Future<void> saveToken(String token) => _write(_tokenKey, token);

  static Future<String?> readToken() => _read(_tokenKey);

  static Future<void> saveRefreshToken(String token) => _write(_refreshTokenKey, token);

  static Future<String?> readRefreshToken() => _read(_refreshTokenKey);

  static Future<void> saveUser(String json) => _write(_userKey, json);

  static Future<String?> readUser() => _read(_userKey);

  static Future<void> saveTeacherToken(String token) => _write(_teacherTokenKey, token);

  static Future<String?> readTeacherToken() => _read(_teacherTokenKey);

  static Future<void> saveTeacher(String json) => _write(_teacherKey, json);

  static Future<String?> readTeacher() => _read(_teacherKey);

  static Future<void> clearAuth() async {
    await _delete(_tokenKey);
    await _delete(_refreshTokenKey);
    await _delete(_userKey);
  }

  static Future<void> clearTeacher() async {
    await _delete(_teacherTokenKey);
    await _delete(_teacherKey);
  }

  static Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      Logger.warning('SecureStorage clearAll failed: $e');
    }
  }
}

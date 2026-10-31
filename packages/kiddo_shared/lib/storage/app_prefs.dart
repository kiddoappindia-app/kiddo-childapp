import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences-backed app preferences.
///
/// Pages must never access storage directly; use this service instead.
class AppPrefs {
  AppPrefs._();

  static const _lastLoginIdKey = 'last_login_id';
  static const _lastLoginRoleKey = 'last_login_role';

  static Future<String?> getLastLoginId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastLoginIdKey);
  }

  static Future<void> setLastLoginId(String? id) async {
    final prefs = await SharedPreferences.getInstance();
    if (id != null) {
      await prefs.setString(_lastLoginIdKey, id);
    } else {
      await prefs.remove(_lastLoginIdKey);
    }
  }

  static Future<String?> getLastLoginRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastLoginRoleKey);
  }

  static Future<void> setLastLoginRole(String? role) async {
    final prefs = await SharedPreferences.getInstance();
    if (role != null) {
      await prefs.setString(_lastLoginRoleKey, role);
    } else {
      await prefs.remove(_lastLoginRoleKey);
    }
  }
}
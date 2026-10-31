import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:kiddo_shared/models/user.dart' as app_model;
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/storage/secure_storage.dart';
import 'package:kiddo_shared/services/logger.dart';

/// Single source of truth for the authenticated session.
///
/// Replaces the pattern of manually caching user info in multiple providers.
/// All UI should read user state from this service rather than duplicating
/// session management.
class CurrentUserService extends ChangeNotifier {
  app_model.User? _user;
  String? _token;
  bool _loading = true;
  bool _isOffline = false;

  app_model.User? get user => _user;
  String? get token => _token;
  bool get loading => _loading;
  bool get isLoggedIn => _user != null;
  bool get isParent => _user?.isParent ?? false;
  bool get isChild => _user?.isChild ?? false;
  bool get isTeacher => _user?.role == 'teacher';
  bool get isOffline => _isOffline;

  String? get userId => _user?.id;
  String? get firstName => _user?.firstName;
  String? get lastName => _user?.lastName;
  String? get email => _user?.email;
  String? get role => _user?.role;
  int get level => _user?.level ?? 1;
  int get xp => _user?.xp ?? 0;
  int get points => _user?.points ?? 0;

  /// Load session from secure storage on startup.
  Future<void> loadSession() async {
    _loading = true;
    notifyListeners();

    final token = await SecureStorage.readToken();
    final refreshToken = await SecureStorage.readRefreshToken();
    final userJson = await SecureStorage.readUser();

    if (token != null && userJson != null) {
      _token = token;
      _user = app_model.User.fromJson(jsonDecode(userJson));
      ApiService.setToken(token);
      _loading = false;
      notifyListeners();
    } else if (refreshToken != null) {
      try {
        final response = await ApiService.post(Endpoints.authRefresh, body: {
          'refreshToken': refreshToken,
        });
        _token = response['accessToken'];
        ApiService.setToken(_token);
        await SecureStorage.saveToken(_token!);
        final me = await ApiService.get(Endpoints.authMe);
        _user = app_model.User.fromJson(me);
        await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
        _loading = false;
        notifyListeners();
      } catch (e) {
        Logger.error('Token refresh failed: $e');
        _isOffline = true;
        _loading = false;
        notifyListeners();
      }
    } else {
      _loading = false;
      notifyListeners();
    }
  }

  /// Set session after login/register.
  void setSession({
    required String token,
    String? refreshToken,
    required app_model.User user,
  }) {
    _token = token;
    _user = user;
    ApiService.setToken(token);
    notifyListeners();
  }

  /// Refresh user profile from backend.
  Future<void> refreshProfile() async {
    if (_token == null) return;

    try {
      final response = await ApiService.get(Endpoints.authMe);
      _user = app_model.User.fromJson(response);
      await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
      notifyListeners();
    } catch (e) {
      Logger.error('Failed to refresh profile: $e');
    }
  }

  /// Update user profile.
  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? avatar,
    app_model.UserSettings? settings,
  }) async {
    final body = <String, dynamic>{};
    if (firstName != null) body['firstName'] = firstName;
    if (lastName != null) body['lastName'] = lastName;
    if (avatar != null) body['avatar'] = avatar;
    if (settings != null) body['settings'] = settings.toJson();

    final response = await ApiService.patch(Endpoints.usersMe, body: body);
    _user = app_model.User.fromJson(response);
    await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
    notifyListeners();
  }

  /// Clear session.
  Future<void> clearSession() async {
    _token = null;
    _user = null;
    ApiService.setToken(null);
    await SecureStorage.clearAuth();
    notifyListeners();
  }

  /// Mark offline state.
  void setOffline(bool value) {
    _isOffline = value;
    notifyListeners();
  }
}

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kiddo_shared/models/user.dart' as app_model;
import 'package:kiddo_child/features/auth/data/repositories/auth_repository.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/services/push_notification_service.dart';
import 'package:kiddo_shared/services/logger.dart';
import 'package:kiddo_shared/storage/secure_storage.dart';

class AuthProvider extends ChangeNotifier {
  app_model.User? _user;
  String? _token;
  String? _refreshToken;
  Future<String?>? _refreshInFlight;
  bool _loading = true;
  bool _isOffline = false;
  bool _loggingOut = false;

  app_model.User? get user => _user;
  String? get token => _token;
  bool get loading => _loading;
  bool get isLoggedIn => _user != null;
  bool get isParent => _user?.isParent ?? false;
  bool get isChild => _user?.isChild ?? false;
  bool get isOffline => _isOffline;

  /// Stable key for the current login. Widgets/providers can use it to clear
  /// cached state whenever a different child signs in (or a user logs out).
  String? get sessionKey => _user?.id;

  AuthProvider() {
    ApiService.onUnauthorized = () {
      logout();
    };
    ApiService.onRefreshToken = refreshSession;
    _loadSession();
  }

  /// Single-flight refresh used by [ApiService] after a 401. Returns a new
  /// access token, or null when the refresh token is missing/expired.
  Future<String?> refreshSession() async {
    if (_refreshInFlight != null) return _refreshInFlight;

    final pending = () async {
      try {
        final token = _refreshToken ?? await SecureStorage.readRefreshToken();
        if (token == null || token.isEmpty) return null;

        final result = await AuthRepository.refreshToken(token);
        final accessToken = result['accessToken'] as String?;
        if (accessToken == null || accessToken.isEmpty) return null;

        _token = accessToken;
        _refreshToken = (result['refreshToken'] as String?) ?? token;
        ApiService.setToken(accessToken);
        await SecureStorage.saveToken(accessToken);
        if (_refreshToken != null) {
          await SecureStorage.saveRefreshToken(_refreshToken!);
        }
        return accessToken;
      } catch (e) {
        Logger.warning('Token refresh failed: $e');
        return null;
      } finally {
        _refreshInFlight = null;
      }
    }();

    _refreshInFlight = pending;
    return pending;
  }

  Future<void> _loadSession() async {
    try {
      final token = await SecureStorage.readToken();
      final refreshToken = await SecureStorage.readRefreshToken();
      final userJson = await SecureStorage.readUser();

      if (token != null && userJson != null) {
        _token = token;
        _refreshToken = refreshToken;
        _user = app_model.User.fromJson(jsonDecode(userJson));
        ApiService.setToken(token);
        await PushNotificationService().setAuthenticated(true);
        _loading = false;
        notifyListeners();
        await _refreshSessionSilently();
      } else if (refreshToken != null) {
        try {
          final result = await AuthRepository.refreshToken(refreshToken);
          _token = result['accessToken'];
          _refreshToken = result['refreshToken'] ?? refreshToken;
          ApiService.setToken(_token);
          await SecureStorage.saveToken(_token!);
          if (_refreshToken != null) {
            await SecureStorage.saveRefreshToken(_refreshToken!);
          }
          final response = await AuthRepository.fetchMe();
          _user = app_model.User.fromJson(response);
          await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
          await PushNotificationService().setAuthenticated(true);
        } catch (e) {
          Logger.error('Token refresh failed: $e');
          await _clearSession();
        }
      }
    } catch (e) {
      // Corrupted cached session (or storage failure) must never block startup.
      Logger.error('Session restore failed: $e');
      await _clearSession();
    } finally {
      if (_loading) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _refreshSessionSilently() async {
    try {
      final response = await AuthRepository.fetchMe();
      _user = app_model.User.fromJson(response);
      await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
      await PushNotificationService().setAuthenticated(true);
      notifyListeners();
    } on AuthException {
      await _clearSession();
      _isOffline = false;
      notifyListeners();
    } catch (e) {
      Logger.warning('Session refresh failed (keeping cached session): $e');
      _isOffline = true;
      notifyListeners();
    }
  }

  Future<void> _clearSession() async {
    _token = null;
    _refreshToken = null;
    _user = null;
    ApiService.setToken(null);
    await SecureStorage.clearAuth();
  }

  static void _requireFirebase() {
    if (Firebase.apps.isEmpty) {
      throw Exception(
        'Firebase is not available here. '
        'Use your login code / PIN, or sign in with the KidDo Parent app.',
      );
    }
  }

  /// Administrative roles are web-only. The backend also enforces this, but
  /// the client must not create a session for them either.
  static const Set<String> _adminRoles = {
    'super_admin',
    'manager',
    'school_admin',
    'admin',
  };

  static void _assertMobileAccount(app_model.User user) {
    if (_adminRoles.contains(user.role)) {
      throw const ApiException(
        'This account is for Kiddo administration and can only be used on the web portal.',
        code: 'ADMIN_ACCOUNT_MOBILE_ACCESS_DENIED',
        statusCode: 403,
      );
    }
  }

  /// Maps Firebase auth error codes to user-friendly messages.
  static String _firebaseAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }

  Future<void> login(String identifier, String password, String role) async {
    if (role == 'parent') {
      _requireFirebase();
      try {
        final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: identifier.trim(),
          password: password,
        );
        final idToken = await credential.user?.getIdToken(true);
        if (idToken == null || idToken.isEmpty) {
          throw Exception('Unable to get Firebase ID token');
        }

        final response = await AuthRepository.loginMobile(idToken);

        _token = response['accessToken'];
        _refreshToken = response['refreshToken'];
        _user = app_model.User.fromJson(response['user']);
        _assertMobileAccount(_user!);
        ApiService.setToken(_token);

        await SecureStorage.saveToken(_token!);
        if (_refreshToken != null) {
          await SecureStorage.saveRefreshToken(_refreshToken!);
        }
        await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
        await PushNotificationService().setAuthenticated(true);

        notifyListeners();
        return;
      } on ApiException {
        rethrow;
      } on FirebaseAuthException catch (e) {
        throw Exception(_firebaseAuthErrorMessage(e));
      }
    }

    final response = await AuthRepository.loginParent(identifier, password);

    _token = response['accessToken'];
    _refreshToken = response['refreshToken'];
    _user = app_model.User.fromJson(response['user']);
    ApiService.setToken(_token);

    await SecureStorage.saveToken(_token!);
    if (_refreshToken != null) {
      await SecureStorage.saveRefreshToken(_refreshToken!);
    }
    await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
    await PushNotificationService().setAuthenticated(true);

    notifyListeners();
  }

  Future<void> loginChildWithCode(String code) async {
    final response = await AuthRepository.loginChild(code);

    _token = response['accessToken'];
    _refreshToken = response['refreshToken'];
    _user = app_model.User.fromJson(response['user']);
    ApiService.setToken(_token);

    await SecureStorage.saveToken(_token!);
    if (_refreshToken != null) {
      await SecureStorage.saveRefreshToken(_refreshToken!);
    }
    await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
    await PushNotificationService().setAuthenticated(true);

    notifyListeners();
  }

  Future<void> loginChildWithPin(String identifier, String pin) async {
    final response = await AuthRepository.loginChildPin(identifier, pin);

    _token = response['accessToken'];
    _refreshToken = response['refreshToken'];
    _user = app_model.User.fromJson(response['user']);
    ApiService.setToken(_token);

    await SecureStorage.saveToken(_token!);
    if (_refreshToken != null) {
      await SecureStorage.saveRefreshToken(_refreshToken!);
    }
    await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
    await PushNotificationService().setAuthenticated(true);

    notifyListeners();
  }

  Future<void> loginWithGoogle() async {
    _requireFirebase();
    final GoogleSignIn googleSignIn = GoogleSignIn(
      serverClientId: '16467957516-vs5ig00r7vm3s5hm8gnkbtc0qlfqst4n.apps.googleusercontent.com',
    );
    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

    if (googleUser == null) {
      return;
    }

    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final String? accessToken = googleAuth.accessToken;
    final String? idToken = googleAuth.idToken;

    if (accessToken == null || idToken == null) {
      throw Exception('Google authentication failed. Please try again.');
    }

    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: accessToken,
      idToken: idToken,
    );

    try {
      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final firebaseIdToken = await userCredential.user?.getIdToken(true);

      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        throw Exception('Unable to get Firebase ID token');
      }

      final response = await AuthRepository.loginMobile(firebaseIdToken);

      _token = response['accessToken'];
      _refreshToken = response['refreshToken'];
      _user = app_model.User.fromJson(response['user']);
      _assertMobileAccount(_user!);
      ApiService.setToken(_token);

      await SecureStorage.saveToken(_token!);
      if (_refreshToken != null) {
        await SecureStorage.saveRefreshToken(_refreshToken!);
      }
      await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
      await PushNotificationService().setAuthenticated(true);

      notifyListeners();
    } on FirebaseAuthException catch (e) {
      throw Exception(_firebaseAuthErrorMessage(e));
    }
  }

  Future<void> register({
    required String firstName,
    String? lastName,
    required String familyName,
    required String email,
    required String password,
  }) async {
    _requireFirebase();
    UserCredential? credential;
    try {
      credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_firebaseAuthErrorMessage(e));
    }

    await credential.user?.updateDisplayName(
      [firstName.trim(), if (lastName != null && lastName.trim().isNotEmpty) lastName.trim()].join(' '),
    );

    final idToken = await credential.user?.getIdToken(true);
    if (idToken == null || idToken.isEmpty) {
      throw Exception('Unable to get Firebase ID token');
    }

    try {
      final response = await AuthRepository.register(
        firstName: firstName,
        lastName: lastName,
        familyName: familyName,
        email: email,
        idToken: idToken,
        // Also persist a password hash on the backend so username/password
        // login keeps working as a fallback when Firebase is unavailable.
        password: password,
      );

      _token = response['accessToken'];
      _refreshToken = response['refreshToken'];
      _user = app_model.User.fromJson(response['user']);
      ApiService.setToken(_token);

      await SecureStorage.saveToken(_token!);
      if (_refreshToken != null) {
        await SecureStorage.saveRefreshToken(_refreshToken!);
      }
      await SecureStorage.saveUser(jsonEncode(_user!.toJson()));
      await PushNotificationService().setAuthenticated(true);

      notifyListeners();
    } catch (e) {
      // Backend registration failed — clean up the orphaned Firebase user
      try {
        await credential.user?.delete();
      } catch (deleteError) {
        Logger.warning('Failed to clean up orphaned Firebase user: $deleteError');
      }
      rethrow;
    }
  }

  Future<void> refreshProfile() async {
    if (_token == null) return;

    final response = await AuthRepository.fetchMe();
    _user = app_model.User.fromJson(response);

    await SecureStorage.saveUser(jsonEncode(_user!.toJson()));

    notifyListeners();
  }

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

    final response = await AuthRepository.updateProfile(body);
    _user = app_model.User.fromJson(response);

    await SecureStorage.saveUser(jsonEncode(_user!.toJson()));

    notifyListeners();
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await AuthRepository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> logout() async {
    // A 401 during the token-unregister call must not recurse into logout.
    if (_loggingOut) return;
    _loggingOut = true;
    try {
      try {
        final firebaseUser = FirebaseAuth.instance.currentUser;
        if (firebaseUser != null) {
          await FirebaseAuth.instance.signOut();
        }
        final googleSignIn = GoogleSignIn();
        if (await googleSignIn.isSignedIn()) {
          await googleSignIn.signOut();
        }
      } catch (e) {
        Logger.warning('Sign out error: $e');
      }

      // Server-side token removal must happen while the Authorization header
      // is still present. Firebase's token is deleted afterwards so the next
      // child on this device does not receive the previous child's messages.
      await PushNotificationService().unregisterToken();
      await _clearSession();
      _isOffline = false;
      notifyListeners();
    } finally {
      _loggingOut = false;
    }
  }

  Future<dynamic> fetchFamilyMembers() async {
    try {
      return await AuthRepository.fetchFamilyMembers();
    } catch (e) {
      Logger.error('Failed to fetch family members: $e');
      return [];
    }
  }

  Future<void> addChild(Map<String, dynamic> body) async {
    try {
      await AuthRepository.addChild(body);
    } catch (e) {
      Logger.error('Failed to add child: $e');
      rethrow;
    }
  }

  Future<void> updateChild(String childId, Map<String, dynamic> body) async {
    try {
      await AuthRepository.updateChild(childId, body);
    } catch (e) {
      Logger.error('Failed to update child: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> regenerateChildCode(String childId) async {
    try {
      return await AuthRepository.regenerateChildCode(childId);
    } catch (e) {
      Logger.error('Failed to regenerate code: $e');
      rethrow;
    }
  }
}

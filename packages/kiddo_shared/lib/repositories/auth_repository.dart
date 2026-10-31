import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';

class AuthRepository {
  AuthRepository._();

  // ── Session ───────────────────────────────────────────────────────────

  static Future<dynamic> fetchMe() =>
      ApiService.get(Endpoints.authMe);

  static Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    final response = await ApiService.post(
      Endpoints.authRefresh,
      body: {'refreshToken': refreshToken},
      allowRefresh: false,
    );
    return response as Map<String, dynamic>;
  }

  // ── Login ─────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> loginFirebase(String idToken) async {
    final response = await ApiService.post(Endpoints.authFirebase, body: {
      'idToken': idToken,
    });
    return response as Map<String, dynamic>;
  }

  /// Dedicated mobile login flow. The backend rejects administrative accounts
  /// here with ADMIN_ACCOUNT_MOBILE_ACCESS_DENIED.
  static Future<Map<String, dynamic>> loginMobile(String idToken) async {
    final response = await ApiService.post(Endpoints.authMobileLogin, body: {
      'idToken': idToken,
    });
    return response as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> loginChild(String code, {String? deviceId, String? platform, String? osVersion, String? appVersion}) async {
    final response = await ApiService.post(Endpoints.authChildrenLogin, body: {
      'code': code.trim().toUpperCase(),
      'deviceId': ?deviceId,
      'platform': ?platform,
      'osVersion': ?osVersion,
      'appVersion': ?appVersion,
    });
    return response as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> loginChildPin(String identifier, String pin, {String? deviceId, String? platform, String? osVersion, String? appVersion}) async {
    final response = await ApiService.post(Endpoints.authChildPinLogin, body: {
      'identifier': identifier.trim(),
      'pin': pin,
      'deviceId': ?deviceId,
      'platform': ?platform,
      'osVersion': ?osVersion,
      'appVersion': ?appVersion,
    });
    return response as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> loginParent(String identifier, String password) async {
    final response = await ApiService.post(Endpoints.authLogin, body: {
      'identifier': identifier,
      'password': password,
      'role': 'parent',
    });
    return response as Map<String, dynamic>;
  }

  // ── Register ──────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> register({
    required String firstName,
    String? lastName,
    required String familyName,
    required String email,
    required String idToken,
    String? password,
  }) async {
    final response = await ApiService.post(Endpoints.authParentRegister, body: {
      'firstName': firstName,
      'lastName': lastName,
      'familyName': familyName,
      'email': email,
      'idToken': idToken,
      // Sent so the backend also stores a password hash and the
      // username/password login keeps working as a fallback.
      if (password != null && password.isNotEmpty) 'password': password,
    });
    return response as Map<String, dynamic>;
  }

  // ── Profile ───────────────────────────────────────────────────────────

  static Future<dynamic> updateProfile(Map<String, dynamic> body) =>
      ApiService.patch(Endpoints.usersMe, body: body);

  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      ApiService.post(Endpoints.authChangePassword, body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });

  // ── Family ────────────────────────────────────────────────────────────

  static Future<dynamic> fetchFamilyMembers() =>
      ApiService.get(Endpoints.usersFamily);

  static Future<void> addChild(Map<String, dynamic> body) =>
      ApiService.post(Endpoints.authChildren(), body: body);

  static Future<void> updateChild(String childId, Map<String, dynamic> body) =>
      ApiService.patch(Endpoints.userById(childId), body: body);

  static Future<dynamic> regenerateChildCode(String childId) =>
      ApiService.post(Endpoints.userRegenerateCode(childId));

  // ── PIN Management ────────────────────────────────────────────────────

  static Future<void> setChildPin(String childId, String pin) async {
    await ApiService.post(
      Endpoints.authChildPin(childId),
      body: {'pin': pin},
    );
  }

  static Future<void> resetChildPin(String childId) async {
    await ApiService.post(Endpoints.authChildPinReset(childId));
  }

  // ── Child Management ──────────────────────────────────────────────────

  static Future<void> archiveChild(String childId) async {
    await ApiService.post(Endpoints.authChildArchive(childId));
  }

  static Future<void> deleteChild(String childId) async {
    await ApiService.delete(Endpoints.authChildDelete(childId));
  }

  static Future<bool> disableChildLogin(String childId) async {
    final response = await ApiService.post(Endpoints.authChildDisableLogin(childId));
    return response['loginDisabled'] ?? false;
  }

  static Future<void> transferChild(String childId, String toFamilyId) async {
    await ApiService.post(
      Endpoints.authChildTransfer(childId),
      body: {'toFamilyId': toFamilyId},
    );
  }
}

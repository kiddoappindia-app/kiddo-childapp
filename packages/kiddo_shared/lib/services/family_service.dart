import '../api/api_service.dart';
import '../api/endpoints.dart';
import '../models/pairing.dart';
import '../models/device.dart';
import '../models/child_permissions.dart';
import '../models/session.dart';

class FamilyService {
  // ─── Pairing ─────────────────────────────────────────────────────────
  static Future<PairingCode> generatePairingCode() async {
    final response = await ApiService.post(Endpoints.pairingCodeGenerate);
    return PairingCode.fromJson(response);
  }

  static Future<PairingQr> generatePairingQr() async {
    final response = await ApiService.post(Endpoints.pairingQrGenerate);
    return PairingQr.fromJson(response);
  }

  static Future<PairingResult> validatePairingCode(String code) async {
    final response = await ApiService.post(
      Endpoints.pairingCodeValidate,
      body: {'code': code},
    );
    return PairingResult.fromJson(response);
  }

  static Future<PairingResult> validatePairingQr(String qrData) async {
    final response = await ApiService.post(
      Endpoints.pairingQrValidate,
      body: {'qrData': qrData},
    );
    return PairingResult.fromJson(response);
  }

  static Future<void> revokePairingTokens() async {
    await ApiService.post(Endpoints.pairingRevoke);
  }

  // ─── Devices ─────────────────────────────────────────────────────────
  static Future<DeviceInfo> registerDevice(String childId, {
    required String deviceId,
    required String platform,
    String? name,
    String? osVersion,
    String? appVersion,
    String? pushToken,
  }) async {
    final response = await ApiService.post(
      Endpoints.deviceRegister(childId),
      body: {
        'deviceId': deviceId,
        'platform': platform,
        'name': ?name,
        'osVersion': ?osVersion,
        'appVersion': ?appVersion,
        'pushToken': ?pushToken,
      },
    );
    return DeviceInfo.fromJson(response);
  }

  static Future<List<DeviceInfo>> getDevices(String childId) async {
    final response = await ApiService.get(Endpoints.deviceList(childId));
    final devices = response['devices'] as List? ?? [];
    return devices.map((d) => DeviceInfo.fromJson(d)).toList();
  }

  static Future<void> renameDevice(String deviceId, String childId, String name) async {
    await ApiService.patch(
      Endpoints.deviceRename(deviceId, childId),
      body: {'name': name},
    );
  }

  static Future<void> removeDevice(String deviceId, String childId) async {
    await ApiService.delete(Endpoints.deviceRemove(deviceId, childId));
  }

  static Future<void> forceLogoutDevice(String deviceId, String childId) async {
    await ApiService.post(Endpoints.deviceForceLogout(deviceId, childId));
  }

  // ─── Permissions ─────────────────────────────────────────────────────
  static Future<ChildPermissions> getPermissions(String childId) async {
    final response = await ApiService.get(Endpoints.permissionsChild(childId));
    return ChildPermissions.fromJson(response['permissions'] ?? {});
  }

  static Future<ChildPermissions> updatePermissions(String childId, ChildPermissions permissions) async {
    final response = await ApiService.patch(
      Endpoints.permissionsChild(childId),
      body: permissions.toJson(),
    );
    return ChildPermissions.fromJson(response['permissions'] ?? {});
  }

  static Future<List<Map<String, dynamic>>> getAllPermissions() async {
    final response = await ApiService.get(Endpoints.permissionsAll);
    final children = response['children'] as List? ?? [];
    return children.cast<Map<String, dynamic>>();
  }

  // ─── Child Management ────────────────────────────────────────────────
  static Future<void> addChildPin(String childId, String pin) async {
    await ApiService.post(
      Endpoints.authChildPin(childId),
      body: {'pin': pin},
    );
  }

  static Future<void> resetChildPin(String childId) async {
    await ApiService.post(Endpoints.authChildPinReset(childId));
  }

  static Future<void> updateChild(String childId, Map<String, dynamic> data) async {
    await ApiService.patch(
      Endpoints.authChildUpdate(childId),
      body: data,
    );
  }

  static Future<void> deleteChild(String childId) async {
    await ApiService.delete(Endpoints.authChildDelete(childId));
  }

  static Future<void> archiveChild(String childId) async {
    await ApiService.post(Endpoints.authChildArchive(childId));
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

  // ─── Sessions ────────────────────────────────────────────────────────
  static Future<List<UserSession>> getSessions() async {
    final response = await ApiService.get(Endpoints.authSessions);
    final sessions = response['sessions'] as List? ?? [];
    return sessions.map((s) => UserSession.fromJson(s)).toList();
  }

  static Future<void> revokeSession(String sessionId) async {
    await ApiService.delete(Endpoints.authRevokeSession(sessionId));
  }

  static Future<void> revokeAllSessions() async {
    await ApiService.delete(Endpoints.authSessions);
  }
}

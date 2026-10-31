import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/storage/secure_storage.dart';

class TeacherRepository {
  TeacherRepository._();

  // ── Auth ──────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> activate({
    required String teacherCode,
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(Endpoints.teacherActivate, body: {
      'teacherCode': teacherCode.trim().toUpperCase(),
      'email': email.trim().toLowerCase(),
      'password': password,
    });
    return response as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final response = await ApiService.post(Endpoints.teacherLogin, body: {
      'identifier': identifier.trim(),
      'password': password,
    });
    return response as Map<String, dynamic>;
  }

  static Future<void> saveSession(String token, String teacherJson) async {
    ApiService.setToken(token);
    await SecureStorage.saveTeacherToken(token);
    await SecureStorage.saveTeacher(teacherJson);
  }

  static Future<String?> readToken() => SecureStorage.readTeacherToken();

  static Future<String?> readTeacherJson() => SecureStorage.readTeacher();

  static Future<void> clearSession() async {
    ApiService.setToken(null);
    await SecureStorage.clearTeacher();
  }

  // ── Dashboard ─────────────────────────────────────────────────────────

  static Future<dynamic> fetchDashboard() =>
      ApiService.get(Endpoints.teacherDashboard);

  // ── Classes ───────────────────────────────────────────────────────────

  static Future<dynamic> fetchClasses() =>
      ApiService.get(Endpoints.teacherClasses);

  static Future<dynamic> createClass({
    required String className,
    required int grade,
    String? description,
  }) =>
      ApiService.post(Endpoints.teacherClasses, body: {
        'className': className,
        'grade': grade,
        'description': description ?? '',
      });

  static Future<dynamic> updateClass(String classId, Map<String, dynamic> body) =>
      ApiService.patch(Endpoints.teacherClassById(classId), body: body);

  static Future<void> archiveClass(String classId) =>
      ApiService.delete(Endpoints.teacherClassById(classId));

  // ── Students ──────────────────────────────────────────────────────────

  static Future<dynamic> fetchClassStudents(String classId) =>
      ApiService.get(Endpoints.teacherClassStudents(classId));

  static Future<void> addStudentToClass(String classId, String childId) =>
      ApiService.post(Endpoints.teacherClassStudents(classId), body: {
        'childId': childId,
      });

  static Future<void> inviteStudentByCode(String classId, String childLoginCode) =>
      ApiService.post(Endpoints.teacherClassInvite(classId), body: {
        'childLoginCode': childLoginCode,
      });

  static Future<void> removeStudentFromClass(String classId, String childId) =>
      ApiService.delete(Endpoints.teacherClassStudentRemove(classId, childId));

  // ── Tasks ─────────────────────────────────────────────────────────────

  static Future<void> createTask(Map<String, dynamic> body) =>
      ApiService.post(Endpoints.teacherTasks, body: body);

  static Future<void> awardBonusPoints({
    required String childId,
    required int points,
    required String reason,
  }) =>
      ApiService.post(Endpoints.teacherBonus, body: {
        'childId': childId,
        'points': points,
        'reason': reason,
      });

  // ── Leaderboard ───────────────────────────────────────────────────────

  static Future<dynamic> fetchLeaderboard(String classId) =>
      ApiService.get(Endpoints.teacherLeaderboard(classId));

  // ── Profile ───────────────────────────────────────────────────────────

  static Future<dynamic> updateProfile(Map<String, dynamic> body) =>
      ApiService.patch(Endpoints.teacherProfile, body: body);
}

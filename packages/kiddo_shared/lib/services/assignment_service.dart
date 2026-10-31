import 'package:kiddo_shared/api/api_client.dart';
import 'package:kiddo_shared/models/assignment.dart';
import 'package:kiddo_shared/services/logger.dart';

class AssignmentService {
  final ApiClient _api = ApiClient();

  Future<Assignment?> createAssignment(Map<String, dynamic> data) async {
    try {
      final resp = await _api.post('/api/v1/assignments', data: data);
      return Assignment.fromJson(resp['data']);
    } catch (e) {
      Logger.error('Failed to create assignment: $e');
      return null;
    }
  }

  Future<List<Assignment>> getTeacherAssignments({String? classId, String? status}) async {
    try {
      final params = <String, dynamic>{};
      if (classId != null) params['classId'] = classId;
      if (status != null) params['status'] = status;
      final resp = await _api.get('/api/v1/assignments/teacher', queryParams: params);
      return (resp['data'] as List).map((a) => Assignment.fromJson(a)).toList();
    } catch (e) {
      Logger.error('Failed to get teacher assignments: $e');
      return [];
    }
  }

  Future<List<Assignment>> getClassAssignments(String classId, {String? status}) async {
    try {
      final params = <String, dynamic>{};
      if (status != null) params['status'] = status;
      final resp = await _api.get('/api/v1/assignments/class/$classId', queryParams: params);
      return (resp['data'] as List).map((a) => Assignment.fromJson(a)).toList();
    } catch (e) {
      Logger.error('Failed to get class assignments: $e');
      return [];
    }
  }

  Future<List<Assignment>> getStudentAssignments({String? classId, String? status}) async {
    try {
      final params = <String, dynamic>{};
      if (classId != null) params['classId'] = classId;
      if (status != null) params['status'] = status;
      final resp = await _api.get('/api/v1/assignments/student/me', queryParams: params);
      return (resp['data'] as List).map((a) => Assignment.fromJson(a)).toList();
    } catch (e) {
      Logger.error('Failed to get student assignments: $e');
      return [];
    }
  }

  Future<Assignment?> getAssignment(String assignmentId) async {
    try {
      final resp = await _api.get('/api/v1/assignments/$assignmentId');
      return Assignment.fromJson(resp['data']);
    } catch (e) {
      Logger.error('Failed to get assignment: $e');
      return null;
    }
  }

  Future<void> submitAssignment(String assignmentId, Map<String, dynamic> submission) async {
    try {
      await _api.post('/api/v1/assignments/$assignmentId/submit', data: submission);
    } catch (e) {
      Logger.error('Failed to submit assignment: $e');
      rethrow;
    }
  }

  Future<void> gradeSubmission(String assignmentId, String studentId, int grade, String feedback) async {
    try {
      await _api.post('/api/v1/assignments/$assignmentId/grade/$studentId', data: {
        'grade': grade,
        'feedback': feedback,
      });
    } catch (e) {
      Logger.error('Failed to grade submission: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getAssignmentStats(String classId) async {
    try {
      final resp = await _api.get('/api/v1/assignments/class/$classId/stats');
      return resp['data'];
    } catch (e) {
      Logger.error('Failed to get assignment stats: $e');
      return {};
    }
  }
}

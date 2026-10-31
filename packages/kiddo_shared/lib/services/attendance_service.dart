import 'package:kiddo_shared/api/api_client.dart';
import 'package:kiddo_shared/models/attendance.dart';
import 'package:kiddo_shared/services/logger.dart';

class AttendanceService {
  final ApiClient _api = ApiClient();

  Future<void> markAttendance(String classId, DateTime date, List<Map<String, dynamic>> records) async {
    try {
      await _api.post('/api/v1/attendance', data: {
        'classId': classId,
        'date': date.toIso8601String(),
        'records': records,
      });
    } catch (e) {
      Logger.error('Failed to mark attendance: $e');
      rethrow;
    }
  }

  Future<void> finalizeAttendance(String classId, DateTime date) async {
    try {
      await _api.post('/api/v1/attendance/finalize', data: {
        'classId': classId,
        'date': date.toIso8601String(),
      });
    } catch (e) {
      Logger.error('Failed to finalize attendance: $e');
      rethrow;
    }
  }

  Future<AttendanceRecord?> getAttendance(String classId, DateTime date) async {
    try {
      final resp = await _api.get('/api/v1/attendance', queryParams: {
        'classId': classId,
        'date': date.toIso8601String(),
      });
      return resp['data'] != null ? AttendanceRecord.fromJson(resp['data']) : null;
    } catch (e) {
      Logger.error('Failed to get attendance: $e');
      return null;
    }
  }

  Future<List<StudentAttendanceHistory>> getStudentAttendanceHistory(String studentId, {int months = 6}) async {
    try {
      final resp = await _api.get('/api/v1/attendance/student/$studentId/history', queryParams: {
        'months': months,
      });
      return (resp['data'] as List).map((r) => StudentAttendanceHistory.fromJson(r)).toList();
    } catch (e) {
      Logger.error('Failed to get attendance history: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getAttendanceStats(String classId, DateTime startDate, DateTime endDate) async {
    try {
      final resp = await _api.get('/api/v1/attendance/stats/$classId', queryParams: {
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
      });
      return resp['data'];
    } catch (e) {
      Logger.error('Failed to get attendance stats: $e');
      return {};
    }
  }
}

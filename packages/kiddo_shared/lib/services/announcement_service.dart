import 'package:kiddo_shared/api/api_client.dart';
import 'package:kiddo_shared/models/announcement.dart';
import 'package:kiddo_shared/services/logger.dart';

class AnnouncementService {
  final ApiClient _api = ApiClient();

  Future<Announcement?> createAnnouncement(Map<String, dynamic> data) async {
    try {
      final resp = await _api.post('/api/v1/announcements', data: data);
      return Announcement.fromJson(resp['data']);
    } catch (e) {
      Logger.error('Failed to create announcement: $e');
      return null;
    }
  }

  Future<List<Announcement>> getTeacherAnnouncements() async {
    try {
      final resp = await _api.get('/api/v1/announcements/teacher');
      return (resp['data'] as List).map((a) => Announcement.fromJson(a)).toList();
    } catch (e) {
      Logger.error('Failed to get teacher announcements: $e');
      return [];
    }
  }

  Future<List<Announcement>> getStudentAnnouncements({String? classId}) async {
    try {
      final params = <String, dynamic>{};
      if (classId != null) params['classId'] = classId;
      final resp = await _api.get('/api/v1/announcements/student', queryParams: params);
      return (resp['data'] as List).map((a) => Announcement.fromJson(a)).toList();
    } catch (e) {
      Logger.error('Failed to get student announcements: $e');
      return [];
    }
  }

  Future<List<Announcement>> getParentAnnouncements(List<String> classIds) async {
    try {
      final resp = await _api.get('/api/v1/announcements/parent', queryParams: {
        'classIds': classIds,
      });
      return (resp['data'] as List).map((a) => Announcement.fromJson(a)).toList();
    } catch (e) {
      Logger.error('Failed to get parent announcements: $e');
      return [];
    }
  }

  Future<void> acknowledgeAnnouncement(String announcementId) async {
    try {
      await _api.post('/api/v1/announcements/$announcementId/acknowledge');
    } catch (e) {
      Logger.error('Failed to acknowledge announcement: $e');
      rethrow;
    }
  }
}

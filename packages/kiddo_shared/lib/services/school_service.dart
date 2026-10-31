import 'package:kiddo_shared/api/api_client.dart';
import 'package:kiddo_shared/models/school.dart';
import 'package:kiddo_shared/services/logger.dart';

class SchoolService {
  final ApiClient _api = ApiClient();

  Future<School?> getSchool(String schoolId) async {
    try {
      final resp = await _api.get('/api/v1/school/$schoolId');
      return School.fromJson(resp['data']);
    } catch (e) {
      Logger.error('Failed to get school: $e');
      return null;
    }
  }

  Future<List<Grade>> getGrades(String schoolId) async {
    try {
      final resp = await _api.get('/api/v1/school/$schoolId/grades');
      return (resp['data'] as List).map((g) => Grade.fromJson(g)).toList();
    } catch (e) {
      Logger.error('Failed to get grades: $e');
      return [];
    }
  }

  Future<List<Section>> getSections(String gradeId) async {
    try {
      final resp = await _api.get('/api/v1/school/grades/$gradeId/sections');
      return (resp['data'] as List).map((s) => Section.fromJson(s)).toList();
    } catch (e) {
      Logger.error('Failed to get sections: $e');
      return [];
    }
  }

  Future<List<Subject>> getSubjects(String schoolId) async {
    try {
      final resp = await _api.get('/api/v1/school/$schoolId/subjects');
      return (resp['data'] as List).map((s) => Subject.fromJson(s)).toList();
    } catch (e) {
      Logger.error('Failed to get subjects: $e');
      return [];
    }
  }

  Future<List<SchoolClass>> getTeacherClasses() async {
    try {
      final resp = await _api.get('/api/v1/school/my-classes');
      return (resp['data'] as List).map((c) => SchoolClass.fromJson(c)).toList();
    } catch (e) {
      Logger.error('Failed to get teacher classes: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getClassStudents(String classId) async {
    try {
      final resp = await _api.get('/api/v1/school/classes/$classId/students');
      return List<Map<String, dynamic>>.from(resp['data']);
    } catch (e) {
      Logger.error('Failed to get class students: $e');
      return [];
    }
  }
}

class SchoolClass {
  final String id;
  final String name;
  final String classCode;
  final String gradeName;
  final int gradeLevel;
  final String sectionName;
  final String? subjectName;
  final String? subjectColor;
  final int studentCount;

  SchoolClass({
    required this.id,
    required this.name,
    required this.classCode,
    this.gradeName = '',
    this.gradeLevel = 1,
    this.sectionName = '',
    this.subjectName,
    this.subjectColor,
    this.studentCount = 0,
  });

  factory SchoolClass.fromJson(Map<String, dynamic> json) => SchoolClass(
    id: json['_id'] ?? json['id'] ?? '',
    name: json['name'] ?? '',
    classCode: json['classCode'] ?? '',
    gradeName: json['gradeId'] is Map ? json['gradeId']['name'] ?? '' : '',
    gradeLevel: json['gradeId'] is Map ? json['gradeId']['level'] ?? 1 : 1,
    sectionName: json['sectionId'] is Map ? json['sectionId']['name'] ?? '' : '',
    subjectName: json['subjectId'] is Map ? json['subjectId']['name'] : null,
    subjectColor: json['subjectId'] is Map ? json['subjectId']['color'] : null,
    studentCount: (json['studentIds'] as List?)?.length ?? 0,
  );
}

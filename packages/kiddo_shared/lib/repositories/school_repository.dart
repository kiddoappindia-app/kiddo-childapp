import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/task_status.dart';

class SchoolRepository {
  SchoolRepository._();

  static String _query(Map<String, String> params) =>
      params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';

  /// Fetch tasks for one child/date. Without a date the backend returns all
  /// non-archived family tasks.
  static Future<dynamic> fetchTasks({
    String? childId,
    DateTime? date,
    String? statusGroup,
    bool includeArchived = false,
  }) {
    final params = <String, String>{};
    if (childId != null && childId.isNotEmpty) params['childId'] = childId;
    if (date != null) params['date'] = TaskDateKey.of(date);
    if (statusGroup != null && statusGroup != TaskStatusGroups.all) {
      params['statusGroup'] = statusGroup;
    }
    if (includeArchived) params['includeArchived'] = 'true';
    return ApiService.get('${Endpoints.tasks}${_query(params)}');
  }

  static Future<dynamic> fetchTaskStats({
    String? childId,
    DateTime? date,
  }) {
    final params = <String, String>{};
    if (childId != null && childId.isNotEmpty) params['childId'] = childId;
    if (date != null) params['date'] = TaskDateKey.of(date);
    return ApiService.get('${Endpoints.tasksStats}${_query(params)}');
  }

  static Future<void> completeTask(String taskId, {String? proofUrl}) =>
      ApiService.patch(
        Endpoints.taskById(taskId),
        body: {
          'status': 'completed',
          if (proofUrl != null && proofUrl.isNotEmpty) 'proofUrl': proofUrl,
        },
      );

  static Future<void> createTask(Map<String, dynamic> body) =>
      ApiService.post(Endpoints.tasks, body: body);

  static Future<void> updateTask(String taskId, Map<String, dynamic> body) =>
      ApiService.patch(Endpoints.taskById(taskId), body: body);

  static Future<void> deleteTask(String taskId) =>
      ApiService.delete(Endpoints.taskById(taskId));

  static Future<void> approveTask(String taskId) =>
      ApiService.patch(Endpoints.taskById(taskId), body: {'status': 'approved'});

  static Future<void> seedStockTasks() =>
      ApiService.post(Endpoints.tasksSeedStock);

  static Future<dynamic> fetchRewards() =>
      ApiService.get(Endpoints.rewards);

  static Future<void> createReward(Map<String, dynamic> body) =>
      ApiService.post(Endpoints.rewards, body: body);

  static Future<void> updateReward(String rewardId, Map<String, dynamic> body) =>
      ApiService.patch(Endpoints.rewardById(rewardId), body: body);

  static Future<void> deleteReward(String rewardId) =>
      ApiService.delete(Endpoints.rewardById(rewardId));

  static Future<void> redeemReward(String rewardId) =>
      ApiService.post(Endpoints.rewardRedeem(rewardId));

  static Future<dynamic> fetchTeacherInfo() =>
      ApiService.get(Endpoints.teacherMyTeacher);

  static Future<dynamic> fetchLeaderboard() =>
      ApiService.get(Endpoints.leaderboard);

  static Future<dynamic> fetchLeaderboardByType(String type, {String? school}) =>
      ApiService.get(Endpoints.leaderboardByType(type, school: school));

  static Future<dynamic> fetchFamilyMembers() =>
      ApiService.get(Endpoints.usersFamily);

  static Future<dynamic> fetchClassLeaderboard(String classId) =>
      ApiService.get(Endpoints.teacherLeaderboard(classId));
}

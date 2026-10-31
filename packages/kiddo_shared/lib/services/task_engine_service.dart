import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/task_status.dart';
import 'package:kiddo_shared/models/task_v2.dart';

class TaskEngineService {
  static String _query(Map<String, String> params) =>
      params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';

  /// Backend pages are capped at 50 rows. Child screens need the complete set
  /// for progress/points, so walk every page instead of silently truncating.
  static const int _pageSize = 50;
  static const int _maxPages = 40;

  Future<List<TaskV2>> getTasks({
    String? childId,
    String? status,
    String? statusGroup,
    DateTime? date,
    bool includeArchived = false,
  }) async {
    final params = <String, String>{};
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (statusGroup != null && statusGroup != TaskStatusGroups.all) {
      params['statusGroup'] = statusGroup;
    }
    if (date != null) params['date'] = TaskDateKey.of(date);
    if (includeArchived) params['includeArchived'] = 'true';

    if (childId == null) {
      final endpoint = '${Endpoints.tasksV2}${_query(params)}';
      final data = ApiService.unwrap(await ApiService.get(endpoint));
      return (data as List).map((t) => TaskV2.fromJson(t)).toList();
    }

    final tasks = <TaskV2>[];
    for (var page = 0; page < _maxPages; page++) {
      final pageParams = {
        ...params,
        'limit': '$_pageSize',
        'offset': '${page * _pageSize}',
      };
      final endpoint =
          '${Endpoints.taskV2Child(childId)}${_query(pageParams)}';
      final data = ApiService.unwrap(await ApiService.get(endpoint));
      final pageTasks = (data as List).map((t) => TaskV2.fromJson(t)).toList();
      tasks.addAll(pageTasks);
      if (pageTasks.length < _pageSize) break;
    }
    return tasks;
  }

  /// Canonical counters for one child/date. The backend deliberately ignores
  /// a status filter here so Total is always the full scope.
  Future<Map<String, dynamic>> getTaskStats({String? childId, DateTime? date}) async {
    final params = <String, String>{};
    if (childId != null && childId.isNotEmpty) params['childId'] = childId;
    if (date != null) params['date'] = TaskDateKey.of(date);
    final data = ApiService.unwrap(
      await ApiService.get('${Endpoints.tasksV2Stats}${_query(params)}'),
    );
    return data as Map<String, dynamic>;
  }

  Future<TaskV2> getTask(String taskId) async {
    final data = ApiService.unwrap(await ApiService.get(Endpoints.taskV2ById(taskId)));
    return TaskV2.fromJson(data);
  }

  Future<TaskV2> createTask(Map<String, dynamic> body) async {
    final data = ApiService.unwrap(await ApiService.post(Endpoints.tasksV2, body: body));
    return TaskV2.fromJson(data);
  }

  Future<TaskV2> updateTask(String taskId, Map<String, dynamic> body) async {
    final data = ApiService.unwrap(await ApiService.put(Endpoints.taskV2ById(taskId), body: body));
    return TaskV2.fromJson(data);
  }

  Future<void> deleteTask(String taskId) async {
    await ApiService.delete(Endpoints.taskV2ById(taskId));
  }

  /// Completes a task and returns the created completion. Approval is a
  /// separate step that requires the returned completion id.
  Future<Map<String, dynamic>> completeTask(String taskId, {String? proofUrl}) async {
    final body = <String, dynamic>{};
    if (proofUrl != null) body['proofUrl'] = proofUrl;
    final data = ApiService.unwrap(await ApiService.post(Endpoints.taskV2Complete(taskId), body: body));
    return data as Map<String, dynamic>;
  }

  Future<TaskV2> approveCompletion(String completionId, {bool approved = true, String? reason}) async {
    final body = <String, dynamic>{'approved': approved};
    if (reason != null) body['reason'] = reason;
    final data = ApiService.unwrap(
      await ApiService.post(Endpoints.taskV2ApproveCompletion(completionId), body: body),
    );
    return TaskV2.fromJson(data);
  }

  /// Approves/rejects the latest submission of a task (parent/teacher flow).
  Future<TaskV2> approveTask(String taskId, {String? comment, bool approved = true}) async {
    final completions = await getCompletions(taskId);
    final pending = completions.firstWhere(
      (completion) =>
          completion is Map &&
          completion['status'] != 'approved' &&
          completion['status'] != 'rejected',
      orElse: () => null,
    );
    final completionId =
        pending is Map ? (pending['_id'] ?? pending['id'])?.toString() : null;
    if (completionId == null) {
      throw StateError('No pending completion found for this task');
    }
    return approveCompletion(completionId, approved: approved, reason: comment);
  }

  Future<Map<String, dynamic>> previewReward() async {
    final data = ApiService.unwrap(await ApiService.get(Endpoints.tasksV2Preview));
    return data as Map<String, dynamic>;
  }

  Future<List<TaskV2>> bulkAssign(List<String> taskIds, List<String> childIds) async {
    final data = ApiService.unwrap(
      await ApiService.post(Endpoints.tasksV2BulkAssign, body: {
        'taskIds': taskIds,
        'childIds': childIds,
      }),
    );
    return (data as List).map((t) => TaskV2.fromJson(t)).toList();
  }

  Future<void> archiveTasks({String? childId, int olderThanDays = 30}) async {
    await ApiService.post(
      '${Endpoints.tasksV2Archive}?olderThanDays=$olderThanDays',
    );
  }

  Future<List<dynamic>> getCompletions(String taskId) async {
    final data = ApiService.unwrap(await ApiService.get(Endpoints.taskV2Completions(taskId)));
    return data as List;
  }

  // Templates
  Future<List<TaskTemplateV2>> getTemplates() async {
    final data = ApiService.unwrap(await ApiService.get(Endpoints.taskTemplates));
    return (data as List).map((t) => TaskTemplateV2.fromJson(t)).toList();
  }

  Future<TaskTemplateV2> createTemplate(Map<String, dynamic> body) async {
    final data = ApiService.unwrap(await ApiService.post(Endpoints.taskTemplates, body: body));
    return TaskTemplateV2.fromJson(data);
  }

  Future<TaskTemplateV2> updateTemplate(String templateId, Map<String, dynamic> body) async {
    final data = ApiService.unwrap(
      await ApiService.put(Endpoints.taskTemplateById(templateId), body: body),
    );
    return TaskTemplateV2.fromJson(data);
  }

  Future<void> deleteTemplate(String templateId) async {
    await ApiService.delete(Endpoints.taskTemplateById(templateId));
  }

  Future<TaskV2> createFromTemplate(String templateId, String childId) async {
    final data = ApiService.unwrap(
      await ApiService.post(Endpoints.taskTemplateCreate(templateId), body: {'childId': childId}),
    );
    return TaskV2.fromJson(data);
  }
}

import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';

/// Task data source (child side).
class TaskService {
  TaskService._();

  /// Fetch all tasks assigned to the current child
  static Future<List<Task>> fetchTasks() async {
    final data = await ApiService.get(Endpoints.tasks);
    return (data as List).map((j) => Task.fromJson(j)).toList();
  }

  /// Mark a task completed, optionally attaching a photo proof as a data URL.
  ///
  /// The backend enforces `proofRequired` (including `photo`), so callers that
  /// know a proof is required must pass [proofUrl] or the request is rejected.
  static Future<dynamic> completeTask(String taskId, {String? proofUrl}) async {
    return ApiService.patch(
      Endpoints.taskById(taskId),
      body: {
        'status': 'completed',
        if (proofUrl != null && proofUrl.isNotEmpty) 'proofUrl': proofUrl,
      },
    );
  }
}

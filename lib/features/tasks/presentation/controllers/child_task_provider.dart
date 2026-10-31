import 'package:flutter/material.dart';
import 'package:kiddo_shared/models/task_status.dart';
import 'package:kiddo_shared/models/task_v2.dart';
import 'package:kiddo_shared/services/task_engine_service.dart';
import 'package:kiddo_shared/services/logger.dart';

class ChildTaskProvider extends ChangeNotifier {
  final TaskEngineService _service = TaskEngineService();

  List<TaskV2> _tasks = [];
  TaskCounts _counts = TaskCounts.empty;
  bool _loading = false;
  String? _error;
  String? _childId;
  final Set<String> _completing = <String>{};

  List<TaskV2> get tasks => _tasks;

  /// Canonical server counters (not derived from a capped page of tasks).
  TaskCounts get counts => _counts;

  /// Active quests (draft/scheduled/todo/in_progress/rejected).
  List<TaskV2> get pendingTasks => _tasks.where((t) => t.isActive).toList();

  /// Everything the child has submitted or finished.
  List<TaskV2> get completedTasks =>
      _tasks.where((t) => t.isCompleted).toList();

  List<TaskV2> get reviewTasks => _tasks.where((t) => t.isReview).toList();
  List<TaskV2> get doneTasks => _tasks.where((t) => t.isDone).toList();

  bool get loading => _loading;
  String? get error => _error;

  bool isCompleting(String taskId) => _completing.contains(taskId);

  int get totalPointsToday => doneTasks
      .where((t) {
        final date = t.approvedAt ?? t.completedAt;
        return date != null && _isToday(date);
      })
      .fold(0, (sum, t) => sum + t.points);

  bool _isToday(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  Future<void> loadTasks(String childId) async {
    _childId = childId;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      // TaskEngineService walks every backend page (50 rows each), so this is
      // the complete child task set, not a single capped page.
      _tasks = await _service.getTasks(childId: childId);
      _counts = TaskCounts.fromStatuses(_tasks.map((t) => t.status));

      // Stats remain the fallback if pagination returns nothing while the
      // server still reports counts (e.g. a transient list/query mismatch).
      try {
        final stats = TaskCounts.fromJson(
          await _service.getTaskStats(childId: childId),
        );
        if (_tasks.isEmpty && stats.total > 0) _counts = stats;
      } catch (statsError) {
        Logger.warning('Failed to load task counts: $statsError');
      }
    } catch (e) {
      Logger.error('Failed to load child tasks: $e');
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> completeTask(String taskId, {String? proofUrl}) async {
    if (!_completing.add(taskId)) return;
    notifyListeners();
    try {
      // The backend returns a completion record; reload the task list so the
      // child sees the authoritative state.
      await _service.completeTask(taskId, proofUrl: proofUrl);
      if (_childId != null) {
        await loadTasks(_childId!);
      }
    } catch (e) {
      Logger.error('Failed to complete task: $e');
      rethrow;
    } finally {
      _completing.remove(taskId);
      notifyListeners();
    }
  }

  /// Clears all child-scoped state when the logged-in child changes.
  void reset() {
    _tasks = [];
    _counts = TaskCounts.empty;
    _loading = false;
    _error = null;
    _childId = null;
    _completing.clear();
    notifyListeners();
  }
}

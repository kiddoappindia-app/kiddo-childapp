import 'package:flutter/foundation.dart';
import 'package:kiddo_child/features/school/data/repositories/school_repository.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/models/teacher.dart';
import 'package:kiddo_shared/models/reward.dart';

class SchoolProvider extends ChangeNotifier {
  List<Task> _schoolTasks = [];
  List<Task> _allTasks = [];
  List<Reward> _rewards = [];
  List<LeaderboardEntry> _leaderboard = [];
  Map<String, dynamic>? _teacherInfo;
  bool _loading = false;
  String? _error;

  List<Task> get schoolTasks => _schoolTasks;
  List<Task> get allTasks => _allTasks;
  List<Reward> get rewards => _rewards;
  List<LeaderboardEntry> get leaderboard => _leaderboard;
  Map<String, dynamic>? get teacherInfo => _teacherInfo;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadSchoolData({String? classId}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final tasksRes = await SchoolRepository.fetchTasks();
      _schoolTasks = (tasksRes as List)
          .map((e) => Task.fromJson(e))
          .where(
            (t) =>
                t.category == 'School' ||
                t.category == 'Homework' ||
                t.category == 'Reading' ||
                t.category == 'Learning Activity' ||
                t.category == 'Daily Challenge' ||
                t.category == 'Weekly Challenge',
          )
          .toList();

      // The class leaderboard endpoint is teacher-only. A child account must
      // never call it (the 403 is not a session failure, but it is still noise).
      _leaderboard = const [];

      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> completeTask(String taskId, {String? proofUrl}) async {
    try {
      await SchoolRepository.completeTask(taskId, proofUrl: proofUrl);
      final idx = _schoolTasks.indexWhere((t) => t.id == taskId);
      if (idx != -1) {
        _schoolTasks[idx].status = 'completed';
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchAllTasks() async {
    try {
      final res = await SchoolRepository.fetchTasks();
      _allTasks = (res as List).map((e) => Task.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> createTask(Map<String, dynamic> body) async {
    try {
      await SchoolRepository.createTask(body);
      await fetchAllTasks();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTask(String taskId, Map<String, dynamic> body) async {
    try {
      await SchoolRepository.updateTask(taskId, body);
      await fetchAllTasks();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await SchoolRepository.deleteTask(taskId);
      await fetchAllTasks();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> approveTask(String taskId) async {
    try {
      await SchoolRepository.approveTask(taskId);
      await fetchAllTasks();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> seedStockTasks() async {
    try {
      await SchoolRepository.seedStockTasks();
      await fetchAllTasks();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> fetchRewardsList() async {
    try {
      final res = await SchoolRepository.fetchRewards();
      _rewards = (res as List).map((e) => Reward.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> createReward(Map<String, dynamic> body) async {
    try {
      await SchoolRepository.createReward(body);
      await fetchRewardsList();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateReward(String rewardId, Map<String, dynamic> body) async {
    try {
      await SchoolRepository.updateReward(rewardId, body);
      await fetchRewardsList();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteReward(String rewardId) async {
    try {
      await SchoolRepository.deleteReward(rewardId);
      await fetchRewardsList();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> redeemReward(String rewardId) async {
    try {
      await SchoolRepository.redeemReward(rewardId);
      await fetchRewardsList();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  void clearTeacherInfo() {
    if (_teacherInfo == null) return;
    _teacherInfo = null;
    notifyListeners();
  }

  Future<void> fetchTeacherInfo() async {
    try {
      _teacherInfo = await SchoolRepository.fetchTeacherInfo();
      notifyListeners();
    } catch (_) {
      // Teacher info is optional (many children have no class teacher yet).
      // A failure here must not hide successfully loaded school tasks.
      _teacherInfo = null;
      notifyListeners();
    }
  }

  Future<dynamic> fetchFamilyLeaderboard() async {
    try {
      return await SchoolRepository.fetchLeaderboard();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<dynamic> fetchFamilyMembers() async {
    try {
      return await SchoolRepository.fetchFamilyMembers();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  Future<dynamic> fetchLeaderboardByType(String type, {String? school}) async {
    try {
      return await SchoolRepository.fetchLeaderboardByType(
        type,
        school: school,
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  /// Clears all child-scoped state when the logged-in child changes.
  void reset() {
    _schoolTasks = [];
    _allTasks = [];
    _rewards = [];
    _leaderboard = [];
    _teacherInfo = null;
    _loading = false;
    _error = null;
    notifyListeners();
  }
}

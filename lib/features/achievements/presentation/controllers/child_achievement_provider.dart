import 'package:flutter/material.dart';
import 'package:kiddo_shared/models/achievement_v2.dart';
import 'package:kiddo_shared/services/achievement_engine_service.dart';
import 'package:kiddo_shared/services/logger.dart';

class ChildAchievementProvider extends ChangeNotifier {
  final AchievementEngineService _service = AchievementEngineService();

  List<ChildAchievement> _achievements = [];
  List<ChildAchievement> _unclaimed = [];
  bool _loading = false;
  String? _error;

  List<ChildAchievement> get achievements => _achievements;
  List<ChildAchievement> get unclaimed => _unclaimed;
  bool get loading => _loading;
  String? get error => _error;

  int get unclaimedCount => _unclaimed.length;

  Future<void> loadAchievements(String childId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _achievements = await _service.getAchievements(childId: childId);
      _unclaimed = await _service.getUnclaimed(childId: childId);
    } catch (e) {
      Logger.error('Failed to load achievements: $e');
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> claimAchievement(String achievementId) async {
    try {
      await _service.claimAchievement(achievementId);
      final index = _unclaimed.indexWhere((a) => a.id == achievementId);
      if (index != -1) {
        _unclaimed.removeAt(index);
        notifyListeners();
      }
    } catch (e) {
      Logger.error('Failed to claim achievement: $e');
      rethrow;
    }
  }

  Future<void> checkNewAchievements(String childId) async {
    try {
      await _service.checkAchievements(childId: childId);
      await loadAchievements(childId);
    } catch (e) {
      Logger.error('Failed to check achievements: $e');
    }
  }

  void reset() {
    _achievements = [];
    _unclaimed = [];
    _loading = false;
    _error = null;
    notifyListeners();
  }
}

import 'package:flutter/material.dart';
import 'package:kiddo_shared/models/streak_v2.dart';
import 'package:kiddo_shared/services/streak_engine_service.dart';
import 'package:kiddo_shared/services/logger.dart';

class ChildStreakProvider extends ChangeNotifier {
  final StreakEngineService _service = StreakEngineService();

  List<StreakV2> _streaks = [];
  Map<String, dynamic>? _stats;
  bool _loading = false;
  String? _error;

  List<StreakV2> get streaks => _streaks;
  Map<String, dynamic>? get stats => _stats;
  bool get loading => _loading;
  String? get error => _error;

  int get longestStreak =>
      _streaks.fold(0, (max, s) => s.currentCount > max ? s.currentCount : max);

  Future<void> loadStreaks(String childId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _streaks = await _service.getStreaks(childId: childId);
      _stats = await _service.getStats(childId: childId);
    } catch (e) {
      Logger.error('Failed to load streaks: $e');
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void reset() {
    _streaks = [];
    _stats = null;
    _loading = false;
    _error = null;
    notifyListeners();
  }
}

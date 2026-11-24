import 'package:flutter/material.dart' hide Badge;
import 'package:kiddo_child/features/gamification/data/datasources/gamification_service.dart';
import 'package:kiddo_child/features/gamification/domain/entities/player_progress.dart';
import 'package:kiddo_child/features/gamification/domain/entities/achievement.dart';
import 'package:kiddo_child/features/gamification/domain/entities/badge.dart';
import 'package:kiddo_child/features/gamification/domain/entities/challenge_progress.dart';
import 'package:kiddo_child/features/gamification/domain/entities/streak_info.dart';
import 'package:kiddo_child/features/gamification/domain/entities/mission.dart';
import 'package:kiddo_child/features/gamification/domain/entities/gamification_event.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/wallet_provider.dart';

class GamificationProvider extends ChangeNotifier {
  final AuthProvider _auth;
  // ignore: unused_field
  final WalletProvider _wallet;

  PlayerProgress? _progress;
  String? _sessionKey;

  GamificationProvider(this._auth, this._wallet) {
    _sessionKey = _auth.sessionKey;
    _auth.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    final next = _auth.sessionKey;
    if (next == _sessionKey) return;
    _sessionKey = next;
    reset();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  List<Achievement> _achievements = [];
  List<Badge> _badges = [];
  List<ChallengeProgress> _challenges = [];
  List<Mission> _missions = [];
  List<GamificationEventData> _events = [];
  List<Map<String, dynamic>> _leaderboard = [];
  StreakInfo? _streakInfo;

  bool _initialized = false;
  bool _loading = false;
  String? _error;

  // Getters
  PlayerProgress? get progress => _progress;
  List<Achievement> get achievements => _achievements;
  List<Badge> get badges => _badges;
  List<ChallengeProgress> get challenges => _challenges;
  List<Mission> get missions => _missions;
  List<GamificationEventData> get events => _events;
  List<Map<String, dynamic>> get leaderboard => _leaderboard;
  StreakInfo? get streakInfo => _streakInfo;
  bool get initialized => _initialized;
  bool get loading => _loading;
  String? get error => _error;

  int get unlockedAchievementCount =>
      _achievements.where((a) => a.isUnlocked).length;
  int get unlockedBadgeCount => _badges.where((b) => b.isUnlocked).length;
  int get activeChallengeCount =>
      _challenges.where((c) => c.status == 'active' && !c.isCompleted).length;
  int get claimableChallengeCount =>
      _challenges.where((c) => c.canClaim).length;

  // ── Progress ──────────────────────────────────────────────────────────────

  Future<void> fetchProgress() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await GamificationService.fetchProgress();
      _progress = PlayerProgress.fromJson(data);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Achievements ──────────────────────────────────────────────────────────

  Future<void> fetchAchievements() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await GamificationService.fetchAchievements();
      _achievements = data
          .map((j) => Achievement.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<List<Achievement>> evaluateAchievement(
    String criteriaType,
    int currentValue,
  ) async {
    try {
      final data = await GamificationService.evaluateAchievement(
        criteriaType,
        currentValue,
      );
      final unlocked = data
          .map((j) => Achievement.fromJson(j as Map<String, dynamic>))
          .toList();
      await fetchAchievements();
      return unlocked;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  // ── Badges ────────────────────────────────────────────────────────────────

  Future<void> fetchBadges() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await GamificationService.fetchBadges();
      _badges = data
          .map((j) => Badge.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Challenges ────────────────────────────────────────────────────────────

  Future<void> fetchChallenges({String? type}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await GamificationService.fetchUserChallenges(type: type);
      _challenges = data
          .map((j) => ChallengeProgress.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> claimChallenge(String challengeId) async {
    try {
      final result = await GamificationService.claimChallenge(challengeId);
      await fetchChallenges();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ── Streaks ───────────────────────────────────────────────────────────────

  Future<void> fetchStreakInfo() async {
    try {
      final data = await GamificationService.fetchStreakInfo();
      _streakInfo = StreakInfo.fromJson(data);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> updateStreak() async {
    try {
      final result = await GamificationService.updateStreak();
      await fetchStreakInfo();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ── Login Rewards ─────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> claimLoginReward() async {
    try {
      final result = await GamificationService.claimLoginReward();
      await fetchProgress();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ── Missions ──────────────────────────────────────────────────────────────

  Future<void> fetchMissions() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await GamificationService.fetchMissions();
      _missions = data
          .map((j) => Mission.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> completeMission(String missionId) async {
    try {
      final result = await GamificationService.completeMission(missionId);
      await fetchMissions();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ── Events ────────────────────────────────────────────────────────────────

  Future<void> fetchEvents() async {
    try {
      final data = await GamificationService.fetchActiveEvents();
      _events = data
          .map((j) => GamificationEventData.fromJson(j as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // ── Leaderboard ───────────────────────────────────────────────────────────

  Future<void> fetchLeaderboard({String type = 'xp', int limit = 50}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await GamificationService.fetchLeaderboard(
        type: type,
        limit: limit,
      );
      _leaderboard = data.cast<Map<String, dynamic>>();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ── Initialize ────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    _loading = true;
    notifyListeners();
    try {
      await Future.wait([
        fetchProgress(),
        fetchAchievements(),
        fetchBadges(),
        fetchChallenges(),
        fetchStreakInfo(),
        fetchMissions(),
        fetchEvents(),
      ]);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      _initialized = true;
      notifyListeners();
    }
  }

  // ── Refresh ───────────────────────────────────────────────────────────────

  Future<void> refresh() async {
    await initialize();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _progress = null;
    _achievements = [];
    _badges = [];
    _challenges = [];
    _missions = [];
    _events = [];
    _leaderboard = [];
    _streakInfo = null;
    _initialized = false;
    _loading = false;
    _error = null;
    notifyListeners();
  }
}

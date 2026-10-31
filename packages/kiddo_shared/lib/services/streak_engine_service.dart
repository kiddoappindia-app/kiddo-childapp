import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/streak_v2.dart';

class StreakEngineService {
  Future<List<StreakV2>> getStreaks({String? childId}) async {
    if (childId == null) return [];
    final data = ApiService.unwrap(
      await ApiService.get(Endpoints.gamificationV2StreaksChild(childId)),
    );
    return (data as List).map((s) => StreakV2.fromJson(s)).toList();
  }

  Future<Map<String, dynamic>> getStats({String? childId}) async {
    if (childId == null) return {};
    final data = ApiService.unwrap(
      await ApiService.get(Endpoints.gamificationV2StreakStats(childId)),
    );
    return data as Map<String, dynamic>;
  }

  Future<List<StreakHistoryEntry>> getHistory(String childId, {String? streakType}) async {
    final params = streakType != null ? '?streakType=$streakType' : '';
    final data = ApiService.unwrap(
      await ApiService.get('${Endpoints.gamificationV2StreakHistory(childId)}$params'),
    );
    return (data as List).map((h) => StreakHistoryEntry.fromJson(h)).toList();
  }

  /// Admin-only: streak increments are server-driven.
  Future<void> incrementStreak(String childId, {String? streakType}) async {
    await ApiService.post(
      Endpoints.gamificationV2StreakIncrement(childId),
      body: {'streakType': ?streakType},
    );
  }
}

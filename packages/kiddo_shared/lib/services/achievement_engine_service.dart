import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/achievement_v2.dart';

class AchievementEngineService {
  Future<List<ChildAchievement>> getAchievements({String? childId}) async {
    final endpoint = childId != null
        ? Endpoints.gamificationV2AchievementsChild(childId)
        : Endpoints.gamificationV2Achievements;
    final data = ApiService.unwrap(await ApiService.get(endpoint));
    return (data as List).map((a) => ChildAchievement.fromJson(a)).toList();
  }

  Future<List<ChildAchievement>> getUnclaimed({String? childId}) async {
    if (childId == null) return [];
    final data = ApiService.unwrap(
      await ApiService.get(Endpoints.gamificationV2AchievementUnclaimed(childId)),
    );
    return (data as List).map((a) => ChildAchievement.fromJson(a)).toList();
  }

  /// Admin-only: metrics are computed server-side.
  Future<void> checkAchievements({String? childId}) async {
    if (childId == null) return;
    await ApiService.post(Endpoints.gamificationV2AchievementCheck(childId));
  }

  Future<void> claimAchievement(String achievementId, {String? childId}) async {
    if (childId == null) {
      throw StateError('childId is required to claim an achievement');
    }
    await ApiService.post(Endpoints.gamificationV2AchievementClaim(childId, achievementId));
  }

  Future<Map<String, dynamic>> getProgress({String? childId}) async {
    if (childId == null) return {};
    final data = ApiService.unwrap(
      await ApiService.get(Endpoints.gamificationV2AchievementProgress(childId)),
    );
    return data as Map<String, dynamic>;
  }
}

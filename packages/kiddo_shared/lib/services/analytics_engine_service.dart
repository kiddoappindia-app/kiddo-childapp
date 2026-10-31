import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/analytics_v2.dart';

class AnalyticsEngineService {
  /// Admin-only: snapshots are generated server-side.
  Future<void> generateSnapshot(String childId) async {
    await ApiService.post(Endpoints.gamificationV2AnalyticsSnapshot(childId));
  }

  Future<ChildAnalytics> getChildAnalytics(String childId, {String? period}) async {
    final params = period != null ? '?period=$period' : '';
    final data = ApiService.unwrap(
      await ApiService.get('${Endpoints.gamificationV2AnalyticsChild(childId)}$params'),
    );
    return ChildAnalytics.fromJson(data);
  }

  Future<Map<String, dynamic>> getFamilyAnalytics({String? period}) async {
    final params = period != null ? '?period=$period' : '';
    final data = ApiService.unwrap(
      await ApiService.get('${Endpoints.gamificationV2AnalyticsFamily}$params'),
    );
    return data as Map<String, dynamic>;
  }

  Future<HabitIntelligence> getHabits(String childId, {int days = 30}) async {
    final data = ApiService.unwrap(
      await ApiService.get('${Endpoints.gamificationV2AnalyticsHabits(childId)}?days=$days'),
    );
    return HabitIntelligence.fromJson(data);
  }
}

import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/parent_controls.dart';

class ParentControlsService {
  Future<ParentControlsV2> getControls(String childId) async {
    final data = await ApiService.get('${Endpoints.parentControlsBase}/$childId');
    return ParentControlsV2.fromJson(data);
  }

  Future<ParentControlsV2> updateControls(String childId, Map<String, dynamic> updates) async {
    final data = await ApiService.patch('${Endpoints.parentControlsBase}/$childId', body: updates);
    return ParentControlsV2.fromJson(data);
  }

  Future<ParentControlsV2> updateAccessibility(String childId, Map<String, dynamic> accessibility) async {
    final data = await ApiService.patch('${Endpoints.parentControlsBase}/$childId/accessibility', body: accessibility);
    return ParentControlsV2.fromJson(data);
  }

  Future<ParentControlsV2> updateFeatureToggles(String childId, Map<String, dynamic> toggles) async {
    final data = await ApiService.patch('${Endpoints.parentControlsBase}/$childId/feature-toggles', body: toggles);
    return ParentControlsV2.fromJson(data);
  }

  Future<ParentControlsV2> updateStoreVisibility(String childId, Map<String, dynamic> visibility) async {
    final data = await ApiService.patch('${Endpoints.parentControlsBase}/$childId/store-visibility', body: visibility);
    return ParentControlsV2.fromJson(data);
  }

  Future<ParentControlsV2> updateSchedule(String childId, Map<String, dynamic> schedule) async {
    final data = await ApiService.patch('${Endpoints.parentControlsBase}/$childId/schedule', body: schedule);
    return ParentControlsV2.fromJson(data);
  }

  Future<Map<String, dynamic>> checkPlayTime() async {
    final data = await ApiService.get(Endpoints.parentControlsPlayTime);
    return data;
  }
}

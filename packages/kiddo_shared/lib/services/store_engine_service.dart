import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/store_v2.dart';

class StoreEngineService {
  Future<List<StoreItem>> getItems({String? type, String? status}) async {
    final params = <String, String>{};
    if (type != null) params['type'] = type;
    if (status != null) params['status'] = status;
    final query = params.isNotEmpty ? '?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}' : '';
    final data = ApiService.unwrap(await ApiService.get('${Endpoints.storeV2Items}$query'));
    return (data as List).map((i) => StoreItem.fromJson(i)).toList();
  }

  Future<StoreItem> createItem(Map<String, dynamic> body) async {
    final data = ApiService.unwrap(await ApiService.post(Endpoints.storeV2Items, body: body));
    return StoreItem.fromJson(data);
  }

  Future<StoreItem> updateItem(String itemId, Map<String, dynamic> body) async {
    final data = ApiService.unwrap(
      await ApiService.put(Endpoints.storeV2ById(itemId), body: body),
    );
    return StoreItem.fromJson(data);
  }

  /// Requests a redemption for the signed-in child.
  Future<StoreRedemption> redeem(String itemId, {String? childId}) async {
    final data = ApiService.unwrap(await ApiService.post(Endpoints.storeV2Redeem(itemId)));
    return StoreRedemption.fromJson(data);
  }

  /// Removes an item from the active catalog (backend has no hard delete).
  Future<void> deleteItem(String itemId) async {
    await ApiService.put(Endpoints.storeV2ById(itemId), body: {'status': 'archived'});
  }

  /// Family/child redemptions — childId narrows to a single child.
  Future<List<StoreRedemption>> getRedemptions({String? childId, String? status}) async {
    if (childId != null) return getChildRedemptions(childId, status: status);
    return getFamilyRedemptions(status: status);
  }

  Future<void> approveRedemption(String redemptionId) async {
    await ApiService.post(Endpoints.storeV2Approve(redemptionId), body: {'approved': true});
  }

  Future<void> rejectRedemption(String redemptionId, {String? reason}) async {
    final body = <String, dynamic>{'approved': false};
    if (reason != null) body['reason'] = reason;
    await ApiService.post(Endpoints.storeV2Approve(redemptionId), body: body);
  }

  Future<void> fulfillRedemption(String redemptionId) async {
    await ApiService.post(Endpoints.storeV2Fulfill(redemptionId));
  }

  Future<void> cancelRedemption(String redemptionId, {String? reason}) async {
    await ApiService.post(Endpoints.storeV2Cancel(redemptionId));
  }

  Future<List<StoreRedemption>> getChildRedemptions(String childId, {String? status}) async {
    final query = status != null ? '?status=$status' : '';
    final data = ApiService.unwrap(
      await ApiService.get('${Endpoints.storeV2ChildRedemptions(childId)}$query'),
    );
    return (data as List).map((r) => StoreRedemption.fromJson(r)).toList();
  }

  Future<List<StoreRedemption>> getFamilyRedemptions({String? status}) async {
    final query = status != null ? '?status=$status' : '';
    final data = ApiService.unwrap(
      await ApiService.get('${Endpoints.storeV2FamilyRedemptions}$query'),
    );
    return (data as List).map((r) => StoreRedemption.fromJson(r)).toList();
  }

  Future<Map<String, dynamic>> getStats() async {
    final data = ApiService.unwrap(await ApiService.get(Endpoints.storeV2Stats));
    return data as Map<String, dynamic>;
  }
}

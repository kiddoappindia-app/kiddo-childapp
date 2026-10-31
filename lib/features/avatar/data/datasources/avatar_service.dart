import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_category.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_inventory.dart';
import 'package:kiddo_shared/api/endpoints.dart';

class AvatarService {
  AvatarService._();

  static final AvatarService instance = AvatarService._();

  Future<AvatarState> fetchAvatar() async {
    final data = await ApiService.get(Endpoints.avatar);
    return AvatarState.fromJson(data);
  }

  Future<AvatarState> saveAvatar({
    required String baseAvatar,
    required EquippedItems equippedItems,
  }) async {
    final data = await ApiService.patch(
      Endpoints.avatar,
      body: {'baseAvatar': baseAvatar, 'equippedItems': equippedItems.toJson()},
    );
    return AvatarState.fromJson(data);
  }

  Future<AvatarState> saveAvatarLegacy({
    required String baseAvatar,
    required EquippedItems equippedItems,
  }) async {
    final data = await ApiService.patch(
      Endpoints.avatar,
      body: {
        'baseAvatar': baseAvatar,
        'equippedItems': equippedItems.toLegacyJson(),
      },
    );
    return AvatarState.fromJson(data);
  }

  Future<List<AvatarItem>> fetchStore() async {
    final data = await ApiService.get(Endpoints.avatarStore);
    return (data as List).map((j) => AvatarItem.fromJson(j)).toList();
  }

  Future<List<AvatarItem>> fetchInventory() async {
    final data = await ApiService.get(Endpoints.avatarInventory);
    return (data as List).map((j) => AvatarItem.fromJson(j)).toList();
  }

  Future<AvatarInventory> fetchFullInventory() async {
    final data = await ApiService.get(Endpoints.avatarInventoryFull);
    return AvatarInventory.fromJson(data);
  }

  Future<bool> buyItem(String assetId) async {
    await ApiService.post(Endpoints.avatarBuy, body: {'assetId': assetId});
    return true;
  }

  Future<bool> buyItemById(String itemId) async {
    await ApiService.post(Endpoints.avatarBuy, body: {'itemId': itemId});
    return true;
  }

  Future<AvatarState> equipItem(String assetId) async {
    final data = await ApiService.post(
      Endpoints.avatarEquip,
      body: {'assetId': assetId},
    );
    return AvatarState.fromJson(data);
  }

  Future<List<AvatarCategory>> fetchCategories() async {
    final data = await ApiService.get(Endpoints.avatarCategories);
    return (data as List).map((j) => AvatarCategory.fromJson(j)).toList();
  }

  Future<List<AvatarItem>> fetchItemsByCategory(String categoryId) async {
    final data = await ApiService.get(
      Endpoints.avatarItemsByCategory(categoryId),
    );
    return (data as List).map((j) => AvatarItem.fromJson(j)).toList();
  }

  Future<List<AvatarItem>> fetchAllItems() async {
    final data = await ApiService.get(Endpoints.avatarItems);
    return (data as List).map((j) => AvatarItem.fromJson(j)).toList();
  }

  Future<AvatarState> migrateAvatar(Map<String, dynamic> oldAvatarData) async {
    final data = await ApiService.post(
      Endpoints.avatarMigrate,
      body: oldAvatarData,
    );
    return AvatarState.fromJson(data);
  }
}

import 'package:kiddo_child/features/avatar/data/datasources/avatar_service.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_category.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_inventory.dart';

class AvatarRepository {
  AvatarRepository._();

  static AvatarState? _cachedAvatar;
  static List<AvatarItem>? _cachedStoreItems;
  static List<AvatarItem>? _cachedInventory;
  static AvatarInventory? _cachedFullInventory;
  static List<AvatarCategory>? _cachedCategories;

  static void clearCache() {
    _cachedAvatar = null;
    _cachedStoreItems = null;
    _cachedInventory = null;
    _cachedFullInventory = null;
    _cachedCategories = null;
  }

  static void clearAvatarCache() {
    _cachedAvatar = null;
  }

  // --- Avatar State ---

  static Future<AvatarState> fetchAvatar({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedAvatar != null) return _cachedAvatar!;
    _cachedAvatar = await AvatarService.instance.fetchAvatar();
    return _cachedAvatar!;
  }

  static Future<AvatarState> saveAvatar({
    required String baseAvatar,
    required EquippedItems equippedItems,
  }) async {
    _cachedAvatar = await AvatarService.instance.saveAvatar(
      baseAvatar: baseAvatar,
      equippedItems: equippedItems,
    );
    return _cachedAvatar!;
  }

  static Future<AvatarState> saveAvatarLegacy({
    required String baseAvatar,
    required EquippedItems equippedItems,
  }) async {
    _cachedAvatar = await AvatarService.instance.saveAvatarLegacy(
      baseAvatar: baseAvatar,
      equippedItems: equippedItems,
    );
    return _cachedAvatar!;
  }

  static AvatarState? get cachedAvatar => _cachedAvatar;

  // --- Store ---

  static Future<List<AvatarItem>> fetchStore({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedStoreItems != null) return _cachedStoreItems!;
    _cachedStoreItems = await AvatarService.instance.fetchStore();
    return _cachedStoreItems!;
  }

  // --- Inventory ---

  static Future<List<AvatarItem>> fetchInventory({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedInventory != null) return _cachedInventory!;
    _cachedInventory = await AvatarService.instance.fetchInventory();
    return _cachedInventory!;
  }

  static Future<AvatarInventory> fetchFullInventory({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedFullInventory != null) {
      return _cachedFullInventory!;
    }
    _cachedFullInventory = await AvatarService.instance.fetchFullInventory();
    return _cachedFullInventory!;
  }

  // --- Purchases ---

  static Future<bool> buyItem(String assetId) async {
    final result = await AvatarService.instance.buyItem(assetId);
    _cachedInventory = null;
    return result;
  }

  static Future<bool> buyItemById(String itemId) async {
    final result = await AvatarService.instance.buyItemById(itemId);
    _cachedInventory = null;
    return result;
  }

  // --- Equipment ---

  static Future<AvatarState> equipItem(String assetId) async {
    _cachedAvatar = await AvatarService.instance.equipItem(assetId);
    return _cachedAvatar!;
  }

  // --- Categories ---

  static Future<List<AvatarCategory>> fetchCategories({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedCategories != null) return _cachedCategories!;
    _cachedCategories = await AvatarService.instance.fetchCategories();
    return _cachedCategories!;
  }

  // --- Items ---

  static Future<List<AvatarItem>> fetchItemsByCategory(
    String categoryId,
  ) async {
    return AvatarService.instance.fetchItemsByCategory(categoryId);
  }

  static Future<List<AvatarItem>> fetchAllItems() async {
    return AvatarService.instance.fetchAllItems();
  }

  // --- Migration ---

  static Future<AvatarState> migrateAvatar(
    Map<String, dynamic> oldAvatarData,
  ) async {
    _cachedAvatar = await AvatarService.instance.migrateAvatar(oldAvatarData);
    return _cachedAvatar!;
  }
}

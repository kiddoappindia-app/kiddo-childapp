import 'package:flutter/foundation.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_category.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_inventory.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_studio_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_inventory_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_shop_provider.dart';

@Deprecated(
  'Use AvatarStudioProvider, AvatarInventoryProvider, or AvatarShopProvider',
)
class AvatarProvider extends ChangeNotifier {
  final AvatarStudioProvider _studio;
  final AvatarInventoryProvider _inventory;
  final AvatarShopProvider _shop;

  AvatarProvider(AuthProvider auth)
    : _studio = AvatarStudioProvider(auth),
      _inventory = AvatarInventoryProvider(),
      _shop = AvatarShopProvider(auth) {
    _studio.addListener(notifyListeners);
    _inventory.addListener(notifyListeners);
    _shop.addListener(notifyListeners);
  }

  @override
  void dispose() {
    _studio.removeListener(notifyListeners);
    _inventory.removeListener(notifyListeners);
    _shop.removeListener(notifyListeners);
    _studio.dispose();
    _inventory.dispose();
    _shop.dispose();
    super.dispose();
  }

  AvatarState? get avatar => _studio.avatar;
  List<AvatarItem> get storeItems => _shop.storeItems;
  List<AvatarItem> get inventoryItems => _studio.inventoryItems;
  List<AvatarCategory> get categories => _studio.categories;
  AvatarInventory? get fullInventory => _studio.fullInventory;
  bool get loading => _studio.loading;
  String? get error => _studio.error;
  AvatarItemCategory get selectedCategory => _studio.selectedCategory;
  AvatarAnimation get currentAnimation => _studio.currentAnimation;
  bool get animating => _studio.animating;
  bool get soundEnabled => _studio.soundEnabled;
  String get previewBaseAvatar => _studio.previewBaseAvatar;
  EquippedItems get previewEquipped => _studio.previewEquipped;
  AvatarGender get previewGender => _studio.previewGender;
  bool get migrated => _studio.migrated;
  String get searchQuery => _studio.searchQuery;
  AvatarSortMode get sortMode => _studio.sortMode;
  Set<AvatarFilterFlag> get activeFilters => _studio.activeFilters;
  bool get hasMoreItems => _studio.hasMoreItems;
  bool get loadingMore => _studio.loadingMore;
  bool get hasUnsavedChanges => _studio.hasUnsavedChanges;
  bool get initialLoadDone => _studio.initialLoadDone;
  BaseAvatarConfig get baseConfig => _studio.baseConfig;
  List<AvatarItem> get categoryItems => _studio.categoryItems;

  bool isEquipped(AvatarItem item) => _studio.isEquipped(item);
  bool isOwned(String assetId) => _studio.isOwned(assetId);
  bool isFree(String assetId) => _studio.isFree(assetId);
  bool isInFullInventory(String itemId) => _studio.isInFullInventory(itemId);

  void selectCategory(AvatarItemCategory category) =>
      _studio.selectCategory(category);
  void selectBaseAvatar(String id) => _studio.selectBaseAvatar(id);
  void equipItem(AvatarItem item) => _studio.equipItem(item);
  void unequipCategory(AvatarItemCategory category) =>
      _studio.unequipCategory(category);
  String getEquippedAssetId(AvatarItemCategory category) =>
      _studio.getEquippedAssetId(category);
  void setSearchQuery(String query) => _studio.setSearchQuery(query);
  void setSortMode(AvatarSortMode mode) => _studio.setSortMode(mode);
  void toggleFilter(AvatarFilterFlag flag) => _studio.toggleFilter(flag);
  void clearFilters() => _studio.clearFilters();
  void resetToEquipped() => _studio.resetToEquipped();
  Future<void> loadInitialData() => _studio.loadInitialData();
  Future<void> fetchAvatar() => _studio.fetchAvatar();
  Future<void> fetchInventory() => _studio.fetchInventory();
  Future<void> fetchFullInventory() => _studio.fetchFullInventory();
  Future<void> fetchCategories() => _studio.fetchCategories();
  Future<List<AvatarItem>> fetchItemsByCategory(
    String categoryId, {
    int page = 0,
  }) => _studio.fetchItemsByCategory(categoryId, page: page);
  Future<void> loadMoreItems() => _studio.loadMoreItems();
  Future<bool> saveAvatar() => _studio.saveAvatar();
  Future<bool> saveAvatarLegacy() => _studio.saveAvatarLegacy();
  Future<bool> migrateFromLegacy(Map<String, dynamic> oldAvatarData) =>
      _studio.migrateFromLegacy(oldAvatarData);
  void playAnimation(AvatarAnimation anim) => _studio.playAnimation(anim);
  void onAnimationComplete() => _studio.onAnimationComplete();
  void toggleSound() => _studio.toggleSound();
  void showEvent(
    EventType event, {
    int xp = 0,
    int coins = 0,
    String? subtitle,
  }) => _studio.showEvent(event, xp: xp, coins: coins, subtitle: subtitle);
  void clearError() => _studio.clearError();

  /// Clears the provider instances owned by this compatibility wrapper when
  /// the logged-in child changes.
  void reset() {
    _studio.reset();
    _inventory.reset();
    _shop.reset();
  }

  // Shop-specific methods
  Future<void> fetchStore() => _shop.fetchStore();
  Future<bool> buyItem(String assetId) async {
    final result = await _shop.buyItem(assetId);
    if (result) {
      await _studio.fetchAvatar();
    }
    return result;
  }

  // Inventory-specific methods
  Future<bool> equipToServer(String assetId) async {
    final result = await _inventory.equipToServer(assetId);
    if (result) {
      await _studio.fetchInventory();
    }
    return result;
  }
}

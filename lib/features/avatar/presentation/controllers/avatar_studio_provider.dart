import 'package:flutter/foundation.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/avatar/data/repositories/avatar_repository.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_category.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_inventory.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';

enum AvatarSortMode {
  newest,
  oldest,
  priceAsc,
  priceDesc,
  nameAZ,
  nameZA,
  rarity,
}

enum AvatarFilterFlag { owned, locked, premium, seasonal, limitedEdition, new_ }

class AvatarStudioProvider extends ChangeNotifier {
  final AuthProvider _auth;

  AvatarState? _avatar;
  List<AvatarItem> _inventoryItems = [];
  List<AvatarCategory> _categories = [];
  AvatarInventory? _fullInventory;
  bool _loading = false;
  String? _error;
  AvatarItemCategory _selectedCategory = AvatarItemCategory.hair;
  AvatarAnimation _currentAnimation = AvatarAnimation.idle;
  final List<AvatarAnimation> _animationQueue = [];
  bool _animating = false;
  bool _soundEnabled = true;
  bool _migrated = false;

  String _previewBaseAvatar = '';
  EquippedItems _previewEquipped = EquippedItems();
  AvatarGender _previewGender = AvatarGender.female;

  String _searchQuery = '';
  AvatarSortMode _sortMode = AvatarSortMode.newest;
  final Set<AvatarFilterFlag> _activeFilters = {};
  bool _initialLoadDone = false;

  final bool _hasMoreItems = true;
  bool _loadingMore = false;

  EquippedItems _savedEquipped = EquippedItems();
  bool _hasUnsavedChanges = false;

  AvatarStudioProvider(this._auth);

  AvatarState? get avatar => _avatar;
  List<AvatarItem> get inventoryItems => _inventoryItems;
  List<AvatarCategory> get categories => _categories;
  AvatarInventory? get fullInventory => _fullInventory;
  bool get loading => _loading;
  String? get error => _error;
  AvatarItemCategory get selectedCategory => _selectedCategory;
  AvatarAnimation get currentAnimation => _currentAnimation;
  bool get animating => _animating;
  bool get soundEnabled => _soundEnabled;
  String get previewBaseAvatar => _previewBaseAvatar;
  EquippedItems get previewEquipped => _previewEquipped;
  AvatarGender get previewGender => _previewGender;
  bool get migrated => _migrated;
  String get searchQuery => _searchQuery;
  AvatarSortMode get sortMode => _sortMode;
  Set<AvatarFilterFlag> get activeFilters => _activeFilters;
  bool get hasMoreItems => _hasMoreItems;
  bool get loadingMore => _loadingMore;
  bool get hasUnsavedChanges => _hasUnsavedChanges;
  bool get initialLoadDone => _initialLoadDone;

  BaseAvatarConfig get baseConfig => BaseAvatars.byId(_previewBaseAvatar);

  List<AvatarItem> get categoryItems {
    var items = AvatarCatalogNew.byCategory(_selectedCategory);
    items = items
        .where((i) => i.gender == null || i.gender == _previewGender)
        .toList();
    return _applySearchFilterSort(items);
  }

  List<AvatarItem> _applySearchFilterSort(List<AvatarItem> items) {
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      items = items
          .where(
            (i) =>
                i.name.toLowerCase().contains(q) ||
                i.description.toLowerCase().contains(q) ||
                i.id.toLowerCase().contains(q),
          )
          .toList();
    }

    if (_activeFilters.isNotEmpty) {
      items = items.where((i) {
        if (_activeFilters.contains(AvatarFilterFlag.owned) &&
            !isOwned(i.assetId)) {
          return false;
        }
        if (_activeFilters.contains(AvatarFilterFlag.locked) &&
            !_isLocked(i)) {
          return false;
        }
        if (_activeFilters.contains(AvatarFilterFlag.premium) &&
            !i.premium) {
          return false;
        }
        if (_activeFilters.contains(AvatarFilterFlag.seasonal) &&
            !i.seasonal) {
          return false;
        }
        if (_activeFilters.contains(AvatarFilterFlag.limitedEdition) &&
            !i.limitedEdition) {
          return false;
        }
        if (_activeFilters.contains(AvatarFilterFlag.new_) && !_isNew(i)) {
          return false;
        }
        return true;
      }).toList();
    }

    switch (_sortMode) {
      case AvatarSortMode.newest:
        items.sort(
          (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
            a.createdAt ?? DateTime(2000),
          ),
        );
      case AvatarSortMode.oldest:
        items.sort(
          (a, b) => (a.createdAt ?? DateTime(2000)).compareTo(
            b.createdAt ?? DateTime(2000),
          ),
        );
      case AvatarSortMode.priceAsc:
        items.sort((a, b) => a.coinCost.compareTo(b.coinCost));
      case AvatarSortMode.priceDesc:
        items.sort((a, b) => b.coinCost.compareTo(a.coinCost));
      case AvatarSortMode.nameAZ:
        items.sort((a, b) => a.name.compareTo(b.name));
      case AvatarSortMode.nameZA:
        items.sort((a, b) => b.name.compareTo(a.name));
      case AvatarSortMode.rarity:
        items.sort((a, b) => b.rarity.index.compareTo(a.rarity.index));
    }

    return items;
  }

  bool _isNew(AvatarItem item) {
    if (item.createdAt == null) return false;
    return DateTime.now().difference(item.createdAt!).inDays < 7;
  }

  bool _isLocked(AvatarItem item) {
    final user = _auth.user;
    final level = user?.level ?? 1;
    return item.unlockLevel > level;
  }

  bool isEquipped(AvatarItem item) {
    switch (item.category) {
      case AvatarItemCategory.hair:
        return _previewEquipped.hair == item.assetId;
      case AvatarItemCategory.eyes:
        return _previewEquipped.eyes == item.assetId;
      case AvatarItemCategory.eyebrows:
        return _previewEquipped.eyebrows == item.assetId;
      case AvatarItemCategory.nose:
        return _previewEquipped.nose == item.assetId;
      case AvatarItemCategory.mouth:
        return _previewEquipped.mouth == item.assetId;
      case AvatarItemCategory.skin:
        return _previewEquipped.skin == item.assetId;
      case AvatarItemCategory.shirt:
      case AvatarItemCategory.top:
        return _previewEquipped.shirt == item.assetId;
      case AvatarItemCategory.pants:
      case AvatarItemCategory.bottom:
        return _previewEquipped.pants == item.assetId;
      case AvatarItemCategory.shoes:
        return _previewEquipped.shoes == item.assetId;
      case AvatarItemCategory.hat:
        return _previewEquipped.hat == item.assetId;
      case AvatarItemCategory.glasses:
        return _previewEquipped.glasses == item.assetId;
      case AvatarItemCategory.backpack:
      case AvatarItemCategory.back:
        return _previewEquipped.backpack == item.assetId;
      case AvatarItemCategory.accessory:
      case AvatarItemCategory.necklace:
      case AvatarItemCategory.watch:
      case AvatarItemCategory.hand:
        return _previewEquipped.accessory == item.assetId;
      case AvatarItemCategory.pet:
        return _previewEquipped.pet == item.assetId;
      case AvatarItemCategory.animation:
      case AvatarItemCategory.effect:
        return _previewEquipped.animation == item.assetId;
      case AvatarItemCategory.frame:
        return _previewEquipped.frame == item.assetId;
      case AvatarItemCategory.background:
        return _previewEquipped.background == item.assetId;
      case AvatarItemCategory.pose:
        return false;
    }
  }

  bool isOwned(String assetId) {
    if (assetId.isEmpty) return false;
    return _inventoryItems.any((i) => i.assetId == assetId);
  }

  bool isFree(String assetId) {
    final item = AvatarCatalogNew.byAssetId(assetId);
    return item?.price == 0;
  }

  bool isInFullInventory(String itemId) {
    return _fullInventory?.owns(itemId) ?? false;
  }

  void selectCategory(AvatarItemCategory category) {
    _selectedCategory = category;
    _searchQuery = '';
    notifyListeners();
  }

  void selectBaseAvatar(String id) {
    final config = BaseAvatars.byId(id);
    _previewBaseAvatar = id;
    _previewGender = config.gender;
    _applyDefaults(config);
    notifyListeners();
  }

  void _applyDefaults(BaseAvatarConfig config) {
    _previewEquipped = EquippedItems(
      hair: config.defaultHair,
      eyes: config.defaultEyes,
      eyebrows: config.defaultEyebrows,
      mouth: config.defaultMouth,
      shirt: config.defaultTop,
      pants: config.defaultBottom,
      shoes: config.defaultShoes,
    );
    if (_avatar != null) {
      _previewEquipped = _previewEquipped.copyWith({
        'hat': _avatar!.equippedItems.hat,
        'glasses': _avatar!.equippedItems.glasses,
        'backpack': _avatar!.equippedItems.backpack,
        'accessory': _avatar!.equippedItems.accessory,
        'pet': _avatar!.equippedItems.pet,
        'animation': _avatar!.equippedItems.animation,
        'skinTone': _avatar!.equippedItems.skinTone,
        'nose': _avatar!.equippedItems.nose,
        'frame': _avatar!.equippedItems.frame,
        'background': _avatar!.equippedItems.background,
      });
    }
  }

  void equipItem(AvatarItem item) {
    switch (item.category) {
      case AvatarItemCategory.pose:
        break;
      default:
        _previewEquipped = _previewEquipped.copyWith({
          item.category.name: item.assetId,
        });
    }
    _checkUnsavedChanges();
    _currentAnimation = AvatarAnimation.happy;
    notifyListeners();
  }

  void unequipCategory(AvatarItemCategory category) {
    switch (category) {
      case AvatarItemCategory.skin:
      case AvatarItemCategory.pose:
        break;
      default:
        _previewEquipped = _previewEquipped.copyWith({category.name: ''});
    }
    _checkUnsavedChanges();
    notifyListeners();
  }

  String getEquippedAssetId(AvatarItemCategory category) {
    switch (category) {
      case AvatarItemCategory.hair:
        return _previewEquipped.hair;
      case AvatarItemCategory.eyes:
        return _previewEquipped.eyes;
      case AvatarItemCategory.eyebrows:
        return _previewEquipped.eyebrows;
      case AvatarItemCategory.nose:
        return _previewEquipped.nose;
      case AvatarItemCategory.mouth:
        return _previewEquipped.mouth;
      case AvatarItemCategory.skin:
        return _previewEquipped.skinTone;
      case AvatarItemCategory.shirt:
      case AvatarItemCategory.top:
        return _previewEquipped.shirt;
      case AvatarItemCategory.pants:
      case AvatarItemCategory.bottom:
        return _previewEquipped.pants;
      case AvatarItemCategory.shoes:
        return _previewEquipped.shoes;
      case AvatarItemCategory.hat:
        return _previewEquipped.hat;
      case AvatarItemCategory.glasses:
        return _previewEquipped.glasses;
      case AvatarItemCategory.backpack:
      case AvatarItemCategory.back:
        return _previewEquipped.backpack;
      case AvatarItemCategory.accessory:
      case AvatarItemCategory.necklace:
      case AvatarItemCategory.watch:
      case AvatarItemCategory.hand:
        return _previewEquipped.accessory;
      case AvatarItemCategory.pet:
        return _previewEquipped.pet;
      case AvatarItemCategory.animation:
      case AvatarItemCategory.effect:
        return _previewEquipped.animation;
      case AvatarItemCategory.frame:
        return _previewEquipped.frame;
      case AvatarItemCategory.background:
        return _previewEquipped.background;
      case AvatarItemCategory.pose:
        return '';
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortMode(AvatarSortMode mode) {
    _sortMode = mode;
    notifyListeners();
  }

  void toggleFilter(AvatarFilterFlag flag) {
    if (_activeFilters.contains(flag)) {
      _activeFilters.remove(flag);
    } else {
      _activeFilters.add(flag);
    }
    notifyListeners();
  }

  void clearFilters() {
    _activeFilters.clear();
    _searchQuery = '';
    notifyListeners();
  }

  void _checkUnsavedChanges() {
    _hasUnsavedChanges =
        _previewEquipped.toJson().toString() !=
        _savedEquipped.toJson().toString();
  }

  void resetToEquipped() {
    _previewEquipped = _savedEquipped.copyWith({});
    _hasUnsavedChanges = false;
    notifyListeners();
  }

  Future<void> loadInitialData() async {
    if (_initialLoadDone) return;
    _loading = true;
    notifyListeners();
    try {
      await Future.wait([fetchAvatar(), fetchCategories()]);
      _initialLoadDone = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAvatar() async {
    try {
      _avatar = await AvatarRepository.fetchAvatar(forceRefresh: true);
      _previewBaseAvatar = _avatar!.baseAvatar;
      _previewGender = _avatar!.gender;
      final eq = _avatar!.equippedItems;
      _previewEquipped = EquippedItems(
        hair: eq.hair,
        eyes: eq.eyes,
        eyebrows: eq.eyebrows,
        nose: eq.nose,
        mouth: eq.mouth,
        skinTone: eq.skinTone,
        shirt: eq.shirt,
        pants: eq.pants,
        shoes: eq.shoes,
        hat: eq.hat,
        glasses: eq.glasses,
        backpack: eq.backpack,
        accessory: eq.accessory,
        pet: eq.pet,
        animation: eq.animation,
        frame: eq.frame,
        background: eq.background,
      );
      _savedEquipped = _previewEquipped.copyWith({});
      _hasUnsavedChanges = false;
      _applyDefaults(BaseAvatars.byId(_previewBaseAvatar));
      await fetchInventory();
      _migrated = true;
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> fetchInventory() async {
    try {
      _inventoryItems = await AvatarRepository.fetchInventory(
        forceRefresh: true,
      );
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> fetchFullInventory() async {
    try {
      _fullInventory = await AvatarRepository.fetchFullInventory(
        forceRefresh: true,
      );
      notifyListeners();
    } catch (e) {
      await fetchInventory();
    }
  }

  Future<void> fetchCategories() async {
    try {
      _categories = await AvatarRepository.fetchCategories(forceRefresh: true);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<List<AvatarItem>> fetchItemsByCategory(
    String categoryId, {
    int page = 0,
  }) async {
    try {
      return await AvatarRepository.fetchItemsByCategory(categoryId);
    } catch (e) {
      _error = e.toString();
      return [];
    }
  }

  Future<void> loadMoreItems() async {
    if (_loadingMore || !_hasMoreItems) return;
    _loadingMore = true;
    notifyListeners();
    _loadingMore = false;
  }

  Future<bool> saveAvatar() async {
    _loading = true;
    notifyListeners();
    try {
      // Only send items the child actually owns. Base-avatar defaults are
      // not automatically owned and the backend rejects any equipped item
      // that is not in the child's inventory with 403 "Item not owned".
      final raw = _previewEquipped.toJson();
      final filtered = EquippedItems.fromJson(
        Map<String, dynamic>.fromEntries(
          raw.entries.where((e) => e.value == '' || isOwned(e.value as String)),
        ),
      );
      _avatar = await AvatarRepository.saveAvatar(
        baseAvatar: _previewBaseAvatar,
        equippedItems: filtered,
      );
      _savedEquipped = _previewEquipped.copyWith({});
      _hasUnsavedChanges = false;
      _loading = false;
      notifyListeners();
      playAnimation(AvatarAnimation.celebrate);
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> saveAvatarLegacy() async {
    _loading = true;
    notifyListeners();
    try {
      _avatar = await AvatarRepository.saveAvatarLegacy(
        baseAvatar: _previewBaseAvatar,
        equippedItems: _previewEquipped,
      );
      _savedEquipped = _previewEquipped.copyWith({});
      _hasUnsavedChanges = false;
      _loading = false;
      notifyListeners();
      playAnimation(AvatarAnimation.celebrate);
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> migrateFromLegacy(Map<String, dynamic> oldAvatarData) async {
    try {
      _avatar = await AvatarRepository.migrateAvatar(oldAvatarData);
      _previewBaseAvatar = _avatar!.baseAvatar;
      _previewGender = _avatar!.gender;
      _previewEquipped = _avatar!.equippedItems;
      _migrated = true;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void playAnimation(AvatarAnimation anim) {
    if (_animating) {
      _animationQueue.add(anim);
      return;
    }
    _animating = true;
    _currentAnimation = anim;
    notifyListeners();
  }

  void onAnimationComplete() {
    if (_animationQueue.isNotEmpty) {
      _currentAnimation = _animationQueue.removeAt(0);
      notifyListeners();
    } else {
      _animating = false;
      _currentAnimation = AvatarAnimation.idle;
      notifyListeners();
    }
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    notifyListeners();
  }

  void showEvent(
    EventType event, {
    int xp = 0,
    int coins = 0,
    String? subtitle,
  }) {
    playAnimation(event.defaultAnimation);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Drops every child-scoped value, including the one-shot initial load
  /// guard, when a different child signs in.
  void reset() {
    _avatar = null;
    _inventoryItems = [];
    _categories = [];
    _fullInventory = null;
    _loading = false;
    _error = null;
    _selectedCategory = AvatarItemCategory.hair;
    _currentAnimation = AvatarAnimation.idle;
    _animationQueue.clear();
    _animating = false;
    _migrated = false;
    _previewBaseAvatar = '';
    _previewEquipped = EquippedItems();
    _previewGender = AvatarGender.female;
    _searchQuery = '';
    _sortMode = AvatarSortMode.newest;
    _activeFilters.clear();
    _initialLoadDone = false;
    _loadingMore = false;
    _savedEquipped = EquippedItems();
    _hasUnsavedChanges = false;
    notifyListeners();
  }
}

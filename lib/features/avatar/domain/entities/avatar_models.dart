import 'package:flutter/material.dart';
import 'package:kiddo_shared/services/logger.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

enum AvatarGender { male, female }

enum AvatarItemCategory {
  hair,
  eyes,
  eyebrows,
  nose,
  mouth,
  skin,
  shirt,
  pants,
  shoes,
  hat,
  glasses,
  backpack,
  accessory,
  pet,
  animation,
  frame,
  background,
  // Legacy aliases kept for backward compatibility
  top,
  bottom,
  necklace,
  watch,
  back,
  hand,
  effect,
  pose,
}

extension AvatarItemCategoryX on AvatarItemCategory {
  String get label {
    switch (this) {
      case AvatarItemCategory.hair:
        return 'Hair';
      case AvatarItemCategory.eyes:
        return 'Eyes';
      case AvatarItemCategory.eyebrows:
        return 'Eyebrows';
      case AvatarItemCategory.nose:
        return 'Nose';
      case AvatarItemCategory.mouth:
        return 'Mouth';
      case AvatarItemCategory.skin:
        return 'Skin';
      case AvatarItemCategory.shirt:
        return 'Shirt';
      case AvatarItemCategory.pants:
        return 'Pants';
      case AvatarItemCategory.shoes:
        return 'Shoes';
      case AvatarItemCategory.hat:
        return 'Hat';
      case AvatarItemCategory.glasses:
        return 'Glasses';
      case AvatarItemCategory.backpack:
        return 'Backpack';
      case AvatarItemCategory.accessory:
        return 'Accessory';
      case AvatarItemCategory.pet:
        return 'Pet';
      case AvatarItemCategory.animation:
        return 'Animation';
      case AvatarItemCategory.frame:
        return 'Frame';
      case AvatarItemCategory.background:
        return 'Background';
      // Legacy
      case AvatarItemCategory.top:
        return 'Shirt';
      case AvatarItemCategory.bottom:
        return 'Pants';
      case AvatarItemCategory.necklace:
        return 'Accessory';
      case AvatarItemCategory.watch:
        return 'Accessory';
      case AvatarItemCategory.back:
        return 'Backpack';
      case AvatarItemCategory.hand:
        return 'Accessory';
      case AvatarItemCategory.effect:
        return 'Animation';
      case AvatarItemCategory.pose:
        return 'Pose';
    }
  }

  IconData get icon {
    switch (this) {
      case AvatarItemCategory.hair:
        return Icons.content_cut_rounded;
      case AvatarItemCategory.eyes:
        return Icons.visibility_rounded;
      case AvatarItemCategory.eyebrows:
        return Icons.flip_rounded;
      case AvatarItemCategory.nose:
        return Icons.near_me_rounded;
      case AvatarItemCategory.mouth:
        return Icons.emoji_emotions_rounded;
      case AvatarItemCategory.skin:
        return Icons.palette_rounded;
      case AvatarItemCategory.shirt:
        return Icons.checkroom_rounded;
      case AvatarItemCategory.pants:
        return Icons.inventory_2_rounded;
      case AvatarItemCategory.shoes:
        return Icons.directions_walk_rounded;
      case AvatarItemCategory.hat:
        return Icons.face_retouching_natural_rounded;
      case AvatarItemCategory.glasses:
        return Icons.wb_sunny_rounded;
      case AvatarItemCategory.backpack:
        return Icons.backpack_rounded;
      case AvatarItemCategory.accessory:
        return Icons.watch_rounded;
      case AvatarItemCategory.pet:
        return Icons.pets_rounded;
      case AvatarItemCategory.animation:
        return Icons.auto_awesome_rounded;
      case AvatarItemCategory.frame:
        return Icons.filter_frames_rounded;
      case AvatarItemCategory.background:
        return Icons.wallpaper_rounded;
      // Legacy
      case AvatarItemCategory.top:
        return Icons.checkroom_rounded;
      case AvatarItemCategory.bottom:
        return Icons.inventory_2_rounded;
      case AvatarItemCategory.necklace:
        return Icons.format_paint_rounded;
      case AvatarItemCategory.watch:
        return Icons.watch_rounded;
      case AvatarItemCategory.back:
        return Icons.backpack_rounded;
      case AvatarItemCategory.hand:
        return Icons.pan_tool_rounded;
      case AvatarItemCategory.effect:
        return Icons.auto_awesome_rounded;
      case AvatarItemCategory.pose:
        return Icons.accessibility_new_rounded;
    }
  }

  /// Collapses legacy category names into the single slot the studio shows.
  AvatarItemCategory get canonical => fromLegacy(name);

  /// Maps legacy category names to new standard names
  static AvatarItemCategory fromLegacy(String name) {
    switch (name) {
      case 'top':
        return AvatarItemCategory.shirt;
      case 'bottom':
        return AvatarItemCategory.pants;
      case 'necklace':
      case 'watch':
      case 'hand':
        return AvatarItemCategory.accessory;
      case 'back':
        return AvatarItemCategory.backpack;
      case 'effect':
        return AvatarItemCategory.animation;
      default:
        return AvatarItemCategory.values.firstWhere(
          (c) => c.name == name,
          orElse: () => AvatarItemCategory.hair,
        );
    }
  }

  /// Maps new category names to legacy names for backward compat
  String get legacyName {
    switch (this) {
      case AvatarItemCategory.shirt:
        return 'top';
      case AvatarItemCategory.pants:
        return 'bottom';
      case AvatarItemCategory.backpack:
        return 'back';
      case AvatarItemCategory.accessory:
        return 'necklace';
      case AvatarItemCategory.animation:
        return 'effect';
      default:
        return name;
    }
  }

  bool get isNewCategory => switch (this) {
    AvatarItemCategory.nose ||
    AvatarItemCategory.frame ||
    AvatarItemCategory.background => true,
    _ => false,
  };
}

enum ItemRarity { common, rare, epic, legendary, mythic }

extension ItemRarityX on ItemRarity {
  String get label {
    switch (this) {
      case ItemRarity.common:
        return 'Common';
      case ItemRarity.rare:
        return 'Rare';
      case ItemRarity.epic:
        return 'Epic';
      case ItemRarity.legendary:
        return 'Legendary';
      case ItemRarity.mythic:
        return 'Mythic';
    }
  }

  Color get color {
    switch (this) {
      case ItemRarity.common:
        return KidTokens.inkMuted;
      case ItemRarity.rare:
        return KidTokens.sky;
      case ItemRarity.epic:
        return KidTokens.sky700;
      case ItemRarity.legendary:
        return KidTokens.marigold;
      case ItemRarity.mythic:
        return KidTokens.coral;
    }
  }
}

enum AvatarAnimation {
  idle,
  blink,
  wave,
  dance,
  celebrate,
  jump,
  spin,
  clap,
  laugh,
  happy,
  sad,
  thinking,
  excited,
  sleep,
  walk,
  run,
  victory,
  confused,
  point,
  thumbsUp,
  facePalm,
  stretch,
  sit,
  reading,
  highFive,
}

class AvatarItem {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final AvatarItemCategory category;
  final String subcategory;
  final String thumbnail;
  final String assetReference;
  final int coinCost;
  final ItemRarity rarity;
  final int unlockLevel;
  final bool premium;
  final bool seasonal;
  final bool limitedEdition;
  final bool available;
  final int sortOrder;
  final AvatarGender? gender;
  final Map<String, String> colors;
  final String animationEffect;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AvatarItem({
    required this.id,
    this.categoryId = '',
    required this.name,
    this.description = '',
    required this.category,
    this.subcategory = '',
    this.thumbnail = '',
    required this.assetReference,
    this.coinCost = 0,
    this.rarity = ItemRarity.common,
    this.unlockLevel = 1,
    this.premium = false,
    this.seasonal = false,
    this.limitedEdition = false,
    this.available = true,
    this.sortOrder = 0,
    this.gender,
    this.colors = const {},
    this.animationEffect = '',
    this.createdAt,
    this.updatedAt,
  });

  /// Legacy constructor for catalog items (pre-Firestore).
  /// Omits Firestore fields; they default to now.
  factory AvatarItem.catalog({
    required String id,
    required String name,
    String description = '',
    required AvatarItemCategory category,
    String subcategory = '',
    int price = 0,
    ItemRarity rarity = ItemRarity.common,
    required String assetId,
    AvatarGender? gender,
    int unlockLevel = 1,
    bool premium = false,
    int sortOrder = 0,
  }) {
    return AvatarItem(
      id: id,
      name: name,
      description: description,
      category: category,
      subcategory: subcategory,
      assetReference: assetId,
      coinCost: price,
      rarity: rarity,
      unlockLevel: unlockLevel,
      premium: premium,
      gender: gender,
      sortOrder: sortOrder,
      createdAt: DateTime(2024, 1, 1),
      updatedAt: DateTime(2024, 1, 1),
    );
  }

  /// Legacy constructor with old price field
  int get price => coinCost;
  String get assetId => assetReference;

  factory AvatarItem.fromJson(Map<String, dynamic> json) {
    return AvatarItem(
      id: json['_id'] ?? json['id'] ?? '',
      categoryId: json['categoryId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: _parseCategory(json['category']),
      subcategory: json['subcategory'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      assetReference: json['assetReference'] ?? json['assetId'] ?? '',
      coinCost: json['coinCost'] ?? json['price'] ?? json['coins'] ?? 0,
      rarity: _parseRarity(json['rarity']),
      unlockLevel: json['unlockLevel'] ?? 1,
      premium: json['premium'] ?? false,
      seasonal: json['seasonal'] ?? false,
      limitedEdition: json['limitedEdition'] ?? false,
      available: json['available'] ?? json['isAvailable'] ?? true,
      sortOrder: json['sortOrder'] ?? 0,
      gender: json['gender'] == 'male'
          ? AvatarGender.male
          : json['gender'] == 'female'
          ? AvatarGender.female
          : null,
      colors: json['colors'] != null
          ? Map<String, String>.from(json['colors'])
          : {},
      animationEffect: json['animationEffect'] ?? '',
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'categoryId': categoryId,
    'name': name,
    'description': description,
    'category': category.name,
    'subcategory': subcategory,
    'thumbnail': thumbnail,
    'assetReference': assetReference,
    'coinCost': coinCost,
    'rarity': rarity.name,
    'unlockLevel': unlockLevel,
    'premium': premium,
    'seasonal': seasonal,
    'limitedEdition': limitedEdition,
    'available': available,
    'sortOrder': sortOrder,
    'gender': gender?.name,
    'colors': colors,
    'animationEffect': animationEffect,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  static AvatarItemCategory _parseCategory(String? cat) {
    if (cat == null) return AvatarItemCategory.hair;
    // Try new categories first
    try {
      return AvatarItemCategory.values.firstWhere((c) => c.name == cat);
    } catch (e) {
      Logger.warning(
        'Failed to parse avatar category, falling back to legacy: $e',
      );
      return AvatarItemCategoryX.fromLegacy(cat);
    }
  }

  static ItemRarity _parseRarity(String? r) {
    return ItemRarity.values.firstWhere(
      (r2) => r2.name == r,
      orElse: () => ItemRarity.common,
    );
  }

  static DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime.now();
    if (date is String) return DateTime.tryParse(date) ?? DateTime.now();
    if (date is int) return DateTime.fromMillisecondsSinceEpoch(date);
    return DateTime.now();
  }
}

class EquippedItems {
  // New standard field names (STEP 3)
  String hair;
  String eyes;
  String eyebrows;
  String nose;
  String mouth;
  String skinTone;
  String shirt;
  String pants;
  String shoes;
  String hat;
  String glasses;
  String backpack;
  String accessory;
  String pet;
  String animation;
  String frame;
  String background;

  // Legacy fields (backward compat - map to new names)
  String get skin => skinTone;
  set skin(String v) => skinTone = v;
  String get top => shirt;
  set top(String v) => shirt = v;
  String get bottom => pants;
  set bottom(String v) => pants = v;
  String get back => backpack;
  set back(String v) => backpack = v;
  String get necklace => accessory;
  set necklace(String v) => accessory = v;
  String get watch => accessory;
  String get hand => accessory;
  String get effect => animation;
  set effect(String v) => animation = v;
  String get pose => '';

  EquippedItems({
    this.hair = '',
    this.eyes = '',
    this.eyebrows = '',
    this.nose = '',
    this.mouth = '',
    this.skinTone = '',
    this.shirt = '',
    this.pants = '',
    this.shoes = '',
    this.hat = '',
    this.glasses = '',
    this.backpack = '',
    this.accessory = '',
    this.pet = '',
    this.animation = '',
    this.frame = '',
    this.background = '',
  });

  /// Every non-empty equipped asset, including effects and frames.
  Set<String> get assetIds => {
    hair,
    eyes,
    eyebrows,
    nose,
    mouth,
    skinTone,
    shirt,
    pants,
    shoes,
    hat,
    glasses,
    backpack,
    accessory,
    pet,
    animation,
    frame,
    background,
  }.where((id) => id.isNotEmpty).toSet();

  factory EquippedItems.fromJson(Map<String, dynamic>? json) {
    if (json == null) return EquippedItems();
    return EquippedItems(
      hair: json['hair'] ?? '',
      eyes: json['eyes'] ?? '',
      eyebrows: json['eyebrows'] ?? '',
      nose: json['nose'] ?? '',
      mouth: json['mouth'] ?? '',
      skinTone: json['skinTone'] ?? json['skin'] ?? '',
      shirt: json['shirt'] ?? json['top'] ?? '',
      pants: json['pants'] ?? json['bottom'] ?? '',
      shoes: json['shoes'] ?? '',
      hat: json['hat'] ?? '',
      glasses: json['glasses'] ?? '',
      backpack: json['backpack'] ?? json['back'] ?? '',
      accessory:
          json['accessory'] ??
          json['necklace'] ??
          json['watch'] ??
          json['hand'] ??
          '',
      pet: json['pet'] ?? '',
      animation: json['animation'] ?? json['effect'] ?? '',
      frame: json['frame'] ?? '',
      background: json['background'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'hair': hair,
    'eyes': eyes,
    'eyebrows': eyebrows,
    'nose': nose,
    'mouth': mouth,
    'skinTone': skinTone,
    'shirt': shirt,
    'pants': pants,
    'shoes': shoes,
    'hat': hat,
    'glasses': glasses,
    'backpack': backpack,
    'accessory': accessory,
    'pet': pet,
    'animation': animation,
    'frame': frame,
    'background': background,
  };

  /// Backward-compatible JSON with legacy field names
  Map<String, dynamic> toLegacyJson() => {
    'hair': hair,
    'eyes': eyes,
    'eyebrows': eyebrows,
    'mouth': mouth,
    'skin': skinTone,
    'top': shirt,
    'bottom': pants,
    'shoes': shoes,
    'hat': hat,
    'glasses': glasses,
    'back': backpack,
    'necklace': accessory,
    'pet': pet,
    'effect': animation,
  };

  EquippedItems copyWith(Map<String, String> updates) {
    return EquippedItems(
      hair: updates['hair'] ?? hair,
      eyes: updates['eyes'] ?? eyes,
      eyebrows: updates['eyebrows'] ?? eyebrows,
      nose: updates['nose'] ?? nose,
      mouth: updates['mouth'] ?? mouth,
      skinTone: updates['skinTone'] ?? updates['skin'] ?? skinTone,
      shirt: updates['shirt'] ?? updates['top'] ?? shirt,
      pants: updates['pants'] ?? updates['bottom'] ?? pants,
      shoes: updates['shoes'] ?? shoes,
      hat: updates['hat'] ?? hat,
      glasses: updates['glasses'] ?? glasses,
      backpack: updates['backpack'] ?? updates['back'] ?? backpack,
      accessory:
          updates['accessory'] ??
          updates['necklace'] ??
          updates['watch'] ??
          updates['hand'] ??
          accessory,
      pet: updates['pet'] ?? pet,
      animation: updates['animation'] ?? updates['effect'] ?? animation,
      frame: updates['frame'] ?? frame,
      background: updates['background'] ?? background,
    );
  }

  /// Migration: Create from old flat map (values are direct asset strings)
  factory EquippedItems.fromOldMap(Map<String, String> old) {
    return EquippedItems(
      hair: old['hair'] ?? '',
      eyes: old['eyes'] ?? '',
      eyebrows: old['eyebrows'] ?? '',
      mouth: old['mouth'] ?? '',
      skinTone: old['skin'] ?? '',
      shirt: old['top'] ?? '',
      pants: old['bottom'] ?? '',
      shoes: old['shoes'] ?? '',
      hat: old['hat'] ?? '',
      glasses: old['glasses'] ?? '',
      backpack: old['back'] ?? '',
      accessory: old['necklace'] ?? old['watch'] ?? old['hand'] ?? '',
      pet: old['pet'] ?? '',
      animation: old['effect'] ?? '',
    );
  }
}

class AvatarState {
  final String id;
  final String childId;
  final String baseAvatar;
  final AvatarGender gender;
  final EquippedItems equippedItems;
  final List<String> inventory;
  final int coinsSpent;
  final List<String> animationsUnlocked;
  final List<String> pets;
  final String currentPose;
  final DateTime? lastDailyReward;

  const AvatarState({
    required this.id,
    required this.childId,
    required this.baseAvatar,
    required this.gender,
    required this.equippedItems,
    this.inventory = const [],
    this.coinsSpent = 0,
    this.animationsUnlocked = const [],
    this.pets = const [],
    this.currentPose = 'idle',
    this.lastDailyReward,
  });

  factory AvatarState.fromJson(Map<String, dynamic> json) {
    return AvatarState(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId']?.toString() ?? '',
      baseAvatar: json['baseAvatar'] ?? 'zara',
      gender: json['gender'] == 'male'
          ? AvatarGender.male
          : AvatarGender.female,
      equippedItems: EquippedItems.fromJson(json['equippedItems']),
      inventory: json['inventory'] != null
          ? List<String>.from(json['inventory'])
          : [],
      coinsSpent: json['coinsSpent'] ?? 0,
      animationsUnlocked: json['animationsUnlocked'] != null
          ? List<String>.from(json['animationsUnlocked'])
          : [],
      pets: json['pets'] != null ? List<String>.from(json['pets']) : [],
      currentPose: json['currentPose'] ?? 'idle',
      lastDailyReward: json['lastDailyReward'] != null
          ? DateTime.tryParse(json['lastDailyReward'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'childId': childId,
    'baseAvatar': baseAvatar,
    'gender': gender.name,
    'equippedItems': equippedItems.toJson(),
    'inventory': inventory,
    'coinsSpent': coinsSpent,
    'animationsUnlocked': animationsUnlocked,
    'pets': pets,
    'currentPose': currentPose,
    'lastDailyReward': lastDailyReward?.toIso8601String(),
  };

  /// Backward-compatible JSON with legacy field names
  Map<String, dynamic> toLegacyJson() => {
    '_id': id,
    'childId': childId,
    'baseAvatar': baseAvatar,
    'gender': gender.name,
    'equippedItems': equippedItems.toLegacyJson(),
    'inventory': inventory,
    'coinsSpent': coinsSpent,
    'animationsUnlocked': animationsUnlocked,
    'pets': pets,
    'currentPose': currentPose,
    'lastDailyReward': lastDailyReward?.toIso8601String(),
  };
}

class AvatarEventState {
  final String currentPose;
  final int points;
  final int xp;
  final int level;
  final int streak;

  const AvatarEventState({
    this.currentPose = 'idle',
    this.points = 0,
    this.xp = 0,
    this.level = 1,
    this.streak = 0,
  });

  factory AvatarEventState.fromJson(Map<String, dynamic> json) {
    return AvatarEventState(
      currentPose: json['currentPose'] ?? 'idle',
      points: json['points'] ?? 0,
      xp: json['xp'] ?? 0,
      level: json['level'] ?? 1,
      streak: json['streak'] ?? 0,
    );
  }
}

enum EventType {
  taskCompleted,
  homeworkDone,
  achievementUnlocked,
  levelUp,
  coinsEarned,
  rewardPurchased,
  dailyLogin,
  sevenDayStreak,
  challengeComplete,
  friendRequest,
  storePurchase,
  avatarSaved,
}

extension EventTypeX on EventType {
  AvatarAnimation get defaultAnimation {
    switch (this) {
      case EventType.taskCompleted:
        return AvatarAnimation.celebrate;
      case EventType.homeworkDone:
        return AvatarAnimation.thumbsUp;
      case EventType.achievementUnlocked:
        return AvatarAnimation.celebrate;
      case EventType.levelUp:
        return AvatarAnimation.dance;
      case EventType.coinsEarned:
        return AvatarAnimation.happy;
      case EventType.rewardPurchased:
        return AvatarAnimation.excited;
      case EventType.dailyLogin:
        return AvatarAnimation.wave;
      case EventType.sevenDayStreak:
        return AvatarAnimation.victory;
      case EventType.challengeComplete:
        return AvatarAnimation.jump;
      case EventType.friendRequest:
        return AvatarAnimation.thinking;
      case EventType.storePurchase:
        return AvatarAnimation.happy;
      case EventType.avatarSaved:
        return AvatarAnimation.celebrate;
    }
  }

  String get title {
    switch (this) {
      case EventType.taskCompleted:
        return 'Task Complete!';
      case EventType.homeworkDone:
        return 'Great Job!';
      case EventType.achievementUnlocked:
        return 'Achievement Unlocked!';
      case EventType.levelUp:
        return 'Level Up!';
      case EventType.coinsEarned:
        return 'Coins Earned!';
      case EventType.rewardPurchased:
        return 'Reward Purchased!';
      case EventType.dailyLogin:
        return 'Welcome Back!';
      case EventType.sevenDayStreak:
        return '7-Day Streak!';
      case EventType.challengeComplete:
        return 'Challenge Complete!';
      case EventType.friendRequest:
        return 'Friend Request!';
      case EventType.storePurchase:
        return 'New Item!';
      case EventType.avatarSaved:
        return 'Lookin\' Good!';
    }
  }
}

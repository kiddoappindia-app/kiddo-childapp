class ParentControlsV2 {
  final String id;
  final String childId;
  final List<String> allowedGames;
  final int dailyPlayTimeMinutes;
  final int playTimeUsedMinutes;
  final RewardMultipliers rewardMultipliers;
  final StoreVisibility storeVisibility;
  final FeatureToggles featureToggles;
  final AccessibilitySettings accessibility;
  final ContentFilters contentFilters;
  final NotificationSettings notificationSettings;
  final ScheduleSettings schedule;

  ParentControlsV2({
    required this.id,
    required this.childId,
    this.allowedGames = const ['chess', 'math', 'memory', 'pattern'],
    this.dailyPlayTimeMinutes = 60,
    this.playTimeUsedMinutes = 0,
    required this.rewardMultipliers,
    required this.storeVisibility,
    required this.featureToggles,
    required this.accessibility,
    required this.contentFilters,
    required this.notificationSettings,
    required this.schedule,
  });

  factory ParentControlsV2.fromJson(Map<String, dynamic> json) {
    return ParentControlsV2(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      allowedGames: List<String>.from(json['allowedGames'] ?? []),
      dailyPlayTimeMinutes: json['dailyPlayTimeMinutes'] ?? 60,
      playTimeUsedMinutes: json['playTimeUsedMinutes'] ?? 0,
      rewardMultipliers: RewardMultipliers.fromJson(json['rewardMultipliers'] ?? {}),
      storeVisibility: StoreVisibility.fromJson(json['storeVisibility'] ?? {}),
      featureToggles: FeatureToggles.fromJson(json['featureToggles'] ?? {}),
      accessibility: AccessibilitySettings.fromJson(json['accessibility'] ?? {}),
      contentFilters: ContentFilters.fromJson(json['contentFilters'] ?? {}),
      notificationSettings: NotificationSettings.fromJson(json['notifications'] ?? {}),
      schedule: ScheduleSettings.fromJson(json['schedule'] ?? {}),
    );
  }

  int get remainingPlayTime => dailyPlayTimeMinutes - playTimeUsedMinutes;
  bool get hasPlayTimeRemaining => remainingPlayTime > 0;
}

class RewardMultipliers {
  final double taskMultiplier;
  final double gameMultiplier;
  final double streakMultiplier;
  final double eventMultiplier;

  RewardMultipliers({
    this.taskMultiplier = 1.0,
    this.gameMultiplier = 1.0,
    this.streakMultiplier = 1.0,
    this.eventMultiplier = 1.0,
  });

  factory RewardMultipliers.fromJson(Map<String, dynamic> json) {
    return RewardMultipliers(
      taskMultiplier: (json['taskMultiplier'] ?? 1.0).toDouble(),
      gameMultiplier: (json['gameMultiplier'] ?? 1.0).toDouble(),
      streakMultiplier: (json['streakMultiplier'] ?? 1.0).toDouble(),
      eventMultiplier: (json['eventMultiplier'] ?? 1.0).toDouble(),
    );
  }
}

class StoreVisibility {
  final bool showAvatarShop;
  final bool showRewardStore;
  final bool showMarketplace;
  final bool showSeasonalItems;

  StoreVisibility({
    this.showAvatarShop = true,
    this.showRewardStore = true,
    this.showMarketplace = true,
    this.showSeasonalItems = true,
  });

  factory StoreVisibility.fromJson(Map<String, dynamic> json) {
    return StoreVisibility(
      showAvatarShop: json['showAvatarShop'] ?? true,
      showRewardStore: json['showRewardStore'] ?? true,
      showMarketplace: json['showMarketplace'] ?? true,
      showSeasonalItems: json['showSeasonalItems'] ?? true,
    );
  }
}

class FeatureToggles {
  final bool petSystemEnabled;
  final bool seasonalEventsEnabled;
  final bool animationsEnabled;
  final bool miniGamesEnabled;
  final bool worldMapEnabled;
  final bool virtualHomeEnabled;
  final bool socialFeaturesEnabled;
  final bool dailyJourneyEnabled;

  FeatureToggles({
    this.petSystemEnabled = true,
    this.seasonalEventsEnabled = true,
    this.animationsEnabled = true,
    this.miniGamesEnabled = true,
    this.worldMapEnabled = true,
    this.virtualHomeEnabled = true,
    this.socialFeaturesEnabled = true,
    this.dailyJourneyEnabled = true,
  });

  factory FeatureToggles.fromJson(Map<String, dynamic> json) {
    return FeatureToggles(
      petSystemEnabled: json['petSystemEnabled'] ?? true,
      seasonalEventsEnabled: json['seasonalEventsEnabled'] ?? true,
      animationsEnabled: json['animationsEnabled'] ?? true,
      miniGamesEnabled: json['miniGamesEnabled'] ?? true,
      worldMapEnabled: json['worldMapEnabled'] ?? true,
      virtualHomeEnabled: json['virtualHomeEnabled'] ?? true,
      socialFeaturesEnabled: json['socialFeaturesEnabled'] ?? true,
      dailyJourneyEnabled: json['dailyJourneyEnabled'] ?? true,
    );
  }
}

class AccessibilitySettings {
  final bool dyslexiaFontEnabled;
  final bool reducedMotion;
  final String colorBlindMode;
  final bool voiceGuidance;
  final bool largeText;
  final bool simpleMode;
  final bool highContrast;

  AccessibilitySettings({
    this.dyslexiaFontEnabled = false,
    this.reducedMotion = false,
    this.colorBlindMode = 'none',
    this.voiceGuidance = false,
    this.largeText = false,
    this.simpleMode = false,
    this.highContrast = false,
  });

  factory AccessibilitySettings.fromJson(Map<String, dynamic> json) {
    return AccessibilitySettings(
      dyslexiaFontEnabled: json['dyslexiaFontEnabled'] ?? false,
      reducedMotion: json['reducedMotion'] ?? false,
      colorBlindMode: json['colorBlindMode'] ?? 'none',
      voiceGuidance: json['voiceGuidance'] ?? false,
      largeText: json['largeText'] ?? false,
      simpleMode: json['simpleMode'] ?? false,
      highContrast: json['highContrast'] ?? false,
    );
  }

  bool get hasAnySetting =>
      dyslexiaFontEnabled || reducedMotion || colorBlindMode != 'none' ||
      voiceGuidance || largeText || simpleMode || highContrast;
}

class ContentFilters {
  final List<String> blockedItems;
  final List<String> blockedPets;
  final List<String> blockedAreas;
  final List<String> blockedGames;
  final int maxPetCount;
  final int maxInventorySize;

  ContentFilters({
    this.blockedItems = const [],
    this.blockedPets = const [],
    this.blockedAreas = const [],
    this.blockedGames = const [],
    this.maxPetCount = 5,
    this.maxInventorySize = 1000,
  });

  factory ContentFilters.fromJson(Map<String, dynamic> json) {
    return ContentFilters(
      blockedItems: List<String>.from(json['blockedItems'] ?? []),
      blockedPets: List<String>.from(json['blockedPets'] ?? []),
      blockedAreas: List<String>.from(json['blockedAreas'] ?? []),
      blockedGames: List<String>.from(json['blockedGames'] ?? []),
      maxPetCount: json['maxPetCount'] ?? 5,
      maxInventorySize: json['maxInventorySize'] ?? 1000,
    );
  }
}

class NotificationSettings {
  final bool dailyReminder;
  final bool achievementAlerts;
  final bool storeAlerts;
  final bool eventAlerts;
  final bool petAlerts;

  NotificationSettings({
    this.dailyReminder = true,
    this.achievementAlerts = true,
    this.storeAlerts = true,
    this.eventAlerts = true,
    this.petAlerts = true,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      dailyReminder: json['dailyReminder'] ?? true,
      achievementAlerts: json['achievementAlerts'] ?? true,
      storeAlerts: json['storeAlerts'] ?? true,
      eventAlerts: json['eventAlerts'] ?? true,
      petAlerts: json['petAlerts'] ?? true,
    );
  }
}

class ScheduleSettings {
  final int quietHoursStart;
  final int quietHoursEnd;
  final int weekendPlayLimit;
  final int weekdayPlayLimit;

  ScheduleSettings({
    this.quietHoursStart = 21,
    this.quietHoursEnd = 7,
    this.weekendPlayLimit = 120,
    this.weekdayPlayLimit = 60,
  });

  factory ScheduleSettings.fromJson(Map<String, dynamic> json) {
    return ScheduleSettings(
      quietHoursStart: json['quietHoursStart'] ?? 21,
      quietHoursEnd: json['quietHoursEnd'] ?? 7,
      weekendPlayLimit: json['weekendPlayLimit'] ?? 120,
      weekdayPlayLimit: json['weekdayPlayLimit'] ?? 60,
    );
  }
}

class SeasonalEvent {
  final String key;
  final String name;
  final String description;
  final String type;
  final String icon;
  final String banner;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final EventConfig config;
  final int sortOrder;
  final List<SpecialDay> specialDays;

  SeasonalEvent({
    required this.key,
    required this.name,
    this.description = '',
    required this.type,
    this.icon = '',
    this.banner = '',
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    required this.config,
    this.sortOrder = 0,
    this.specialDays = const [],
  });

  factory SeasonalEvent.fromJson(Map<String, dynamic> json) {
    return SeasonalEvent(
      key: json['key'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      icon: json['icon'] ?? '',
      banner: json['banner'] ?? '',
      startDate: DateTime.parse(json['startDate']),
      endDate: DateTime.parse(json['endDate']),
      isActive: json['isActive'] ?? true,
      config: EventConfig.fromJson(json['config'] ?? {}),
      sortOrder: json['sortOrder'] ?? 0,
      specialDays: (json['specialDays'] as List<dynamic>?)
              ?.map((d) => SpecialDay.fromJson(d))
              .toList() ??
          [],
    );
  }

  String get id => key;

  bool get isCurrentlyActive {
    final now = DateTime.now();
    return isActive && now.isAfter(startDate) && now.isBefore(endDate);
  }

  bool get isUpcoming => DateTime.now().isBefore(startDate);

  Duration get timeUntilStart => startDate.difference(DateTime.now());
  Duration get timeUntilEnd => endDate.difference(DateTime.now());

  String get typeEmoji {
    switch (type) {
      case 'summer': return '☀️';
      case 'winter': return '❄️';
      case 'halloween': return '🎃';
      case 'christmas': return '🎄';
      case 'birthday': return '🎂';
      case 'school_opening': return '🏫';
      case 'back_to_school': return '📚';
      case 'earth_day': return '🌍';
      case 'festival': return '🎉';
      default: return '✨';
    }
  }
}

class SpecialDay {
  final String id;
  final String name;
  final String reward;
  final DateTime date;

  SpecialDay({
    this.id = '',
    this.name = '',
    this.reward = '',
    required this.date,
  });

  factory SpecialDay.fromJson(Map<String, dynamic> json) {
    return SpecialDay(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      reward: json['reward'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class EventConfig {  final double rewardMultiplier;
  final double xpMultiplier;
  final double coinMultiplier;
  final int dailyBonus;
  final String? themeId;
  final EventColors colors;

  EventConfig({
    this.rewardMultiplier = 1.5,
    this.xpMultiplier = 1.5,
    this.coinMultiplier = 1.5,
    this.dailyBonus = 0,
    this.themeId,
    required this.colors,
  });

  factory EventConfig.fromJson(Map<String, dynamic> json) {
    return EventConfig(
      rewardMultiplier: (json['rewardMultiplier'] ?? 1.5).toDouble(),
      xpMultiplier: (json['xpMultiplier'] ?? 1.5).toDouble(),
      coinMultiplier: (json['coinMultiplier'] ?? 1.5).toDouble(),
      dailyBonus: json['dailyBonus'] ?? 0,
      themeId: json['themeId'],
      colors: EventColors.fromJson(json['colors'] ?? {}),
    );
  }
}

class EventColors {
  final String primary;
  final String secondary;
  final String accent;

  EventColors({
    this.primary = '#FFD700',
    this.secondary = '#FF6B6B',
    this.accent = '#4ECDC4',
  });

  factory EventColors.fromJson(Map<String, dynamic> json) {
    return EventColors(
      primary: json['primary'] ?? '#FFD700',
      secondary: json['secondary'] ?? '#FF6B6B',
      accent: json['accent'] ?? '#4ECDC4',
    );
  }
}

class EventParticipation {
  final String id;
  final String eventKey;
  final int progress;
  final int target;
  final List<String> rewardsClaimed;
  final int totalPointsEarned;
  final bool isActive;
  final List<EventReward> rewards;
  final int totalCheckIns;

  EventParticipation({
    required this.id,
    required this.eventKey,
    this.progress = 0,
    this.target = 100,
    this.rewardsClaimed = const [],
    this.totalPointsEarned = 0,
    this.isActive = true,
    this.rewards = const [],
    this.totalCheckIns = 0,
  });

  factory EventParticipation.fromJson(Map<String, dynamic> json) {
    return EventParticipation(
      id: json['_id'] ?? json['id'] ?? '',
      eventKey: json['eventKey'] ?? '',
      progress: json['progress'] ?? 0,
      target: json['target'] ?? 100,
      rewardsClaimed: List<String>.from(json['rewardsClaimed'] ?? []),
      totalPointsEarned: json['totalPointsEarned'] ?? 0,
      isActive: json['isActive'] ?? true,
      rewards: (json['rewards'] as List<dynamic>?)
              ?.map((r) => EventReward.fromJson(r))
              .toList() ??
          [],
      totalCheckIns: json['totalCheckIns'] ?? 0,
    );
  }

  double get progressPercent => target > 0 ? progress / target : 0;

  bool get claimedAllRewards => rewards.isNotEmpty && rewards.every((r) => r.claimed);
}

class EventReward {
  final String id;
  final String name;
  final bool claimed;

  EventReward({
    this.id = '',
    this.name = '',
    this.claimed = false,
  });

  factory EventReward.fromJson(Map<String, dynamic> json) {
    return EventReward(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      claimed: json['claimed'] ?? false,
    );
  }
}

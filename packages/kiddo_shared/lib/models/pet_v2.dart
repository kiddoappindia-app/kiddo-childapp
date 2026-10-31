class PetV2 {
  final String id;
  final String childId;
  final String petTypeId;
  final String name;
  final int level;
  final int xp;
  final int xpToNextLevel;
  final int hunger;
  final int happiness;
  final int energy;
  final int health;
  final int cleanliness;
  final List<String> skills;
  final int evolutionStage;
  final int totalInteractions;
  final DateTime? lastFedAt;
  final DateTime? lastPlayedAt;
  final DateTime? lastSleptAt;
  final DateTime? lastCleanedAt;
  final DateTime createdAt;

  PetV2({
    required this.id,
    required this.childId,
    required this.petTypeId,
    required this.name,
    this.level = 1,
    this.xp = 0,
    this.xpToNextLevel = 100,
    this.hunger = 80,
    this.happiness = 80,
    this.energy = 100,
    this.health = 100,
    this.cleanliness = 100,
    this.skills = const [],
    this.evolutionStage = 1,
    this.totalInteractions = 0,
    this.lastFedAt,
    this.lastPlayedAt,
    this.lastSleptAt,
    this.lastCleanedAt,
    required this.createdAt,
  });

  factory PetV2.fromJson(Map<String, dynamic> json) {
    return PetV2(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      petTypeId: json['petTypeId'] ?? '',
      name: json['name'] ?? '',
      level: json['level'] ?? 1,
      xp: json['xp'] ?? 0,
      xpToNextLevel: json['xpToNextLevel'] ?? 100,
      hunger: json['hunger'] ?? 80,
      happiness: json['happiness'] ?? 80,
      energy: json['energy'] ?? 100,
      health: json['health'] ?? 100,
      cleanliness: json['cleanliness'] ?? 100,
      skills: List<String>.from(json['skills'] ?? []),
      evolutionStage: json['evolutionStage'] ?? 1,
      totalInteractions: json['totalInteractions'] ?? 0,
      lastFedAt: json['lastFedAt'] != null ? DateTime.parse(json['lastFedAt']) : null,
      lastPlayedAt: json['lastPlayedAt'] != null ? DateTime.parse(json['lastPlayedAt']) : null,
      lastSleptAt: json['lastSleptAt'] != null ? DateTime.parse(json['lastSleptAt']) : null,
      lastCleanedAt: json['lastCleanedAt'] != null ? DateTime.parse(json['lastCleanedAt']) : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  bool get isHungry => hunger < 30;
  bool get isUnhappy => happiness < 30;
  bool get isTired => energy < 30;
  bool get needsCleaning => cleanliness < 30;
  bool get isHealthy => health > 70;

  String get moodLabel {
    if (happiness >= 80) return 'Ecstatic';
    if (happiness >= 60) return 'Happy';
    if (happiness >= 40) return 'Content';
    if (happiness >= 20) return 'Sad';
    return 'Miserable';
  }

  String get moodEmoji {
    if (happiness >= 80) return '😄';
    if (happiness >= 60) return '😊';
    if (happiness >= 40) return '😐';
    if (happiness >= 20) return '😢';
    return '😭';
  }

  double get xpProgress => xpToNextLevel > 0 ? xp / xpToNextLevel : 0;
}

class PetType {
  final String id;
  final String name;
  final String description;
  final String category;
  final String rarity;
  final Map<String, int> baseStats;
  final List<EvolutionStage> evolutionStages;
  final String icon;
  final String color;
  final List<String> sounds;
  final List<String> animations;
  final bool isAvailable;

  PetType({
    required this.id,
    required this.name,
    this.description = '',
    required this.category,
    this.rarity = 'common',
    this.baseStats = const {},
    this.evolutionStages = const [],
    this.icon = '',
    this.color = '#ffffff',
    this.sounds = const [],
    this.animations = const [],
    this.isAvailable = true,
  });

  factory PetType.fromJson(Map<String, dynamic> json) {
    return PetType(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      rarity: json['rarity'] ?? 'common',
      baseStats: Map<String, int>.from(json['baseStats'] ?? {}),
      evolutionStages: (json['evolutionStages'] as List<dynamic>?)
              ?.map((e) => EvolutionStage.fromJson(e))
              .toList() ??
          [],
      icon: json['icon'] ?? '',
      color: json['color'] ?? '#ffffff',
      sounds: List<String>.from(json['sounds'] ?? []),
      animations: List<String>.from(json['animations'] ?? []),
      isAvailable: json['isAvailable'] ?? true,
    );
  }
}

class EvolutionStage {
  final int stage;
  final int requiredLevel;
  final String name;
  final String icon;
  final List<String> unlockedSkills;

  EvolutionStage({
    required this.stage,
    required this.requiredLevel,
    required this.name,
    this.icon = '',
    this.unlockedSkills = const [],
  });

  factory EvolutionStage.fromJson(Map<String, dynamic> json) {
    return EvolutionStage(
      stage: json['stage'] ?? 1,
      requiredLevel: json['requiredLevel'] ?? 1,
      name: json['name'] ?? '',
      icon: json['icon'] ?? '',
      unlockedSkills: List<String>.from(json['unlockedSkills'] ?? []),
    );
  }
}

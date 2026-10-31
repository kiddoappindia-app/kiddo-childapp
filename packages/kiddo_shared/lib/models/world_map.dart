class WorldArea {
  final String id;
  final String name;
  final String description;
  final String type;
  final String icon;
  final String color;
  final String background;
  final Map<String, double> position;
  final List<UnlockRequirement> unlockRequirements;
  final bool isUnlockedByDefault;
  final int sortOrder;
  final List<String> miniGames;
  final List<WorldNpc> npcs;
  final List<WorldCollectible> collectibles;
  final int collectedCollectibles;

  WorldArea({
    required this.id,
    required this.name,
    this.description = '',
    required this.type,
    this.icon = '',
    this.color = '#4ECDC4',
    this.background = '',
    this.position = const {'x': 0, 'y': 0},
    this.unlockRequirements = const [],
    this.isUnlockedByDefault = false,
    this.sortOrder = 0,
    this.miniGames = const [],
    this.npcs = const [],
    this.collectibles = const [],
    this.collectedCollectibles = 0,
  });

  factory WorldArea.fromJson(Map<String, dynamic> json) {
    return WorldArea(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      icon: json['icon'] ?? '',
      color: json['color'] ?? '#4ECDC4',
      background: json['background'] ?? '',
      position: Map<String, double>.from(json['position'] ?? {'x': 0, 'y': 0}),
      unlockRequirements: (json['unlockRequirements'] as List<dynamic>?)
              ?.map((r) => UnlockRequirement.fromJson(r))
              .toList() ??
          [],
      isUnlockedByDefault: json['isUnlockedByDefault'] ?? false,
      sortOrder: json['sortOrder'] ?? 0,
      miniGames: List<String>.from(json['miniGames'] ?? []),
      npcs: (json['npcs'] as List<dynamic>?)
              ?.map((n) => WorldNpc.fromJson(n))
              .toList() ??
          [],
      collectibles: (json['collectibles'] as List<dynamic>?)
              ?.map((c) => WorldCollectible.fromJson(c))
              .toList() ??
          [],
      collectedCollectibles: json['collectedCollectibles'] ?? 0,
    );
  }

  String get typeEmoji {
    switch (type) {
      case 'home': return '🏠';
      case 'school': return '🏫';
      case 'park': return '🌳';
      case 'library': return '📚';
      case 'space': return '🚀';
      case 'ocean': return '🌊';
      case 'jungle': return '🌴';
      case 'castle': return '🏰';
      case 'science_lab': return '🔬';
      case 'art_studio': return '🎨';
      default: return '📍';
    }
  }

  int get totalCollectibles => collectibles.length;

  String get unlockRequirementText {
    if (unlockRequirements.isEmpty) return 'Unlock with progress';
    return unlockRequirements.map((r) => '${r.type}: ${r.value}').join(', ');
  }
}

class UnlockRequirement {
  final String type;
  final int value;
  final String description;

  UnlockRequirement({
    required this.type,
    this.value = 0,
    this.description = '',
  });

  factory UnlockRequirement.fromJson(Map<String, dynamic> json) {
    return UnlockRequirement(
      type: json['type'] ?? '',
      value: json['value'] ?? 0,
      description: json['description'] ?? '',
    );
  }
}

class WorldNpc {
  final String id;
  final String name;
  final String role;
  final List<String> dialogue;
  final String icon;

  WorldNpc({
    required this.id,
    required this.name,
    this.role = '',
    this.dialogue = const [],
    this.icon = '',
  });

  factory WorldNpc.fromJson(Map<String, dynamic> json) {
    return WorldNpc(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? '',
      dialogue: List<String>.from(json['dialogue'] ?? []),
      icon: json['icon'] ?? '',
    );
  }

  String get emoji => icon.isNotEmpty ? icon : '🧑';

  String get greeting => dialogue.isNotEmpty ? dialogue.first : 'Hello!';
}

class WorldCollectible {
  final String id;
  final String name;
  final String type;
  final Map<String, double> position;
  final String icon;

  WorldCollectible({
    required this.id,
    required this.name,
    this.type = '',
    this.position = const {'x': 0, 'y': 0},
    this.icon = '',
  });

  factory WorldCollectible.fromJson(Map<String, dynamic> json) {
    return WorldCollectible(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      position: Map<String, double>.from(json['position'] ?? {'x': 0, 'y': 0}),
      icon: json['icon'] ?? '',
    );
  }

  String get emoji => icon.isNotEmpty ? icon : '⭐';
}

class WorldProgress {
  final String id;
  final List<String> unlockedAreas;
  final String currentArea;
  final List<String> visitedAreas;
  final List<String> collectiblesFound;
  final List<String> npcsInteracted;
  final int totalExploreTime;
  final int totalXp;

  WorldProgress({
    required this.id,
    this.unlockedAreas = const ['home'],
    this.currentArea = 'home',
    this.visitedAreas = const [],
    this.collectiblesFound = const [],
    this.npcsInteracted = const [],
    this.totalExploreTime = 0,
    this.totalXp = 0,
  });

  factory WorldProgress.fromJson(Map<String, dynamic> json) {
    return WorldProgress(
      id: json['_id'] ?? json['id'] ?? '',
      unlockedAreas: List<String>.from(json['unlockedAreas'] ?? ['home']),
      currentArea: json['currentArea'] ?? 'home',
      visitedAreas: List<String>.from(json['visitedAreas'] ?? []),
      collectiblesFound: List<String>.from(json['collectiblesFound'] ?? []),
      npcsInteracted: List<String>.from(json['npcsInteracted'] ?? []),
      totalExploreTime: json['totalExploreTime'] ?? 0,
      totalXp: json['totalXp'] ?? 0,
    );
  }

  List<String> get collectedItems => collectiblesFound;
}

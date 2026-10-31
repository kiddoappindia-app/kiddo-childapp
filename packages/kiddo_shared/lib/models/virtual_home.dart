class VirtualHome {
  final String id;
  final String childId;
  final String name;
  final List<Room> rooms;
  final int totalDecorations;
  final DateTime createdAt;

  VirtualHome({
    required this.id,
    required this.childId,
    required this.name,
    this.rooms = const [],
    this.totalDecorations = 0,
    required this.createdAt,
  });

  factory VirtualHome.fromJson(Map<String, dynamic> json) {
    return VirtualHome(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      name: json['name'] ?? 'My Home',
      rooms: (json['rooms'] as List<dynamic>?)
              ?.map((r) => Room.fromJson(r))
              .toList() ??
          [],
      totalDecorations: json['totalDecorations'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  int get unlockedRooms => rooms.where((r) => r.isUnlocked).length;

  int get totalFurniture => rooms.fold(0, (sum, r) => sum + r.furniture.length);

  int get styleScore => unlockedRooms * 20 + totalDecorations * 5;
}

class Room {
  final String roomId;
  final String type;
  final String name;
  final List<FurniturePlacement> furniture;
  final List<DecorationPlacement> decorations;
  final String? theme;
  final bool isUnlocked;

  Room({
    required this.roomId,
    required this.type,
    required this.name,
    this.furniture = const [],
    this.decorations = const [],
    this.theme,
    this.isUnlocked = false,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      roomId: json['roomId'] ?? '',
      type: json['type'] ?? '',
      name: json['name'] ?? '',
      furniture: (json['furniture'] as List<dynamic>?)
              ?.map((f) => FurniturePlacement.fromJson(f))
              .toList() ??
          [],
      decorations: (json['decorations'] as List<dynamic>?)
              ?.map((d) => DecorationPlacement.fromJson(d))
              .toList() ??
          [],
      theme: json['theme'],
      isUnlocked: json['isUnlocked'] ?? false,
    );
  }

  String get typeEmoji {
    switch (type) {
      case 'bedroom': return '🛏️';
      case 'study': return '📚';
      case 'garden': return '🌿';
      case 'pet_area': return '🐾';
      case 'achievement_wall': return '🏆';
      case 'bookshelf': return '📖';
      case 'toy_shelf': return '🧸';
      case 'playroom': return '🎮';
      default: return '🏠';
    }
  }

  bool get unlocked => isUnlocked;

  String get typeName {
    switch (type) {
      case 'bedroom': return 'Bedroom';
      case 'study': return 'Study';
      case 'garden': return 'Garden';
      case 'pet_area': return 'Pet Area';
      case 'achievement_wall': return 'Achievement Wall';
      case 'bookshelf': return 'Bookshelf';
      case 'toy_shelf': return 'Toy Shelf';
      case 'playroom': return 'Playroom';
      default: return 'Room';
    }
  }

  List<FurniturePlacement> get furniturePlacements => furniture;

  String? get unlockRequirement {
    switch (type) {
      case 'playroom': return 'Reach level 3';
      case 'garden': return 'Reach level 2';
      case 'pet_area': return 'Adopt a pet';
      default: return null;
    }
  }
}

class FurniturePlacement {
  final String furnitureId;
  final String name;
  final String category;
  final Map<String, double> position;
  final double rotation;
  final double scale;

  FurniturePlacement({
    required this.furnitureId,
    required this.name,
    required this.category,
    this.position = const {'x': 0, 'y': 0},
    this.rotation = 0,
    this.scale = 1,
  });

  factory FurniturePlacement.fromJson(Map<String, dynamic> json) {
    return FurniturePlacement(
      furnitureId: json['furnitureId'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      position: Map<String, double>.from(json['position'] ?? {'x': 0, 'y': 0}),
      rotation: (json['rotation'] ?? 0).toDouble(),
      scale: (json['scale'] ?? 1).toDouble(),
    );
  }

  String get slotEmoji {
    switch (category) {
      case 'bed': return '🛏️';
      case 'desk': return '🪑';
      case 'chair': return '🪑';
      case 'lamp': return '💡';
      case 'storage': return '🗄️';
      case 'decor': return '🎨';
      case 'plant': return '🪴';
      default: return '🪑';
    }
  }

  String get slotName => name;
}

class DecorationPlacement {
  final String decorationId;
  final String name;
  final String type;
  final Map<String, double> position;
  final Map<String, double> size;

  DecorationPlacement({
    required this.decorationId,
    required this.name,
    required this.type,
    this.position = const {'x': 0, 'y': 0},
    this.size = const {'width': 50, 'height': 50},
  });

  factory DecorationPlacement.fromJson(Map<String, dynamic> json) {
    return DecorationPlacement(
      decorationId: json['decorationId'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      position: Map<String, double>.from(json['position'] ?? {'x': 0, 'y': 0}),
      size: Map<String, double>.from(json['size'] ?? {'width': 50, 'height': 50}),
    );
  }
}

class FurnitureItem {
  final String id;
  final String name;
  final String description;
  final String category;
  final List<String> roomType;
  final String rarity;
  final int coinCost;
  final int unlockLevel;
  final String icon;
  final String color;
  final bool isAvailable;

  FurnitureItem({
    required this.id,
    required this.name,
    this.description = '',
    required this.category,
    this.roomType = const [],
    this.rarity = 'common',
    this.coinCost = 0,
    this.unlockLevel = 1,
    this.icon = '',
    this.color = '#ffffff',
    this.isAvailable = true,
  });

  factory FurnitureItem.fromJson(Map<String, dynamic> json) {
    return FurnitureItem(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      roomType: List<String>.from(json['roomType'] ?? []),
      rarity: json['rarity'] ?? 'common',
      coinCost: json['coinCost'] ?? 0,
      unlockLevel: json['unlockLevel'] ?? 1,
      icon: json['icon'] ?? '',
      color: json['color'] ?? '#ffffff',
      isAvailable: json['isAvailable'] ?? true,
    );
  }
}

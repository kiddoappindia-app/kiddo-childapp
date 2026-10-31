class Badge {
  final String id;
  final String key;
  final String title;
  final String description;
  final String icon;
  final String rarity;
  final DateTime? unlockedAt;
  final bool isUnlocked;

  Badge({
    required this.id,
    required this.key,
    required this.title,
    this.description = '',
    this.icon = 'badge',
    this.rarity = 'common',
    this.unlockedAt,
    this.isUnlocked = false,
  });

  String get rarityLabel {
    switch (rarity) {
      case 'common':
        return 'Common';
      case 'rare':
        return 'Rare';
      case 'epic':
        return 'Epic';
      case 'legendary':
        return 'Legendary';
      default:
        return rarity;
    }
  }

  int get rarityOrder {
    switch (rarity) {
      case 'legendary':
        return 4;
      case 'epic':
        return 3;
      case 'rare':
        return 2;
      default:
        return 1;
    }
  }

  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'badge',
      rarity: json['rarity']?.toString() ?? 'common',
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.tryParse(json['unlockedAt'].toString())
          : null,
      isUnlocked: json['isUnlocked'] == true,
    );
  }
}

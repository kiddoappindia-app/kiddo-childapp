class Achievement {
  final String id;
  final String key;
  final String title;
  final String description;
  final String icon;
  final String category;
  final String tier;
  final int progress;
  final int target;
  final int xpReward;
  final int? pointsReward;
  final int? coinsReward;
  final String? badgeId;
  final DateTime? unlockedAt;
  final bool isUnlocked;

  Achievement({
    required this.id,
    required this.key,
    required this.title,
    this.description = '',
    this.icon = 'star',
    this.category = 'tasks',
    this.tier = 'bronze',
    this.progress = 0,
    this.target = 1,
    this.xpReward = 50,
    this.pointsReward,
    this.coinsReward,
    this.badgeId,
    this.unlockedAt,
    this.isUnlocked = false,
  });

  double get progressFraction =>
      target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;

  String get tierLabel {
    switch (tier) {
      case 'bronze':
        return 'Bronze';
      case 'silver':
        return 'Silver';
      case 'gold':
        return 'Gold';
      case 'platinum':
        return 'Platinum';
      default:
        return tier;
    }
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'star',
      category: json['category']?.toString() ?? 'tasks',
      tier: json['tier']?.toString() ?? 'bronze',
      progress: (json['progress'] ?? 0) as int,
      target: (json['target'] ?? 1) as int,
      xpReward: (json['rewards']?['xp'] ?? 50) as int,
      pointsReward: json['rewards']?['points'] as int?,
      coinsReward: json['rewards']?['coins'] as int?,
      badgeId: json['rewards']?['badgeId']?.toString(),
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.tryParse(json['unlockedAt'].toString())
          : null,
      isUnlocked: json['isUnlocked'] == true,
    );
  }
}

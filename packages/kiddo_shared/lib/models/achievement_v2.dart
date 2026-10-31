class AchievementDefinition {
  final String id;
  final String title;
  final String description;
  final String category;
  final String tier;
  final String icon;
  final int requiredCount;
  final String metricType;
  final int rewardCoins;
  final int rewardXp;
  final int rewardStars;
  final String? rewardTitle;
  final bool isActive;
  final int sortOrder;

  AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.tier,
    this.icon = '🏆',
    required this.requiredCount,
    required this.metricType,
    this.rewardCoins = 0,
    this.rewardXp = 0,
    this.rewardStars = 0,
    this.rewardTitle,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory AchievementDefinition.fromJson(Map<String, dynamic> json) {
    return AchievementDefinition(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      tier: json['tier'] ?? 'bronze',
      icon: json['icon'] ?? '🏆',
      requiredCount: json['requiredCount'] ?? 0,
      metricType: json['metricType'] ?? '',
      rewardCoins: json['rewardCoins'] ?? 0,
      rewardXp: json['rewardXp'] ?? 0,
      rewardStars: json['rewardStars'] ?? 0,
      rewardTitle: json['rewardTitle'],
      isActive: json['isActive'] ?? true,
      sortOrder: json['sortOrder'] ?? 0,
    );
  }

  String get tierLabel {
    switch (tier) {
      case 'bronze': return 'Bronze';
      case 'silver': return 'Silver';
      case 'gold': return 'Gold';
      case 'diamond': return 'Diamond';
      case 'legendary': return 'Legendary';
      default: return 'Bronze';
    }
  }

  String get tierEmoji {
    switch (tier) {
      case 'bronze': return '🥉';
      case 'silver': return '🥈';
      case 'gold': return '🥇';
      case 'diamond': return '💎';
      case 'legendary': return '👑';
      default: return '🥉';
    }
  }
}

class ChildAchievement {
  final String id;
  final String childId;
  final String familyId;
  final String achievementId;
  final DateTime unlockedAt;
  final int progress;
  final bool isClaimed;
  final DateTime? claimedAt;
  final AchievementDefinition? definition;

  ChildAchievement({
    required this.id,
    required this.childId,
    required this.familyId,
    required this.achievementId,
    required this.unlockedAt,
    this.progress = 100,
    this.isClaimed = false,
    this.claimedAt,
    this.definition,
  });

  factory ChildAchievement.fromJson(Map<String, dynamic> json) {
    return ChildAchievement(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      familyId: json['familyId'] ?? '',
      achievementId: json['achievementId'] is Map
          ? json['achievementId']['_id'] ?? ''
          : json['achievementId'] ?? '',
      unlockedAt: DateTime.parse(json['unlockedAt'] ?? DateTime.now().toIso8601String()),
      progress: json['progress'] ?? 100,
      isClaimed: json['isClaimed'] ?? false,
      claimedAt: json['claimedAt'] != null ? DateTime.parse(json['claimedAt']) : null,
      definition: json['achievementId'] is Map
          ? AchievementDefinition.fromJson(json['achievementId'])
          : null,
    );
  }
}

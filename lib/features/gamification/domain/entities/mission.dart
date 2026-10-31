class Mission {
  final String id;
  final String key;
  final String title;
  final String description;
  final String icon;
  final String type;
  final int xpReward;
  final int? pointsReward;
  final int? coinsReward;
  final String? badgeId;
  final bool isCompleted;
  final bool prerequisitesMet;
  final bool canStart;

  Mission({
    required this.id,
    required this.key,
    required this.title,
    this.description = '',
    this.icon = 'mission',
    this.type = 'daily',
    this.xpReward = 200,
    this.pointsReward,
    this.coinsReward,
    this.badgeId,
    this.isCompleted = false,
    this.prerequisitesMet = false,
    this.canStart = false,
  });

  factory Mission.fromJson(Map<String, dynamic> json) {
    return Mission(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'mission',
      type: json['type']?.toString() ?? 'daily',
      xpReward: (json['rewards']?['xp'] ?? 200) as int,
      pointsReward: json['rewards']?['points'] as int?,
      coinsReward: json['rewards']?['coins'] as int?,
      badgeId: json['rewards']?['badgeId']?.toString(),
      isCompleted: json['isCompleted'] == true,
      prerequisitesMet: json['prerequisitesMet'] == true,
      canStart: json['canStart'] == true,
    );
  }
}

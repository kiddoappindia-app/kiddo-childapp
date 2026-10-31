class Reward {
  final String id;
  final String title;
  final String description;
  final int pointsCost;
  final int unlockedAtStreak;
  final bool? canRedeem;
  final int? userPoints;
  final bool isActive;

  Reward({
    required this.id,
    required this.title,
    required this.description,
    required this.pointsCost,
    required this.unlockedAtStreak,
    this.canRedeem,
    this.userPoints,
    this.isActive = true,
  });

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      pointsCost: json['pointsCost'] ?? 0,
      unlockedAtStreak: json['unlockedAtStreak'] ?? 0,
      canRedeem: json['canRedeem'],
      userPoints: json['userPoints'],
      isActive: json['isActive'] ?? true,
    );
  }
}

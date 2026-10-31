class ChallengeProgress {
  final String id;
  final String key;
  final String title;
  final String description;
  final String icon;
  final String type;
  final DateTime startDate;
  final DateTime endDate;
  final int progress;
  final int target;
  final int xpReward;
  final int? pointsReward;
  final int? coinsReward;
  final String status;
  final DateTime? claimedAt;
  final bool isActive;
  final bool isRecurring;
  final bool isExpired;

  ChallengeProgress({
    required this.id,
    required this.key,
    required this.title,
    this.description = '',
    this.icon = 'challenge',
    this.type = 'daily',
    required this.startDate,
    required this.endDate,
    this.progress = 0,
    this.target = 1,
    this.xpReward = 100,
    this.pointsReward,
    this.coinsReward,
    this.status = 'active',
    this.claimedAt,
    this.isActive = true,
    this.isRecurring = false,
  }) : isExpired = DateTime.now().isAfter(endDate);

  double get progressFraction =>
      target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;

  bool get isCompleted => progress >= target;

  bool get canClaim => isCompleted && status == 'active' && !isExpired;

  String get typeLabel {
    switch (type) {
      case 'daily':
        return 'Daily';
      case 'weekly':
        return 'Weekly';
      case 'monthly':
        return 'Monthly';
      case 'seasonal':
        return 'Seasonal';
      default:
        return type;
    }
  }

  Duration get timeRemaining => endDate.difference(DateTime.now());

  factory ChallengeProgress.fromJson(Map<String, dynamic> json) {
    return ChallengeProgress(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      icon: json['icon']?.toString() ?? 'challenge',
      type: json['type']?.toString() ?? 'daily',
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'].toString())
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'].toString())
          : DateTime.now(),
      progress: (json['progress'] ?? 0) as int,
      target: (json['target'] ?? 1) as int,
      xpReward: (json['rewards']?['xp'] ?? 100) as int,
      pointsReward: json['rewards']?['points'] as int?,
      coinsReward: json['rewards']?['coins'] as int?,
      status: json['status']?.toString() ?? 'active',
      claimedAt: json['claimedAt'] != null
          ? DateTime.tryParse(json['claimedAt'].toString())
          : null,
      isActive: json['isActive'] == true,
      isRecurring: json['isRecurring'] == true,
    );
  }
}

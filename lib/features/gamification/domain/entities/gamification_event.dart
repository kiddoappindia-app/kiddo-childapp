class GamificationEventData {
  final String id;
  final String key;
  final String title;
  final String description;
  final String? banner;
  final String type;
  final DateTime startDate;
  final DateTime endDate;
  final double multiplier;
  final bool isActive;

  GamificationEventData({
    required this.id,
    required this.key,
    required this.title,
    this.description = '',
    this.banner,
    this.type = 'xp_boost',
    required this.startDate,
    required this.endDate,
    this.multiplier = 2.0,
    this.isActive = true,
  });

  String get typeLabel {
    switch (type) {
      case 'xp_boost':
        return 'XP Boost';
      case 'points_boost':
        return 'Points Boost';
      case 'coins_boost':
        return 'Coins Boost';
      case 'challenge_boost':
        return 'Challenge Boost';
      case 'special':
        return 'Special Event';
      default:
        return type;
    }
  }

  bool get isOngoing =>
      isActive &&
      DateTime.now().isAfter(startDate) &&
      DateTime.now().isBefore(endDate);

  factory GamificationEventData.fromJson(Map<String, dynamic> json) {
    return GamificationEventData(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      banner: json['banner']?.toString(),
      type: json['type']?.toString() ?? 'xp_boost',
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'].toString())
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'].toString())
          : DateTime.now(),
      multiplier: (json['multiplier'] ?? 1.0) as double,
      isActive: json['isActive'] == true,
    );
  }
}

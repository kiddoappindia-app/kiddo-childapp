class DailyJourney {
  final String id;
  final String childId;
  final DateTime date;
  final DailyGift dailyGift;
  final List<DailyMission> dailyMissions;
  final DailyQuote dailyQuote;
  final DailyChallenge dailyChallenge;
  final List<Surprise> surprises;
  final int totalXpEarned;
  final int totalCoinsEarned;
  final int loginStreak;

  DailyJourney({
    required this.id,
    required this.childId,
    required this.date,
    required this.dailyGift,
    this.dailyMissions = const [],
    required this.dailyQuote,
    required this.dailyChallenge,
    this.surprises = const [],
    this.totalXpEarned = 0,
    this.totalCoinsEarned = 0,
    this.loginStreak = 1,
  });

  factory DailyJourney.fromJson(Map<String, dynamic> json) {
    return DailyJourney(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      dailyGift: DailyGift.fromJson(json['dailyGift'] ?? {}),
      dailyMissions: (json['dailyMissions'] as List<dynamic>?)
              ?.map((m) => DailyMission.fromJson(m))
              .toList() ??
          [],
      dailyQuote: DailyQuote.fromJson(json['dailyQuote'] ?? {}),
      dailyChallenge: DailyChallenge.fromJson(json['dailyChallenge'] ?? {}),
      surprises: (json['surprises'] as List<dynamic>?)
              ?.map((s) => Surprise.fromJson(s))
              .toList() ??
          [],
      totalXpEarned: json['totalXpEarned'] ?? 0,
      totalCoinsEarned: json['totalCoinsEarned'] ?? 0,
      loginStreak: json['loginStreak'] ?? 1,
    );
  }

  int get completedMissions => dailyMissions.where((m) => m.completed).length;
  bool get allMissionsCompleted => dailyMissions.every((m) => m.completed);

  List<DailyMission> get missions => dailyMissions;
  DailyQuote get quote => dailyQuote;
  DailyChallenge? get challenge => dailyChallenge;
}

class DailyGift {
  final bool claimed;
  final String giftType;
  final DailyGiftReward reward;

  DailyGift({
    this.claimed = false,
    this.giftType = 'standard',
    required this.reward,
  });

  factory DailyGift.fromJson(Map<String, dynamic> json) {
    return DailyGift(
      claimed: json['claimed'] ?? false,
      giftType: json['giftType'] ?? 'standard',
      reward: DailyGiftReward.fromJson(json['reward'] ?? {}),
    );
  }

  String get giftEmoji {
    switch (giftType) {
      case 'golden': return '🎁';
      case 'silver': return '📦';
      default: return '🎀';
    }
  }

  String get giftName {
    switch (giftType) {
      case 'golden': return 'Golden Gift';
      case 'silver': return 'Silver Gift';
      default: return 'Daily Gift';
    }
  }

  String get giftTier => giftType;

  int get coins => reward.coins;
}

class DailyGiftReward {
  final int coins;
  final int xp;
  final int stars;

  DailyGiftReward({this.coins = 0, this.xp = 0, this.stars = 0});

  factory DailyGiftReward.fromJson(Map<String, dynamic> json) {
    return DailyGiftReward(
      coins: json['coins'] ?? 0,
      xp: json['xp'] ?? 0,
      stars: json['stars'] ?? 0,
    );
  }
}

class DailyMission {
  final String missionId;
  final String title;
  final String description;
  final String type;
  final int target;
  final int progress;
  final bool completed;
  final bool claimed;
  final DailyGiftReward reward;

  DailyMission({
    required this.missionId,
    required this.title,
    this.description = '',
    required this.type,
    this.target = 1,
    this.progress = 0,
    this.completed = false,
    this.claimed = false,
    required this.reward,
  });

  factory DailyMission.fromJson(Map<String, dynamic> json) {
    return DailyMission(
      missionId: json['missionId'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      target: json['target'] ?? 1,
      progress: json['progress'] ?? 0,
      completed: json['completed'] ?? false,
      claimed: json['claimed'] ?? false,
      reward: DailyGiftReward.fromJson(json['reward'] ?? {}),
    );
  }

  double get progressPercent => target > 0 ? progress / target : 0;

  String get id => missionId;

  String get icon => reward.coins > 0 ? '🎯' : '⭐';

  int get rewardPoints => reward.xp;
}

class DailyQuote {
  final String text;
  final String author;
  final bool shown;

  DailyQuote({this.text = '', this.author = '', this.shown = false});

  factory DailyQuote.fromJson(Map<String, dynamic> json) {
    return DailyQuote(
      text: json['text'] ?? '',
      author: json['author'] ?? '',
      shown: json['shown'] ?? false,
    );
  }
}

class DailyChallenge {
  final String id;
  final String title;
  final String description;
  final String type;
  final int target;
  final int progress;
  final bool completed;
  final bool claimed;
  final DailyGiftReward reward;

  DailyChallenge({
    required this.id,
    required this.title,
    this.description = '',
    required this.type,
    this.target = 1,
    this.progress = 0,
    this.completed = false,
    this.claimed = false,
    required this.reward,
  });

  factory DailyChallenge.fromJson(Map<String, dynamic> json) {
    return DailyChallenge(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      target: json['target'] ?? 1,
      progress: json['progress'] ?? 0,
      completed: json['completed'] ?? false,
      claimed: json['claimed'] ?? false,
      reward: DailyGiftReward.fromJson(json['reward'] ?? {}),
    );
  }

  double get progressPercent => target > 0 ? progress / target : 0;
}

class Surprise {
  final String id;
  final String type;
  final String title;
  final String description;
  final String icon;
  final bool shown;
  final bool claimed;
  final int coinReward;

  Surprise({
    required this.id,
    required this.type,
    required this.title,
    this.description = '',
    this.icon = '',
    this.shown = false,
    this.claimed = false,
    this.coinReward = 0,
  });

  factory Surprise.fromJson(Map<String, dynamic> json) {
    return Surprise(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '',
      shown: json['shown'] ?? false,
      claimed: json['claimed'] ?? false,
      coinReward: json['coinReward'] ?? json['reward']?['coins'] ?? 0,
    );
  }

  String get emoji => icon.isNotEmpty ? icon : '🎁';

  bool get revealed => shown;
}

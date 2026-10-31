class PlayerProgress {
  final int level;
  final int xp;
  final int nextLevelXP;
  final String title;
  final int streak;
  final int points;
  final AchievementStats achievements;
  final BadgeStats badges;
  final ChallengeStats challenges;
  final int missionsCompleted;
  final int milestonesCompleted;
  final int loginStreak;

  PlayerProgress({
    this.level = 1,
    this.xp = 0,
    this.nextLevelXP = 100,
    this.title = 'Rookie',
    this.streak = 0,
    this.points = 0,
    AchievementStats? achievements,
    BadgeStats? badges,
    ChallengeStats? challenges,
    this.missionsCompleted = 0,
    this.milestonesCompleted = 0,
    this.loginStreak = 0,
  }) : achievements = achievements ?? AchievementStats(),
       badges = badges ?? BadgeStats(),
       challenges = challenges ?? ChallengeStats();

  double get levelProgress =>
      nextLevelXP > 0 ? (xp / nextLevelXP).clamp(0.0, 1.0) : 0.0;

  int get xpToNextLevel => (nextLevelXP - xp).clamp(0, nextLevelXP);

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    return PlayerProgress(
      level: (json['level'] ?? 1) as int,
      xp: (json['xp'] ?? 0) as int,
      nextLevelXP: (json['nextLevelXP'] ?? 100) as int,
      title: json['title']?.toString() ?? 'Rookie',
      streak: (json['streak'] ?? 0) as int,
      points: (json['points'] ?? 0) as int,
      achievements: json['achievements'] != null
          ? AchievementStats.fromJson(json['achievements'])
          : AchievementStats(),
      badges: json['badges'] != null
          ? BadgeStats.fromJson(json['badges'])
          : BadgeStats(),
      challenges: json['challenges'] != null
          ? ChallengeStats.fromJson(json['challenges'])
          : ChallengeStats(),
      missionsCompleted: (json['missionsCompleted'] ?? 0) as int,
      milestonesCompleted: (json['milestonesCompleted'] ?? 0) as int,
      loginStreak: (json['loginStreak'] ?? 0) as int,
    );
  }
}

class AchievementStats {
  final int unlocked;
  final int total;
  final double progress;

  AchievementStats({this.unlocked = 0, this.total = 0, this.progress = 0.0});

  factory AchievementStats.fromJson(Map<String, dynamic> json) {
    return AchievementStats(
      unlocked: (json['unlocked'] ?? 0) as int,
      total: (json['total'] ?? 0) as int,
      progress: (json['progress'] ?? 0.0) as double,
    );
  }
}

class BadgeStats {
  final int unlocked;
  final int total;
  final double progress;

  BadgeStats({this.unlocked = 0, this.total = 0, this.progress = 0.0});

  factory BadgeStats.fromJson(Map<String, dynamic> json) {
    return BadgeStats(
      unlocked: (json['unlocked'] ?? 0) as int,
      total: (json['total'] ?? 0) as int,
      progress: (json['progress'] ?? 0.0) as double,
    );
  }
}

class ChallengeStats {
  final int active;
  final int claimed;

  ChallengeStats({this.active = 0, this.claimed = 0});

  factory ChallengeStats.fromJson(Map<String, dynamic> json) {
    return ChallengeStats(
      active: (json['active'] ?? 0) as int,
      claimed: (json['claimed'] ?? 0) as int,
    );
  }
}

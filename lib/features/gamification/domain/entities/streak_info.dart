class StreakInfo {
  final int currentStreak;
  final DateTime? lastCompletedAt;
  final bool isAtRisk;
  final bool isBroken;
  final int streakBonus;
  final int nextStreakBonusAt;

  StreakInfo({
    this.currentStreak = 0,
    this.lastCompletedAt,
    this.isAtRisk = false,
    this.isBroken = false,
    this.streakBonus = 0,
    this.nextStreakBonusAt = 3,
  });

  factory StreakInfo.fromJson(Map<String, dynamic> json) {
    return StreakInfo(
      currentStreak: (json['currentStreak'] ?? 0) as int,
      lastCompletedAt: json['lastCompletedAt'] != null
          ? DateTime.tryParse(json['lastCompletedAt'].toString())
          : null,
      isAtRisk: json['isAtRisk'] == true,
      isBroken: json['isBroken'] == true,
      streakBonus: (json['streakBonus'] ?? 0) as int,
      nextStreakBonusAt: (json['nextStreakBonusAt'] ?? 3) as int,
    );
  }
}

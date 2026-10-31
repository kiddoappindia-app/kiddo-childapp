class ChildPermissions {
  final int dailyScreenTimeMinutes;
  final bool gamesEnabled;
  final bool storeEnabled;
  final bool walletEnabled;
  final bool teacherIntegration;
  final bool homeworkMode;
  final bool weekendMode;
  final bool studyMode;

  ChildPermissions({
    this.dailyScreenTimeMinutes = 120,
    this.gamesEnabled = true,
    this.storeEnabled = true,
    this.walletEnabled = true,
    this.teacherIntegration = false,
    this.homeworkMode = false,
    this.weekendMode = false,
    this.studyMode = false,
  });

  factory ChildPermissions.fromJson(Map<String, dynamic> json) {
    return ChildPermissions(
      dailyScreenTimeMinutes: json['dailyScreenTimeMinutes'] ?? 120,
      gamesEnabled: json['gamesEnabled'] ?? true,
      storeEnabled: json['storeEnabled'] ?? true,
      walletEnabled: json['walletEnabled'] ?? true,
      teacherIntegration: json['teacherIntegration'] ?? false,
      homeworkMode: json['homeworkMode'] ?? false,
      weekendMode: json['weekendMode'] ?? false,
      studyMode: json['studyMode'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dailyScreenTimeMinutes': dailyScreenTimeMinutes,
      'gamesEnabled': gamesEnabled,
      'storeEnabled': storeEnabled,
      'walletEnabled': walletEnabled,
      'teacherIntegration': teacherIntegration,
      'homeworkMode': homeworkMode,
      'weekendMode': weekendMode,
      'studyMode': studyMode,
    };
  }

  ChildPermissions copyWith({
    int? dailyScreenTimeMinutes,
    bool? gamesEnabled,
    bool? storeEnabled,
    bool? walletEnabled,
    bool? teacherIntegration,
    bool? homeworkMode,
    bool? weekendMode,
    bool? studyMode,
  }) {
    return ChildPermissions(
      dailyScreenTimeMinutes: dailyScreenTimeMinutes ?? this.dailyScreenTimeMinutes,
      gamesEnabled: gamesEnabled ?? this.gamesEnabled,
      storeEnabled: storeEnabled ?? this.storeEnabled,
      walletEnabled: walletEnabled ?? this.walletEnabled,
      teacherIntegration: teacherIntegration ?? this.teacherIntegration,
      homeworkMode: homeworkMode ?? this.homeworkMode,
      weekendMode: weekendMode ?? this.weekendMode,
      studyMode: studyMode ?? this.studyMode,
    );
  }

  String get screenTimeDisplay {
    final hours = dailyScreenTimeMinutes ~/ 60;
    final minutes = dailyScreenTimeMinutes % 60;
    if (hours == 0) return '${minutes}min';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}min';
  }
}

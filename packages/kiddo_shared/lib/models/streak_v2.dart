class StreakV2 {
  final String id;
  final String childId;
  final String familyId;
  final String streakType;
  final int currentCount;
  final int longestCount;
  final DateTime? lastCompletedDate;
  final DateTime startDate;
  final bool isActive;
  final List<StreakHistoryEntry> history;
  final int totalCompletions;
  final DateTime createdAt;
  final DateTime updatedAt;

  StreakV2({
    required this.id,
    required this.childId,
    required this.familyId,
    required this.streakType,
    this.currentCount = 0,
    this.longestCount = 0,
    this.lastCompletedDate,
    required this.startDate,
    this.isActive = true,
    this.history = const [],
    this.totalCompletions = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StreakV2.fromJson(Map<String, dynamic> json) {
    return StreakV2(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      familyId: json['familyId'] ?? '',
      streakType: json['streakType'] ?? '',
      currentCount: json['currentCount'] ?? 0,
      longestCount: json['longestCount'] ?? 0,
      lastCompletedDate: json['lastCompletedDate'] != null
          ? DateTime.parse(json['lastCompletedDate'])
          : null,
      startDate: DateTime.parse(json['startDate'] ?? DateTime.now().toIso8601String()),
      isActive: json['isActive'] ?? true,
      history: (json['history'] as List<dynamic>?)
              ?.map((h) => StreakHistoryEntry.fromJson(h))
              .toList() ??
          [],
      totalCompletions: json['totalCompletions'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  String get typeLabel {
    switch (streakType) {
      case 'morning_routine': return 'Morning Routine';
      case 'homework': return 'Homework';
      case 'reading': return 'Reading';
      case 'exercise': return 'Exercise';
      case 'healthy_eating': return 'Healthy Eating';
      case 'sleep': return 'Sleep';
      case 'school_attendance': return 'School Attendance';
      case 'perfect_day': return 'Perfect Day';
      case 'perfect_week': return 'Perfect Week';
      case 'perfect_month': return 'Perfect Month';
      default: return streakType;
    }
  }

  String get typeEmoji {
    switch (streakType) {
      case 'morning_routine': return '🌅';
      case 'homework': return '📚';
      case 'reading': return '📖';
      case 'exercise': return '💪';
      case 'healthy_eating': return '🥗';
      case 'sleep': return '😴';
      case 'school_attendance': return '🏫';
      case 'perfect_day': return '⭐';
      case 'perfect_week': return '🏆';
      case 'perfect_month': return '👑';
      default: return '🔥';
    }
  }

  bool get isOnFire => currentCount >= 7;
  bool get isSuperHot => currentCount >= 30;
}

class StreakHistoryEntry {
  final DateTime date;
  final bool completed;
  final int count;

  StreakHistoryEntry({
    required this.date,
    required this.completed,
    required this.count,
  });

  factory StreakHistoryEntry.fromJson(Map<String, dynamic> json) {
    return StreakHistoryEntry(
      date: DateTime.parse(json['date']),
      completed: json['completed'] ?? false,
      count: json['count'] ?? 0,
    );
  }
}

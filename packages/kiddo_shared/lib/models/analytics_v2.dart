class ChildAnalytics {
  final AnalyticsSummary summary;
  final List<DailyAnalytics> dailyData;
  final Map<String, CategoryAnalytics> categoryBreakdown;
  final Map<String, int> difficultyBreakdown;
  final List<WeeklyTrend> weeklyTrend;

  ChildAnalytics({
    required this.summary,
    required this.dailyData,
    required this.categoryBreakdown,
    required this.difficultyBreakdown,
    required this.weeklyTrend,
  });

  factory ChildAnalytics.fromJson(Map<String, dynamic> json) {
    return ChildAnalytics(
      summary: AnalyticsSummary.fromJson(json['summary'] ?? {}),
      dailyData: (json['dailyData'] as List<dynamic>?)
              ?.map((d) => DailyAnalytics.fromJson(d))
              .toList() ??
          [],
      categoryBreakdown: (json['categoryBreakdown'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, CategoryAnalytics.fromJson(v))) ??
          {},
      difficultyBreakdown: Map<String, int>.from(json['difficultyBreakdown'] ?? {}),
      weeklyTrend: (json['weeklyTrend'] as List<dynamic>?)
              ?.map((w) => WeeklyTrend.fromJson(w))
              .toList() ??
          [],
    );
  }
}

class AnalyticsSummary {
  final int totalTasks;
  final int completedTasks;
  final int missedTasks;
  final int lateTasks;
  final int completionRate;
  final int totalPoints;
  final int totalCoins;
  final int totalXp;
  final int avgCompletionMinutes;
  final int currentStreak;
  final int longestStreak;

  AnalyticsSummary({
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.missedTasks = 0,
    this.lateTasks = 0,
    this.completionRate = 0,
    this.totalPoints = 0,
    this.totalCoins = 0,
    this.totalXp = 0,
    this.avgCompletionMinutes = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
  });

  factory AnalyticsSummary.fromJson(Map<String, dynamic> json) {
    return AnalyticsSummary(
      totalTasks: json['totalTasks'] ?? 0,
      completedTasks: json['completedTasks'] ?? 0,
      missedTasks: json['missedTasks'] ?? 0,
      lateTasks: json['lateTasks'] ?? 0,
      completionRate: json['completionRate'] ?? 0,
      totalPoints: json['totalPoints'] ?? 0,
      totalCoins: json['totalCoins'] ?? 0,
      totalXp: json['totalXp'] ?? 0,
      avgCompletionMinutes: json['avgCompletionMinutes'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
    );
  }
}

class DailyAnalytics {
  final DateTime date;
  final int completed;
  final int points;
  final int xp;

  DailyAnalytics({
    required this.date,
    this.completed = 0,
    this.points = 0,
    this.xp = 0,
  });

  factory DailyAnalytics.fromJson(Map<String, dynamic> json) {
    return DailyAnalytics(
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      completed: json['completed'] ?? 0,
      points: json['points'] ?? 0,
      xp: json['xp'] ?? 0,
    );
  }
}

class CategoryAnalytics {
  final int completed;
  final int total;

  CategoryAnalytics({this.completed = 0, this.total = 0});

  factory CategoryAnalytics.fromJson(Map<String, dynamic> json) {
    return CategoryAnalytics(
      completed: json['completed'] ?? 0,
      total: json['total'] ?? 0,
    );
  }

  double get completionRate => total > 0 ? (completed / total * 100) : 0;
}

class WeeklyTrend {
  final String week;
  final int completionRate;
  final int points;

  WeeklyTrend({required this.week, this.completionRate = 0, this.points = 0});

  factory WeeklyTrend.fromJson(Map<String, dynamic> json) {
    return WeeklyTrend(
      week: json['week'] ?? '',
      completionRate: json['completionRate'] ?? 0,
      points: json['points'] ?? 0,
    );
  }
}

class HabitIntelligence {
  final List<HabitInsight> skippedHabits;
  final List<HabitInsight> improvingHabits;
  final List<HabitInsight> weakHabits;
  final List<HabitInsight> strongHabits;
  final String trendSummary;

  HabitIntelligence({
    this.skippedHabits = const [],
    this.improvingHabits = const [],
    this.weakHabits = const [],
    this.strongHabits = const [],
    this.trendSummary = '',
  });

  factory HabitIntelligence.fromJson(Map<String, dynamic> json) {
    return HabitIntelligence(
      skippedHabits: (json['skippedHabits'] as List<dynamic>?)
              ?.map((h) => HabitInsight.fromJson(h))
              .toList() ??
          [],
      improvingHabits: (json['improvingHabits'] as List<dynamic>?)
              ?.map((h) => HabitInsight.fromJson(h))
              .toList() ??
          [],
      weakHabits: (json['weakHabits'] as List<dynamic>?)
              ?.map((h) => HabitInsight.fromJson(h))
              .toList() ??
          [],
      strongHabits: (json['strongHabits'] as List<dynamic>?)
              ?.map((h) => HabitInsight.fromJson(h))
              .toList() ??
          [],
      trendSummary: json['trendSummary'] ?? '',
    );
  }
}

class HabitInsight {
  final String category;
  final int skipCount;
  final int completionRate;
  final int trend;

  HabitInsight({
    required this.category,
    this.skipCount = 0,
    this.completionRate = 0,
    this.trend = 0,
  });

  factory HabitInsight.fromJson(Map<String, dynamic> json) {
    return HabitInsight(
      category: json['category'] ?? '',
      skipCount: json['skipCount'] ?? 0,
      completionRate: json['completionRate'] ?? 0,
      trend: json['trend'] ?? 0,
    );
  }
}

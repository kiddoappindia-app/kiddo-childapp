import 'package:flutter/material.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

import 'quest_task_style.dart';

/// The week at a glance: a compact day strip plus the child's fire streak.
///
/// It intentionally avoids a generic month grid. Each day carries a small
/// state dot (leaf = all done, marigold = waiting, coral = overdue, sky = to
/// do), and today is the one filled midnight cell.
class QuestDayStrip extends StatelessWidget {
  const QuestDayStrip({super.key, required this.tasks, required this.streak});

  final List<Task> tasks;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    final days = List<DateTime>.generate(
      7,
      (index) => DateTime(monday.year, monday.month, monday.day + index),
    );

    final todayTasks = tasks
        .where(
          (task) =>
              !task.isArchived && QuestTaskStyle.taskAppearsOnDay(task, today),
        )
        .toList();
    final todayDone = todayTasks.where((task) => task.isDone).length;

    return Container(
      padding: const EdgeInsets.all(KidTokens.space4),
      decoration: BoxDecoration(
        color: KidTokens.card,
        borderRadius: BorderRadius.circular(KidTokens.radiusXl),
        border: Border.all(color: KidTokens.border),
        boxShadow: KidTokens.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: KidTokens.surfaceMarigold,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: KidTokens.marigold700,
                  size: 24,
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      streak > 0
                          ? QuestBoardCopy.dayStreak(streak)
                          : QuestBoardCopy.startStreak,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      todayDone > 0
                          ? QuestBoardCopy.fireLit
                          : streak > 0
                          ? QuestBoardCopy.feedFlame
                          : QuestBoardCopy.lightFlame,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: KidTokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Text(
                QuestBoardCopy.thisWeek,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: KidTokens.sky700,
                  letterSpacing: KidTokens.trackingWide,
                ),
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final day in days)
                Expanded(
                  child: _DayCell(
                    day: day,
                    isToday: _sameDay(day, today),
                    tasks: tasks
                        .where(
                          (task) =>
                              !task.isArchived &&
                              QuestTaskStyle.taskAppearsOnDay(task, day),
                        )
                        .toList(),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.tasks,
  });

  final DateTime day;
  final bool isToday;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weekday = _weekdayLetter(day.weekday);
    final weekdayName = _weekdayName(day.weekday);
    final dotColor = _dotColor();

    final dayTextStyle = theme.textTheme.labelSmall?.copyWith(
      color: isToday ? KidTokens.white : KidTokens.inkMuted,
      fontWeight: FontWeight.w700,
    );
    final dateTextStyle = theme.textTheme.titleSmall?.copyWith(
      color: isToday ? KidTokens.white : KidTokens.midnight,
      fontWeight: FontWeight.w800,
    );

    final semantics = tasks.isEmpty
        ? '$weekdayName ${day.day}, no quests'
        : isToday
        ? 'Today, $weekdayName ${day.day}, ${tasks.length} quests'
        : '$weekdayName ${day.day}, ${tasks.length} quests';

    return Semantics(
      label: semantics,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(
          horizontal: 2,
          vertical: KidTokens.space2,
        ),
        decoration: BoxDecoration(
          color: isToday ? KidTokens.midnight : KidTokens.card.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(KidTokens.radiusLg),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(weekday, style: dayTextStyle),
            const SizedBox(height: 2),
            Text('${day.day}', style: dateTextStyle),
            const SizedBox(height: KidTokens.space1),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor ?? KidTokens.card.withValues(alpha: 0),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color? _dotColor() {
    if (tasks.isEmpty) return null;
    if (tasks.every((task) => task.isDone)) return KidTokens.leaf;
    if (tasks.any(QuestTaskStyle.isOverdue)) return KidTokens.coral;
    if (tasks.any((task) => task.isReview)) return KidTokens.marigold;
    return KidTokens.sky;
  }

  static String _weekdayLetter(int weekday) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return letters[weekday - 1];
  }

  static String _weekdayName(int weekday) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[weekday - 1];
  }
}


import 'package:flutter/material.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// The three Quest Board lanes, in display order.
enum QuestLane { active, review, done }

/// Presentation helpers shared by the dashboard widgets.
///
/// Status grouping itself comes from the canonical [Task] getters; this file
/// only maps a task onto Quest Atlas colours, icons, and child-friendly labels.
class QuestTaskStyle {
  QuestTaskStyle._();

  static QuestLane laneOf(Task task) {
    if (task.isReview) return QuestLane.review;
    if (task.isDone) return QuestLane.done;
    return QuestLane.active;
  }

  static bool isOverdue(Task task) {
    final due = task.dueDate?.toLocal();
    if (due == null || !task.isActive) return false;
    return due.isBefore(DateTime.now());
  }

  static bool isRejected(Task task) =>
      task.status.trim().toLowerCase() == 'rejected';

  /// Strong accent used for icons, borders, and stickers.
  static Color accentForTask(Task task) {
    if (isOverdue(task)) return KidTokens.coral;
    switch (laneOf(task)) {
      case QuestLane.active:
        return KidTokens.sky;
      case QuestLane.review:
        return KidTokens.marigold;
      case QuestLane.done:
        return KidTokens.leaf;
    }
  }

  /// Darker accent that stays legible on the soft surface.
  static Color strongAccentForTask(Task task) {
    if (isOverdue(task)) return KidTokens.coral700;
    switch (laneOf(task)) {
      case QuestLane.active:
        return KidTokens.sky700;
      case QuestLane.review:
        return KidTokens.marigold700;
      case QuestLane.done:
        return KidTokens.leaf700;
    }
  }

  /// Soft token surface behind a status mark.
  static Color softSurfaceForTask(Task task) {
    if (isOverdue(task)) return KidTokens.surfaceCoral;
    switch (laneOf(task)) {
      case QuestLane.active:
        return KidTokens.surfaceSky;
      case QuestLane.review:
        return KidTokens.surfaceMarigold;
      case QuestLane.done:
        return KidTokens.surfaceLeaf;
    }
  }

  static Color foregroundOn(Color background) =>
      ThemeData.estimateBrightnessForColor(background) == Brightness.dark
      ? KidTokens.white
      : KidTokens.midnight;

  static Color accentForLane(QuestLane lane) {
    switch (lane) {
      case QuestLane.active:
        return KidTokens.sky;
      case QuestLane.review:
        return KidTokens.marigold;
      case QuestLane.done:
        return KidTokens.leaf;
    }
  }

  static Color softSurfaceForLane(QuestLane lane) {
    switch (lane) {
      case QuestLane.active:
        return KidTokens.surfaceSky;
      case QuestLane.review:
        return KidTokens.surfaceMarigold;
      case QuestLane.done:
        return KidTokens.surfaceLeaf;
    }
  }

  static IconData iconForTask(Task task) {
    if (isOverdue(task)) return Icons.priority_high_rounded;
    if (isRejected(task)) return Icons.edit_note_rounded;
    switch (laneOf(task)) {
      case QuestLane.active:
        return Icons.flag_rounded;
      case QuestLane.review:
        return Icons.hourglass_top_rounded;
      case QuestLane.done:
        return Icons.check_rounded;
    }
  }

  static String statusLabelFor(Task task) {
    if (isOverdue(task)) return QuestBoardCopy.statusOverdue;
    if (isRejected(task)) return QuestBoardCopy.statusNeedsChanges;
    switch (laneOf(task)) {
      case QuestLane.active:
        return QuestBoardCopy.statusActive;
      case QuestLane.review:
        return QuestBoardCopy.statusInReview;
      case QuestLane.done:
        return QuestBoardCopy.statusDone;
    }
  }

  static IconData categoryIconFor(String category) {
    final value = category.toLowerCase();
    if (value.contains('math')) return Icons.calculate_rounded;
    if (value.contains('read') ||
        value.contains('english') ||
        value.contains('book') ||
        value.contains('language')) {
      return Icons.menu_book_rounded;
    }
    if (value.contains('science') || value.contains('stem')) {
      return Icons.science_rounded;
    }
    if (value.contains('art') || value.contains('craft')) {
      return Icons.palette_rounded;
    }
    if (value.contains('music')) return Icons.music_note_rounded;
    if (value.contains('sport') ||
        value.contains('exercise') ||
        value.contains('fitness')) {
      return Icons.directions_run_rounded;
    }
    if (value.contains('chore') ||
        value.contains('home') ||
        value.contains('clean') ||
        value.contains('room')) {
      return Icons.cleaning_services_rounded;
    }
    if (value.contains('school') || value.contains('homework')) {
      return Icons.school_rounded;
    }
    if (value.contains('kind') || value.contains('help')) {
      return Icons.volunteer_activism_rounded;
    }
    return Icons.auto_awesome_rounded;
  }

  static String dueLabelFor(Task task) {
    final due = task.dueDate?.toLocal();
    if (due == null) return QuestBoardCopy.anytime;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    final difference = dueDay.difference(today).inDays;

    if (difference == 0) {
      final time = _timeOfDay(due);
      if (isOverdue(task)) return '${QuestBoardCopy.overdue} · $time';
      return '${QuestBoardCopy.due} $time';
    }
    if (difference == -1) return QuestBoardCopy.wasDueYesterday;
    if (difference == 1) return QuestBoardCopy.dueTomorrow;
    return '${QuestBoardCopy.due} ${due.day} ${_monthShort(due.month)}';
  }

  /// Tasks with a due date belong to that local day. Undated routines belong
  /// to today while actionable, and to the day they were finished once done.
  static bool taskAppearsOnDay(Task task, DateTime day) {
    final due = task.dueDate?.toLocal();
    if (due != null) return _sameDay(due, day);

    if (task.isActive || task.isReview) return _sameDay(day, DateTime.now());

    final finishedAt = (task.approvedAt ?? task.completedAt)?.toLocal();
    return finishedAt != null && _sameDay(finishedAt, day);
  }

  /// Overdue quests first, then earliest due time, then stable title order.
  static int compareForBoard(Task a, Task b) {
    final aOverdue = isOverdue(a);
    final bOverdue = isOverdue(b);
    if (aOverdue != bOverdue) return aOverdue ? -1 : 1;

    final aDue = a.dueDate?.millisecondsSinceEpoch ?? 1 << 62;
    final bDue = b.dueDate?.millisecondsSinceEpoch ?? 1 << 62;
    final dueOrder = aDue.compareTo(bDue);
    if (dueOrder != 0) return dueOrder;
    return a.title.toLowerCase().compareTo(b.title.toLowerCase());
  }

  /// Newest approved/completed first for the Done lane.
  static int compareForDone(Task a, Task b) {
    final aDate = (a.approvedAt ?? a.completedAt)?.millisecondsSinceEpoch ?? 0;
    final bDate = (b.approvedAt ?? b.completedAt)?.millisecondsSinceEpoch ?? 0;
    final dateOrder = bDate.compareTo(aDate);
    if (dateOrder != 0) return dateOrder;
    return compareForBoard(a, b);
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _timeOfDay(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final suffix = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  static String _monthShort(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}

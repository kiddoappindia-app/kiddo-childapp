/// Canonical task status groups shared by every parent/child surface.
///
/// The backend stores the raw statuses below. Product labels are normalized
/// into four buckets so counters never disagree between screens:
///
///   Active / Pending  draft, scheduled, todo, in_progress, rejected
///   Review            completed (child submitted, waiting for approval)
///   Done / Completed  approved (reward granted exactly once)
///   Archived          archived, expired, skipped (excluded from Total)
///
/// `expired` and `skipped` are terminal states the child can no longer act on.
/// They are deliberately grouped with `archived` so they never inflate Total
/// or the Active counter and are hidden from the default "all" list.
///
/// `pending`, `review` and `done` are also accepted from older payloads but
/// are never written back to the API.
class TaskStatusGroups {
  TaskStatusGroups._();

  static const String active = 'active';
  static const String review = 'review';
  static const String done = 'done';
  static const String archived = 'archived';
  static const String all = 'all';

  static const Set<String> activeStatuses = {
    'draft',
    'scheduled',
    'todo',
    'in_progress',
    'rejected',
  };

  static const Set<String> reviewStatuses = {'completed'};
  static const Set<String> doneStatuses = {'approved'};
  static const Set<String> archivedStatuses = {'archived', 'expired', 'skipped'};

  static const List<String> groupOrder = [active, review, done, archived];

  /// Map legacy aliases onto the canonical raw status.
  static String normalize(String? status) {
    final value = (status ?? '').trim().toLowerCase();
    switch (value) {
      case 'pending':
      case 'open':
        return 'todo';
      case 'review':
      case 'awaiting_review':
        return 'completed';
      case 'done':
        return 'approved';
      case 'cancelled':
      case 'canceled':
        return 'archived';
      default:
        return value.isEmpty ? 'todo' : value;
    }
  }

  static String groupOf(String? status) {
    final normalized = normalize(status);
    if (archivedStatuses.contains(normalized)) return archived;
    if (reviewStatuses.contains(normalized)) return review;
    if (doneStatuses.contains(normalized)) return done;
    return active;
  }

  static bool isActive(String? status) =>
      activeStatuses.contains(normalize(status));

  /// Pending is an alias of Active in the product language.
  static bool isPending(String? status) => isActive(status);

  static bool isReview(String? status) =>
      reviewStatuses.contains(normalize(status));

  static bool isDone(String? status) => doneStatuses.contains(normalize(status));

  static bool isArchived(String? status) =>
      archivedStatuses.contains(normalize(status));

  static String labelOf(String? status) {
    switch (normalize(status)) {
      case 'draft':
        return 'Draft';
      case 'scheduled':
        return 'Scheduled';
      case 'todo':
        return 'To Do';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Awaiting Review';
      case 'approved':
        return 'Done';
      case 'rejected':
        return 'Needs Changes';
      case 'expired':
        return 'Expired';
      case 'skipped':
        return 'Skipped';
      case 'archived':
        return 'Archived';
      default:
        return 'Active';
    }
  }
}

/// Canonical counters. Mirrors the backend `countTaskStatuses` helper.
class TaskCounts {
  /// Archived, expired and skipped tasks are excluded from the total.
  final int total;
  final int active;
  final int pending;
  final int awaitingReview;
  final int review;
  final int done;
  final int completed;
  final int rejected;
  final int archived;

  const TaskCounts({
    this.total = 0,
    this.active = 0,
    this.pending = 0,
    this.awaitingReview = 0,
    this.review = 0,
    this.done = 0,
    this.completed = 0,
    this.rejected = 0,
    this.archived = 0,
  });

  static const TaskCounts empty = TaskCounts();

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  /// Parses the canonical counter payload returned by `/tasks/v2/stats`.
  factory TaskCounts.fromJson(Map<String, dynamic> json) {
    return TaskCounts(
      total: _asInt(json['total']),
      active: _asInt(json['active']),
      pending: _asInt(json['pending'] ?? json['active']),
      awaitingReview: _asInt(json['awaitingReview'] ?? json['review']),
      review: _asInt(json['review'] ?? json['awaitingReview']),
      done: _asInt(json['done']),
      completed: _asInt(json['completed'] ?? json['done']),
      rejected: _asInt(json['rejected']),
      archived: _asInt(json['archived']),
    );
  }

  factory TaskCounts.fromStatuses(Iterable<String?> statuses) {
    var total = 0;
    var active = 0;
    var awaitingReview = 0;
    var done = 0;
    var rejected = 0;
    var archived = 0;

    for (final raw in statuses) {
      final status = TaskStatusGroups.normalize(raw);
      if (TaskStatusGroups.isArchived(status)) {
        archived += 1;
        continue;
      }
      total += 1;
      if (status == 'rejected') rejected += 1;
      if (TaskStatusGroups.isActive(status)) {
        active += 1;
      } else if (TaskStatusGroups.isReview(status)) {
        awaitingReview += 1;
      } else if (TaskStatusGroups.isDone(status)) {
        done += 1;
      }
    }

    return TaskCounts(
      total: total,
      active: active,
      pending: active,
      awaitingReview: awaitingReview,
      review: awaitingReview,
      done: done,
      completed: done,
      rejected: rejected,
      archived: archived,
    );
  }

  int countForGroup(String group) {
    switch (group) {
      case TaskStatusGroups.active:
        return active;
      case TaskStatusGroups.review:
        return review;
      case TaskStatusGroups.done:
        return done;
      case TaskStatusGroups.archived:
        return archived;
      default:
        return total;
    }
  }

  bool matchesGroup(String? status, String group) {
    if (group == TaskStatusGroups.all) {
      return !TaskStatusGroups.isArchived(status);
    }
    return TaskStatusGroups.groupOf(status) == group;
  }
}

/// Local calendar-day keys used for date filters.
///
/// The backend interprets `YYYY-MM-DD` in its business timezone
/// (Asia/Kolkata), so callers send a stable key instead of a UTC instant and
/// avoid an off-by-one day around midnight.
class TaskDateKey {
  TaskDateKey._();

  static String of(DateTime date) {
    final local = date.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }

  static DateTime? parse(String? key) {
    if (key == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(key.trim());
    if (match == null) return null;
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final parsed = DateTime(year, month, day);
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }
    return parsed;
  }

  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static String friendly(DateTime date) {
    final now = DateTime.now();
    final today = startOfDay(now);
    final target = startOfDay(date);
    final difference = target.difference(today).inDays;
    if (difference == 0) return 'Today';
    if (difference == -1) return 'Yesterday';
    if (difference == 1) return 'Tomorrow';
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

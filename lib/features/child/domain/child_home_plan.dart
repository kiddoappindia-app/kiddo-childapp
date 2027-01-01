import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/models/user.dart';

/// Splits active quests into a small "today" focus list and the rest of the
/// routine library.
class ChildHomePlan {
  final List<Task> focus;
  final List<Task> extra;

  const ChildHomePlan({required this.focus, required this.extra});

  factory ChildHomePlan.fromActiveTasks(
    List<Task> activeTasks, {
    int limit = 5,
  }) {
    final focus = activeTasks.take(limit).toList(growable: false);
    final extra = activeTasks.skip(limit).toList(growable: false);
    return ChildHomePlan(focus: focus, extra: extra);
  }
}

/// The School tab is only useful when the child is linked to a teacher/class.
bool isSchoolLinked(User? user) {
  if (user == null) return false;
  final teacherId = user.teacherId?.trim() ?? '';
  final classId = user.classId?.trim() ?? '';
  return teacherId.isNotEmpty || classId.isNotEmpty;
}

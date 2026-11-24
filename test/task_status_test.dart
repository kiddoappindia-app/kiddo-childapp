import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/models/task_status.dart';
import 'package:kiddo_shared/models/task_v2.dart';

void main() {
  group('TaskStatusGroups', () {
    test('maps every backend status into the four display buckets', () {
      expect(TaskStatusGroups.groupOf('draft'), TaskStatusGroups.active);
      expect(TaskStatusGroups.groupOf('scheduled'), TaskStatusGroups.active);
      expect(TaskStatusGroups.groupOf('todo'), TaskStatusGroups.active);
      expect(TaskStatusGroups.groupOf('in_progress'), TaskStatusGroups.active);
      expect(TaskStatusGroups.groupOf('rejected'), TaskStatusGroups.active);
      expect(TaskStatusGroups.groupOf('completed'), TaskStatusGroups.review);
      expect(TaskStatusGroups.groupOf('approved'), TaskStatusGroups.done);
      expect(TaskStatusGroups.groupOf('archived'), TaskStatusGroups.archived);
    });

    test('expired and skipped are archived/hidden, never active', () {
      expect(TaskStatusGroups.groupOf('expired'), TaskStatusGroups.archived);
      expect(TaskStatusGroups.groupOf('skipped'), TaskStatusGroups.archived);
      expect(TaskStatusGroups.isArchived('expired'), isTrue);
      expect(TaskStatusGroups.isArchived('skipped'), isTrue);
      expect(TaskStatusGroups.isActive('expired'), isFalse);
      expect(TaskStatusGroups.isActive('skipped'), isFalse);
      expect(TaskStatusGroups.labelOf('expired'), 'Expired');
      expect(TaskStatusGroups.labelOf('skipped'), 'Skipped');
    });

    test('normalizes legacy client aliases without writing them back', () {
      expect(TaskStatusGroups.normalize('pending'), 'todo');
      expect(TaskStatusGroups.normalize('review'), 'completed');
      expect(TaskStatusGroups.normalize('awaiting_review'), 'completed');
      expect(TaskStatusGroups.normalize('done'), 'approved');
      expect(TaskStatusGroups.normalize('cancelled'), 'archived');
      expect(TaskStatusGroups.normalize(''), 'todo');
      expect(TaskStatusGroups.normalize(null), 'todo');
    });

    test('labels are stable and actionable', () {
      expect(TaskStatusGroups.labelOf('completed'), 'Awaiting Review');
      expect(TaskStatusGroups.labelOf('approved'), 'Done');
      expect(TaskStatusGroups.labelOf('rejected'), 'Needs Changes');
    });
  });

  group('TaskCounts', () {
    test('total excludes archived and pending aliases active', () {
      final counts = TaskCounts.fromStatuses([
        'todo',
        'in_progress',
        'completed',
        'completed',
        'approved',
        'rejected',
        'archived',
        'archived',
      ]);

      expect(counts.total, 6);
      expect(counts.active, 3);
      expect(counts.pending, counts.active);
      expect(counts.review, 2);
      expect(counts.awaitingReview, 2);
      expect(counts.done, 1);
      expect(counts.completed, counts.done);
      expect(counts.rejected, 1);
      expect(counts.archived, 2);
    });

    test('expired and skipped count as archived and stay out of total', () {
      final counts = TaskCounts.fromStatuses([
        'todo',
        'completed',
        'approved',
        'expired',
        'skipped',
        'archived',
      ]);

      expect(counts.total, 3);
      expect(counts.active, 1);
      expect(counts.review, 1);
      expect(counts.done, 1);
      expect(counts.archived, 3);
      expect(counts.matchesGroup('expired', TaskStatusGroups.all), isFalse);
      expect(counts.matchesGroup('skipped', TaskStatusGroups.archived), isTrue);
    });

    test('parses server stats payload without field-order assumptions', () {
      final counts = TaskCounts.fromJson({
        'total': 9,
        'active': 4,
        'review': 2,
        'done': 3,
        'rejected': 1,
        'archived': 5,
      });

      expect(counts.total, 9);
      expect(counts.active, 4);
      expect(counts.pending, 4);
      expect(counts.review, 2);
      expect(counts.awaitingReview, 2);
      expect(counts.done, 3);
      expect(counts.completed, 3);
      expect(counts.rejected, 1);
      expect(counts.archived, 5);
    });

    test('group totals add up to total (archived is separate)', () {
      final counts = TaskCounts.fromStatuses([
        'draft',
        'scheduled',
        'todo',
        'in_progress',
        'rejected',
        'completed',
        'approved',
        'archived',
      ]);

      expect(counts.active + counts.review + counts.done, counts.total);
      expect(counts.countForGroup(TaskStatusGroups.archived), 1);
      expect(counts.countForGroup(TaskStatusGroups.all), counts.total);
    });

    test(
      'dashboard and task manager derive identical counts from one list',
      () {
        final statuses = ['todo', 'completed', 'approved', 'archived'];
        final dashboard = TaskCounts.fromStatuses(statuses);
        final taskManager = TaskCounts.fromStatuses(statuses);

        expect(dashboard.total, taskManager.total);
        expect(dashboard.active, taskManager.active);
        expect(dashboard.review, taskManager.review);
        expect(dashboard.done, taskManager.done);
      },
    );

    test('matchesGroup keeps archived out of the all filter', () {
      final counts = TaskCounts.empty;
      expect(counts.matchesGroup('archived', TaskStatusGroups.all), isFalse);
      expect(counts.matchesGroup('todo', TaskStatusGroups.all), isTrue);
      expect(counts.matchesGroup('approved', TaskStatusGroups.done), isTrue);
    });
  });

  group('Task model', () {
    test('exposes canonical buckets from raw payloads', () {
      Task task(String status) => Task.fromJson({
        '_id': 'task-1',
        'title': 'Demo',
        'description': '',
        'category': 'Chores',
        'points': 10,
        'status': status,
      });

      expect(task('todo').isActive, isTrue);
      expect(task('todo').isPending, isTrue);
      expect(task('completed').isReview, isTrue);
      expect(task('completed').isAwaitingReview, isTrue);
      expect(task('completed').isCompleted, isTrue);
      expect(task('completed').isDone, isFalse);
      expect(task('approved').isDone, isTrue);
      expect(task('approved').isApproved, isTrue);
      expect(task('approved').isCompleted, isTrue);
      expect(task('approved').isAwaitingReview, isFalse);
      expect(task('archived').isArchived, isTrue);
      expect(task('expired').isArchived, isTrue);
      expect(task('skipped').isArchived, isTrue);
    });

    test('derives requiresPhoto from the proofRequired array', () {
      final task = Task.fromJson({
        '_id': 'task-photo',
        'title': 'Clean room',
        'description': '',
        'category': 'Chores',
        'points': 10,
        'status': 'todo',
        'proofRequired': ['photo'],
      });

      expect(task.requiresPhoto, isTrue);
      expect(task.proofRequired, ['photo']);
    });

    test('TaskV2 exposes the same requiresPhoto helper', () {
      final task = TaskV2.fromJson({
        '_id': 'task-v2',
        'title': 'Homework',
        'points': 15,
        'basePoints': 15,
        'status': 'todo',
        'proofRequired': ['photo'],
      });

      expect(task.requiresPhoto, isTrue);
      expect(task.isActive, isTrue);
    });
  });

  group('TaskDateKey', () {
    test('round-trips local calendar days', () {
      final date = DateTime(2026, 10, 28, 23, 45);
      final key = TaskDateKey.of(date);
      expect(key, '2026-10-28');
      expect(TaskDateKey.parse(key), DateTime(2026, 10, 28));
    });

    test('rejects impossible or malformed dates', () {
      expect(TaskDateKey.parse('2026-02-30'), isNull);
      expect(TaskDateKey.parse('2026-2-3'), isNull);
      expect(TaskDateKey.parse('not-a-date'), isNull);
      expect(TaskDateKey.parse(null), isNull);
    });

    test('shifting days crosses month and year boundaries', () {
      expect(
        TaskDateKey.of(TaskDateKey.addDays(DateTime(2026, 10, 31), 1)),
        '2026-11-01',
      );
      expect(
        TaskDateKey.of(TaskDateKey.addDays(DateTime(2026, 12, 31), 1)),
        '2027-01-01',
      );
      expect(
        TaskDateKey.of(TaskDateKey.addDays(DateTime(2026, 1, 1), -1)),
        '2025-12-31',
      );
    });

    test('friendly labels use whole-day differences', () {
      final today = TaskDateKey.startOfDay(DateTime.now());
      expect(TaskDateKey.friendly(today), 'Today');
      expect(TaskDateKey.friendly(TaskDateKey.addDays(today, 1)), 'Tomorrow');
      expect(TaskDateKey.friendly(TaskDateKey.addDays(today, -1)), 'Yesterday');
    });
  });
}

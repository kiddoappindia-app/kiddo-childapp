import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kiddo_child/core/utils/photo_proof_capture.dart';
import 'package:kiddo_child/features/child/domain/child_home_plan.dart';
import 'package:kiddo_child/features/child/presentation/widgets/child_stats_strip.dart';
import 'package:kiddo_child/features/child/presentation/widgets/next_quest_hero.dart';
import 'package:kiddo_child/features/child/presentation/widgets/photo_proof_flow.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_friendly_copy.dart';
import 'package:kiddo_child/features/settings/presentation/widgets/child_profile_header.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/models/user.dart';

const String _tinyPngDataUrl =
    'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

Task _task({
  required String id,
  required String title,
  String description = 'A short quest.',
  String category = 'Math',
  String status = 'todo',
  int points = 10,
  bool requiresPhoto = false,
  DateTime? dueDate,
  bool isRecurring = false,
}) {
  return Task(
    id: id,
    title: title,
    description: description,
    category: category,
    points: points,
    status: status,
    requiresPhoto: requiresPhoto,
    dueDate: dueDate,
    isRecurring: isRecurring,
  );
}

Future<void> _pumpPhone(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(360, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  test(
    'home plan keeps five focus quests and moves the rest to more routines',
    () {
      final tasks = List.generate(8, (i) => _task(id: '$i', title: 'Quest $i'));
      final plan = ChildHomePlan.fromActiveTasks(tasks);

      expect(plan.focus.length, 5);
      expect(plan.focus.map((t) => t.id), ['0', '1', '2', '3', '4']);
      expect(plan.extra.length, 3);
      expect(plan.extra.map((t) => t.id), ['5', '6', '7']);

      final fewer = ChildHomePlan.fromActiveTasks(tasks.take(3).toList());
      expect(fewer.focus.length, 3);
      expect(fewer.extra, isEmpty);
    },
  );

  test('school is only linked when teacher or class is set', () {
    User buildUser({String? teacherId, String? classId}) => User(
      id: 'child-1',
      email: 'child@example.com',
      firstName: 'Zara',
      role: 'child',
      teacherId: teacherId,
      classId: classId,
    );

    expect(isSchoolLinked(null), isFalse);
    expect(isSchoolLinked(buildUser()), isFalse);
    expect(isSchoolLinked(buildUser(teacherId: '  ')), isFalse);
    expect(isSchoolLinked(buildUser(classId: 'class-1')), isTrue);
    expect(isSchoolLinked(buildUser(teacherId: 'teacher-1')), isTrue);
  });

  test('friendly copy hides routine template descriptions', () {
    final task = _task(
      id: 'night',
      title: 'Mystery Mission',
      description: 'Routine task for Night',
      category: 'Night',
    );
    final copy = QuestFriendlyCopy.forTask(task);
    expect(copy.title, 'Mystery Mission');
    expect(copy.subtitle, isNot(contains('Routine task')));
    expect(copy.subtitle, 'Wind down for a cozy night.');

    final known = QuestFriendlyCopy.forTask(
      _task(
        id: 'teeth',
        title: 'Brush teeth',
        description: 'Routine task for Night',
      ),
    );
    expect(known.title, 'Brush those pearly whites');
    expect(known.subtitle, 'Two minutes of super sparkle!');

    final custom = QuestFriendlyCopy.forTask(
      _task(
        id: 'custom',
        title: 'Water the plants',
        description: 'Use the blue watering can.',
      ),
    );
    expect(custom.subtitle, 'Use the blue watering can.');
  });

  testWidgets('stats strip shows level, coins and streak compactly', (
    tester,
  ) async {
    await _pumpPhone(
      tester,
      const ChildStatsStrip(
        level: 3,
        xp: 40,
        nextLevelXP: 100,
        coins: 120,
        streak: 6,
      ),
    );

    expect(find.text('Level 3'), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text('Coins'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('Streak'), findsOneWidget);
    expect(find.text('Points'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'next quest hero is playful, photo-first and triggers completion',
    (tester) async {
      var completed = false;
      await _pumpPhone(
        tester,
        NextQuestHero(
          task: _task(
            id: 'photo',
            title: 'Brush teeth',
            description: 'Routine task for Night',
            category: 'Night',
            points: 15,
            requiresPhoto: true,
          ),
          completing: false,
          onComplete: () => completed = true,
        ),
      );

      expect(find.text('Next quest'), findsOneWidget);
      expect(find.text('Brush those pearly whites'), findsOneWidget);
      expect(find.text('Two minutes of super sparkle!'), findsOneWidget);
      expect(find.text('Routine task for Night'), findsNothing);
      expect(find.text('Photo needed'), findsOneWidget);
      expect(find.text('15 pts'), findsOneWidget);
      expect(find.text('Take photo'), findsOneWidget);

      await tester.tap(find.text('Take photo'));
      await tester.pump();
      expect(completed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('next quest hero uses a simple let-go action for plain quests', (
    tester,
  ) async {
    await _pumpPhone(
      tester,
      NextQuestHero(
        task: _task(id: 'read', title: 'Read for 20 mins', category: 'Reading'),
        completing: false,
        onComplete: () {},
      ),
    );

    expect(find.text('Book adventure'), findsOneWidget);
    expect(find.text("Let's go!"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('photo proof flow previews and submits only after Use photo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final calls = <ImageSource>[];
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async {
                  result = await PhotoProofFlow.run(
                    context,
                    picker: (source) async {
                      calls.add(source);
                      return _tinyPngDataUrl;
                    },
                  );
                },
                child: const Text('Start photo'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start photo'));
    await tester.pumpAndSettle();
    expect(find.text('Add a photo'), findsOneWidget);
    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from library'), findsOneWidget);

    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();
    expect(find.text('Looks good?'), findsOneWidget);
    expect(find.text('Retake'), findsOneWidget);
    expect(find.text('Use photo'), findsOneWidget);
    // Nothing submitted before the child confirms.
    expect(result, isNull);

    await tester.tap(find.text('Use photo'));
    await tester.pumpAndSettle();
    expect(result, _tinyPngDataUrl);
    expect(calls, [ImageSource.camera]);
  });

  testWidgets('photo proof flow can retake and switch source', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final calls = <ImageSource>[];
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async {
                  result = await PhotoProofFlow.run(
                    context,
                    picker: (source) async {
                      calls.add(source);
                      return _tinyPngDataUrl;
                    },
                  );
                },
                child: const Text('Start photo'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();
    expect(find.text('Looks good?'), findsOneWidget);

    await tester.tap(find.text('Retake'));
    await tester.pumpAndSettle();
    expect(find.text('Add a photo'), findsOneWidget);

    await tester.tap(find.text('Choose from library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use photo'));
    await tester.pumpAndSettle();

    expect(result, _tinyPngDataUrl);
    expect(calls, [ImageSource.camera, ImageSource.gallery]);
  });

  testWidgets('photo proof flow cancel returns null without submitting', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var pickerCalled = false;
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async {
                  result = await PhotoProofFlow.run(
                    context,
                    picker: (source) async {
                      pickerCalled = true;
                      return _tinyPngDataUrl;
                    },
                  );
                },
                child: const Text('Start photo'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isNull);
    expect(pickerCalled, isFalse);
  });

  testWidgets('photo proof flow explains camera failures', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async {
                  result = await PhotoProofFlow.run(
                    context,
                    picker: (source) async {
                      throw const PhotoProofException('Camera is busy.');
                    },
                  );
                },
                child: const Text('Start photo'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();

    expect(find.text('Add a photo'), findsOneWidget);
    expect(find.text('Camera is busy.'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('photo proof preview buttons return use and retake actions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    PhotoProofPreviewAction? action;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () async {
                  action = await showModalBottomSheet<PhotoProofPreviewAction>(
                    context: context,
                    builder: (_) =>
                        const PhotoProofPreviewSheet(dataUrl: _tinyPngDataUrl),
                  );
                },
                child: const Text('Preview'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text('Retake'), findsOneWidget);
    expect(find.text('Use photo'), findsOneWidget);

    await tester.tap(find.text('Retake'));
    await tester.pumpAndSettle();
    expect(action, PhotoProofPreviewAction.retake);
  });

  testWidgets(
    'child profile header shows plush avatar, coins, streak, badges',
    (tester) async {
      await _pumpPhone(
        tester,
        ChildProfileHeader(
          user: User(
            id: 'child-1',
            email: 'child@example.com',
            firstName: 'Zara',
            role: 'child',
            points: 240,
            streak: 5,
            level: 4,
            xp: 30,
          ),
          coins: 240,
          avatar: const SizedBox(
            key: Key('plush-avatar'),
            width: 80,
            height: 80,
          ),
          onCustomize: () {},
        ),
      );

      expect(find.text('Zara'), findsOneWidget);
      expect(find.byKey(const Key('plush-avatar')), findsOneWidget);
      expect(find.text('Level 4 · Explorer'), findsOneWidget);
      expect(find.text('30 / 100 XP'), findsOneWidget);
      expect(find.text('240'), findsOneWidget);
      expect(find.text('Coins'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('Streak'), findsOneWidget);
      expect(find.text('Badges'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

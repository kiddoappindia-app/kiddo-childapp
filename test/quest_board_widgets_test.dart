import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/child/presentation/widgets/kid_floating_nav.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_card.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_day_strip.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_lane_switcher.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_reward_card.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_route_trail.dart';
import 'package:kiddo_shared/models/reward.dart';
import 'package:kiddo_shared/models/task.dart';

Task _task({
  required String id,
  required String title,
  String category = 'Math',
  String status = 'todo',
  int points = 10,
  DateTime? dueDate,
  bool requiresPhoto = false,
  String? proofUrl,
}) {
  return Task(
    id: id,
    title: title,
    description: 'A short description of the quest.',
    category: category,
    points: points,
    status: status,
    dueDate: dueDate,
    requiresPhoto: requiresPhoto,
    proofUrl: proofUrl,
  );
}

Widget _host(Widget child) {
  return MaterialApp(
    theme: ThemeData(useMaterial3: true),
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

Future<void> _pumpPhone(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(320, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(child));
  await tester.pump();
}

void main() {
  testWidgets('day strip fits a 320 px phone and marks today', (tester) async {
    final now = DateTime.now();
    final tasks = [
      _task(id: 'a', title: 'Read a chapter', dueDate: now),
      _task(id: 'b', title: 'Math practice', status: 'completed', dueDate: now),
    ];

    await _pumpPhone(tester, QuestDayStrip(tasks: tasks, streak: 4));

    expect(find.text('4-day streak'), findsOneWidget);
    expect(find.text('M'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lane switcher shows counts and changes lanes', (tester) async {
    var selected = 0;

    await _pumpPhone(
      tester,
      StatefulBuilder(
        builder: (context, setState) => QuestLaneSwitcher(
          selectedIndex: selected,
          counts: const [3, 2, 7],
          onChanged: (index) => setState(() => selected = index),
        ),
      ),
    );

    expect(find.text('3'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);

    await tester.tap(find.text('Review'));
    await tester.pump();

    final switcher = tester.widget<QuestLaneSwitcher>(
      find.byType(QuestLaneSwitcher),
    );
    expect(switcher.selectedIndex, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('active quest card fits 320 px with proof and long title', (
    tester,
  ) async {
    await _pumpPhone(
      tester,
      QuestCard(
        task: _task(
          id: 'long',
          title: 'Finish the very long fractions worksheet before dinner',
          category: 'Mathematics',
          dueDate: DateTime.now().subtract(const Duration(hours: 1)),
          requiresPhoto: true,
        ),
        completing: false,
        onComplete: () {},
      ),
    );

    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Photo needed'), findsOneWidget);
    expect(find.textContaining('Overdue'), findsOneWidget);
    expect(find.text('Complete'), findsNothing);
    expect(find.text('Active'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'quest card shows one clear action and sending only when working',
    (tester) async {
      await _pumpPhone(
        tester,
        QuestCard(
          task: _task(id: 'plain', title: 'Read for 20 mins'),
          completing: false,
          onComplete: () {},
        ),
      );
      expect(find.text('Book adventure'), findsOneWidget);
      expect(find.text("I did it!"), findsOneWidget);
      expect(find.text('Sending…'), findsNothing);
      expect(find.text('Anytime'), findsNothing);
      expect(find.text('Active'), findsNothing);

      await _pumpPhone(
        tester,
        QuestCard(
          task: _task(id: 'plain', title: 'Read for 20 mins'),
          completing: true,
          onComplete: () {},
        ),
      );
      expect(find.text('Sending…'), findsOneWidget);
    },
  );

  testWidgets(
    'quest card shows recurring badge and hides routine descriptions',
    (tester) async {
      final task = Task(
        id: 'r',
        title: 'Mystery Mission',
        description: 'Routine task for Night',
        category: 'Night',
        points: 15,
        status: 'todo',
        isRecurring: true,
        recurrenceInterval: 'daily',
      );
      await _pumpPhone(
        tester,
        QuestCard(task: task, completing: false, onComplete: () {}),
      );

      expect(find.text('Mystery Mission'), findsOneWidget);
      expect(find.text('Every day'), findsOneWidget);
      expect(find.text('Routine task for Night'), findsNothing);
      expect(find.text('Wind down for a cozy night.'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('review card waits and done card celebrates', (tester) async {
    await _pumpPhone(
      tester,
      Column(
        children: [
          QuestCard(
            task: _task(id: 'r', title: 'Waiting quest', status: 'completed'),
            completing: false,
            onComplete: () {},
          ),
          const SizedBox(height: 12),
          QuestCard(
            task: _task(id: 'd', title: 'Approved quest', status: 'approved'),
            completing: false,
            onComplete: () {},
          ),
        ],
      ),
    );

    expect(find.text('Waiting for a grown-up'), findsOneWidget);
    expect(find.text('+10 points!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('route trail renders without animation at 320 px', (
    tester,
  ) async {
    await _pumpPhone(
      tester,
      QuestRouteTrail(
        todayTasks: [
          _task(id: 'a', title: 'Read', dueDate: DateTime.now()),
          _task(
            id: 'b',
            title: 'Math',
            status: 'completed',
            dueDate: DateTime.now(),
          ),
          _task(
            id: 'c',
            title: 'Art',
            status: 'approved',
            dueDate: DateTime.now(),
          ),
        ],
        animate: false,
      ),
    );

    expect(find.text("Today's route"), findsOneWidget);
    expect(find.text('1/3 cleared'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reward card fits 320 px and disables unaffordable rewards', (
    tester,
  ) async {
    await _pumpPhone(
      tester,
      QuestRewardCard(
        reward: Reward(
          id: 'r1',
          title: 'A very long reward title for the weekend',
          description: 'Something fun after a week of quests.',
          pointsCost: 50,
          unlockedAtStreak: 0,
        ),
        points: 10,
        onRedeem: () {},
      ),
    );

    expect(find.text('Need 40 more'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('app shell bottom navigation fits five items at 320 px', (
    tester,
  ) async {
    await _pumpPhone(
      tester,
      KidFloatingNav(
        currentIndex: 0,
        items: const [
          KidFloatingNavItem(
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard_rounded,
            label: 'Board',
            route: '/child-dashboard',
          ),
          KidFloatingNavItem(
            icon: Icons.school_outlined,
            activeIcon: Icons.school_rounded,
            label: 'School',
            route: '/school',
          ),
          KidFloatingNavItem(
            icon: Icons.sports_esports_outlined,
            activeIcon: Icons.sports_esports_rounded,
            label: 'Games',
            route: '/games',
          ),
          KidFloatingNavItem(
            icon: Icons.shopping_bag_outlined,
            activeIcon: Icons.shopping_bag_rounded,
            label: 'Shop',
            route: '/shop',
          ),
          KidFloatingNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profile',
            route: '/settings',
          ),
        ],
        onTap: (_) {},
      ),
    );

    expect(find.text('Board'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

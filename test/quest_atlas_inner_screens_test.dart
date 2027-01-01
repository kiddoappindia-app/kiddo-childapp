import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/app/app_routes.dart';
import 'package:kiddo_child/features/games/presentation/pages/games_hub_screen.dart';
import 'package:kiddo_child/features/store/presentation/pages/child_store_screen.dart';
import 'package:kiddo_shared/models/store_v2.dart';

void main() {
  testWidgets('games hub exposes the chess entry point at 320 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? openedRoute;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: GamesHubBody(
            points: 120,
            streak: 4,
            onOpen: (route) => openedRoute = route,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Chess'), findsOneWidget);
    expect(find.text('Memory'), findsOneWidget);
    expect(find.text('Math Blitz'), findsOneWidget);
    expect(find.text('Pattern Tap'), findsOneWidget);
    expect(find.text('Online Galaxy'), findsNothing);
    expect(find.text('Your points'), findsNothing);
    expect(AppRoutes.routes.containsKey('/online-games'), isFalse);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Chess'));
    await tester.pump();
    expect(openedRoute, AppRoutes.chess);
  });

  testWidgets('store reward card fits 320 px and redeems', (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var redeemed = false;
    final item = StoreItem(
      id: 'reward-1',
      familyId: 'family-1',
      createdBy: 'parent-1',
      title: 'Choose the weekend movie',
      description: 'A family movie pick.',
      type: 'privilege',
      coinsCost: 40,
      createdAt: DateTime(2026, 10, 30),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: 288,
              height: 210,
              child: StoreItemCard(
                item: item,
                onTap: () {},
                onRedeem: () => redeemed = true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Choose the weekend movie'), findsOneWidget);
    expect(find.text('Redeem'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Redeem'));
    await tester.pump();
    expect(redeemed, isTrue);
  });
}

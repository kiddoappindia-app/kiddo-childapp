import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';
import 'package:kiddo_child/features/avatar/presentation/pages/avatar_studio_screen.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/studio/studio_rail.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/studio/studio_shelf.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/studio/studio_stage.dart';

Widget studioHarness({PlushPose pose = PlushPose.idle}) {
  final look = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());
  return MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: StudioStage(
                look: look,
                name: 'Zara',
                height: 190,
                pose: pose,
                onTapAvatar: () {},
                onChangeBase: () {},
              ),
            ),
            SliverToBoxAdapter(
              child: StudioRail(
                categories: const [AvatarItemCategory.hair],
                selected: AvatarItemCategory.hair,
                counts: const {AvatarItemCategory.hair: 14},
                onSelect: (_) {},
              ),
            ),
            StudioShelfSliver(
              items: AvatarCatalogNew.byCategory(AvatarItemCategory.hair),
              equippedIds: const {'hair_long'},
              ownedIds: const {'hair_long'},
              level: 9,
              onSelect: (_) {},
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('stage, rail and shelf render at 320dp with 1.3x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(studioHarness(pose: PlushPose.wave));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Zara'), findsOneWidget);
    expect(find.text('Worn'), findsOneWidget);
    final avatar = tester.widget<PlushAvatarView>(
      find.byType(PlushAvatarView).first,
    );
    expect(avatar.pose, PlushPose.wave);
  });

  testWidgets('studio body scrolls instead of overflowing on a short screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(studioHarness());
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('shelf explains free, owned, try-on and locked states', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final items = AvatarCatalogNew.byCategory(AvatarItemCategory.hair);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              StudioShelfSliver(
                items: items,
                equippedIds: const {'hair_long'},
                ownedIds: const {'hair_side_pony'},
                level: 1,
                coinBalance: 50,
                onSelect: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    // hair_long is selected but not owned -> try-on.
    expect(find.text('Trying on'), findsOneWidget);
    // hair_short_bob is a free starter item.
    expect(find.text('Free'), findsWidgets);
    // hair_side_pony is owned.
    expect(find.text('Owned'), findsOneWidget);
    // hair_braids is locked until level 3.
    expect(find.text('Level 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wallet banner shows coin balance and earn-coins clarity', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AvatarStudioWalletBanner(coins: 75)),
      ),
    );
    await tester.pump();

    expect(find.text('75 coins'), findsOneWidget);
    expect(
      find.text('Earn coins by completing quests and keeping your streak!'),
      findsOneWidget,
    );
    expect(find.textContaining('Free starter items'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';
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
              ownedIds: const {},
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
}

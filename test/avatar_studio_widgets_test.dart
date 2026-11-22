import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/studio/studio_rail.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/studio/studio_shelf.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/studio/studio_stage.dart';

void main() {
  testWidgets('stage, rail and shelf render at 320dp with 1.3x text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final look = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: Scaffold(
            body: Column(
              children: [
                StudioStage(
                  look: look,
                  name: 'Zara',
                  height: 190,
                  onTapAvatar: () {},
                  onChangeBase: () {},
                ),
                StudioRail(
                  categories: const [AvatarItemCategory.hair],
                  selected: AvatarItemCategory.hair,
                  counts: const {AvatarItemCategory.hair: 14},
                  onSelect: (_) {},
                ),
                Expanded(
                  child: StudioShelf(
                    items: AvatarCatalogNew.byCategory(AvatarItemCategory.hair),
                    equippedIds: const {'hair_long'},
                    ownedIds: const {},
                    level: 9,
                    onSelect: (_) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Zara'), findsOneWidget);
    expect(find.text('Worn'), findsOneWidget);
  });
}

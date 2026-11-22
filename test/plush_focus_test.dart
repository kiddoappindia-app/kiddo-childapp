import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_focus.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_preview.dart';

void main() {
  test('category focus mapping covers every tab', () {
    expect(focusForCategory(AvatarItemCategory.hair), PlushFocus.head);
    expect(focusForCategory(AvatarItemCategory.shirt), PlushFocus.torso);
    expect(focusForCategory(AvatarItemCategory.shoes), PlushFocus.feet);
    expect(focusForCategory(AvatarItemCategory.pet), PlushFocus.pet);
    expect(focusForCategory(AvatarItemCategory.animation), PlushFocus.full);
    for (final c in AvatarItemCategory.values) {
      expect(() => focusForCategory(c), returnsNormally);
    }
  });

  test('a single item is equipped over base defaults', () {
    final hair = AvatarCatalogNew.byAssetId('hair_afro')!;
    final look = equippedFromItem(hair);
    expect(look.hair.name, 'afro');
    expect(look.top.name, 'tee');
    expect(look.shoes.name, 'sneakers');
  });

  test('every catalog item previews without throwing', () {
    for (final item in AvatarCatalogNew.items) {
      final recorder = ui.PictureRecorder();
      PlushPainter(
        look: equippedFromItem(item),
        focus: focusForCategory(item.category),
      ).paint(Canvas(recorder), const Size.square(56));
      recorder.endRecording().dispose();
    }
  });

  testWidgets('item preview mounts at shelf size', (tester) async {
    final item = AvatarCatalogNew.byAssetId('top_superhero')!;
    await tester.pumpWidget(
      MaterialApp(home: Center(child: buildItemPreview(item))),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

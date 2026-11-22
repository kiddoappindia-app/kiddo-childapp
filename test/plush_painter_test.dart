import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_focus.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';

EquippedItems equipOnly(AvatarItem item) {
  final base = EquippedItems();
  switch (item.category.canonical) {
    case AvatarItemCategory.hair:
      return base.copyWith({'hair': item.assetId});
    case AvatarItemCategory.eyes:
      return base.copyWith({'eyes': item.assetId});
    case AvatarItemCategory.eyebrows:
      return base.copyWith({'eyebrows': item.assetId});
    case AvatarItemCategory.mouth:
      return base.copyWith({'mouth': item.assetId});
    case AvatarItemCategory.skin:
      return base.copyWith({'skin': item.assetId});
    case AvatarItemCategory.shirt:
      return base.copyWith({'shirt': item.assetId});
    case AvatarItemCategory.pants:
      return base.copyWith({'pants': item.assetId});
    case AvatarItemCategory.shoes:
      return base.copyWith({'shoes': item.assetId});
    case AvatarItemCategory.hat:
      return base.copyWith({'hat': item.assetId});
    case AvatarItemCategory.glasses:
      return base.copyWith({'glasses': item.assetId});
    case AvatarItemCategory.accessory:
      return base.copyWith({'accessory': item.assetId});
    case AvatarItemCategory.backpack:
      return base.copyWith({'backpack': item.assetId});
    case AvatarItemCategory.pet:
      return base.copyWith({'pet': item.assetId});
    case AvatarItemCategory.animation:
      return base.copyWith({'animation': item.assetId});
    default:
      return base;
  }
}

void main() {
  test('paints every catalog look at three sizes', () {
    for (final item in AvatarCatalogNew.items) {
      final look = PlushLook.resolve(
        BaseAvatars.byId('zara'),
        equipOnly(item),
      );
      for (final size in [32.0, 96.0, 300.0]) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        PlushPainter(
          look: look,
          focus: focusForCategory(item.category),
        ).paint(canvas, Size.square(size));
        final picture = recorder.endRecording();
        expect(picture, isNotNull, reason: '${item.assetId} at $size');
        picture.dispose();
      }
    }
  });

  test('renders visible fabric and skin tones', () async {
    final look = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    PlushPainter(look: look).paint(canvas, const Size.square(300));
    final image = await recorder.endRecording().toImage(300, 300);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final colors = <int>{};
    for (var i = 0; i < bytes!.lengthInBytes; i += 4) {
      colors.add(bytes.getUint32(i));
    }
    expect(colors.length, greaterThan(20));
  });

  testWidgets('plush view mounts and paints', (tester) async {
    final look = PlushLook.resolve(BaseAvatars.byId('leo'), EquippedItems());
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: PlushAvatarView(look: look, size: 200, animate: false),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

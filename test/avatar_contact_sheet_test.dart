import 'dart:io';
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
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_preview.dart';

Future<void> writeSheet(
  String name,
  List<AvatarItem> items, {
  int columns = 6,
  double cell = 128,
}) async {
  final rows = (items.length / columns).ceil();
  final width = columns * cell;
  final height = rows * cell;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width, height),
    Paint()..color = Colors.white,
  );
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    canvas.save();
    canvas.translate((i % columns) * cell, (i ~/ columns) * cell);
    PlushPainter(
      look: equippedFromItem(item),
      focus: focusForCategory(item.category),
      pose: poseForAsset(item.assetId) ?? PlushPose.idle,
    ).paint(canvas, Size.square(cell));
    canvas.restore();
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(width.toInt(), height.toInt());
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final dir = Directory('${Directory.systemTemp.path}/opencode/plush_sheets')
    ..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  // ignore: avoid_print
  print('sheet: ${dir.path}/$name.png');
}

void main() {
  test(
    'contact sheets cover all 94 catalog items',
    () async {
      final heads = [
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.hair),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.eyes),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.eyebrows),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.mouth),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.skin),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.hat),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.glasses),
      ];
      final outfits = [
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.shirt),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.pants),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.shoes),
      ];
      final companions = [
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.pet),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.effect),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.backpack),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.accessory),
        ...AvatarCatalogNew.byCategory(AvatarItemCategory.pose),
      ];
      expect(heads.length + outfits.length + companions.length, 94);
      await writeSheet('heads', heads);
      await writeSheet('outfits', outfits);
      await writeSheet('companions', companions);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets('reduced motion renders a static plush', (tester) async {
    final look = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Center(child: PlushAvatarView(look: look, size: 200)),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });
}

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_focus.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_parts.dart';

Future<Uint8List> render(
  PlushLook look, {
  PlushFocus focus = PlushFocus.full,
}) async {
  final recorder = ui.PictureRecorder();
  PlushPainter(look: look, focus: focus).paint(
    Canvas(recorder),
    const Size.square(180),
  );
  final image = await recorder.endRecording().toImage(180, 180);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return data!.buffer.asUint8List();
}

int signature(Uint8List bytes) {
  var hash = 17;
  for (var i = 0; i < bytes.length; i += 89) {
    hash = (hash * 31 + bytes[i]) & 0x7fffffff;
  }
  return hash;
}

Future<void> expectDistinct<T>(
  List<T> styles,
  Future<Uint8List> Function(T style) build,
) async {
  final seen = <int, T>{};
  for (final style in styles) {
    final bytes = await build(style);
    final sig = signature(bytes);
    expect(
      seen.containsKey(sig),
      isFalse,
      reason: '${seen[sig]} and $style render identically',
    );
    seen[sig] = style;
  }
  expect(seen.length, styles.length);
}

void main() {
  final base = PlushLook.resolve(BaseAvatars.byId('leo'), EquippedItems());

  test('all eight tops render distinct torsos', () async {
    await expectDistinct(
      PlushTopStyle.values,
      (style) => render(
        base.copyWithTop(style),
        focus: PlushFocus.torso,
      ),
    );
  });

  test('all six bottoms render distinct legs', () async {
    await expectDistinct(
      PlushBottomStyle.values,
      (style) => render(
        base.copyWithBottom(style),
        focus: PlushFocus.full,
      ),
    );
  });

  test('all five shoes render distinct feet', () async {
    await expectDistinct(
      PlushShoeStyle.values,
      (style) => render(
        base.copyWithShoes(style),
        focus: PlushFocus.feet,
      ),
    );
  });
}

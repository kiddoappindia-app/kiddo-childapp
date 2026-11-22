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
  PlushPainter(
    look: look,
    focus: focus,
  ).paint(Canvas(recorder), const Size.square(180));
  final image = await recorder.endRecording().toImage(180, 180);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return data!.buffer.asUint8List();
}

int signature(Uint8List bytes) {
  var hash = 17;
  for (var i = 0; i < bytes.length; i += 83) {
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
  final base = PlushLook.resolve(BaseAvatars.byId('ava'), EquippedItems());

  test('all six hats render distinctly', () async {
    await expectDistinct(
      PlushHatStyle.values,
      (style) => render(base.copyWithHat(style), focus: PlushFocus.head),
    );
  });

  test('all four glasses render distinctly', () async {
    await expectDistinct(
      PlushGlassesStyle.values,
      (style) => render(base.copyWithGlasses(style), focus: PlushFocus.head),
    );
  });

  test('all nine accessories render distinctly', () async {
    await expectDistinct(
      PlushAccessoryStyle.values,
      (style) => render(base.copyWithAccessory(style)),
    );
  });

  test('all five back items render distinctly', () async {
    await expectDistinct(
      PlushBackStyle.values,
      (style) => render(base.copyWithBack(style), focus: PlushFocus.torso),
    );
  });

  test('all seven pets render distinctly', () async {
    await expectDistinct(
      PlushPetStyle.values,
      (style) => render(base.copyWithPet(style), focus: PlushFocus.pet),
    );
  });

  test('all four effects render distinctly', () async {
    await expectDistinct(
      PlushEffectStyle.values,
      (style) => render(base.copyWithEffect(style)),
    );
  });
}

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';

Future<Uint8List> render({
  PlushExpression expression = PlushExpression.smile,
  double mouthOpen = 0,
  double blink = 0,
  Offset gaze = Offset.zero,
}) async {
  final look = PlushLook.resolve(BaseAvatars.byId('mia'), EquippedItems());
  final recorder = ui.PictureRecorder();
  PlushPainter(
    look: look,
    expression: expression,
    mouthOpen: mouthOpen,
    blink: blink,
    gaze: gaze,
  ).paint(Canvas(recorder), const Size.square(200));
  final image = await recorder.endRecording().toImage(200, 200);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return data!.buffer.asUint8List();
}

void main() {
  test('gaze shifts the pupils', () async {
    final left = await render(gaze: const Offset(-3, 0));
    final right = await render(gaze: const Offset(3, 0));
    expect(left, isNot(equals(right)));
  });

  test('mouthOpen changes the mouth', () async {
    final closed = await render();
    final speaking = await render(mouthOpen: 1);
    expect(closed, isNot(equals(speaking)));
  });

  test('blink closes the eyes', () async {
    final open = await render();
    final closed = await render(blink: 1);
    expect(open, isNot(equals(closed)));
  });

  test('expressions change the face', () async {
    final joy = await render(expression: PlushExpression.joy);
    final sad = await render(expression: PlushExpression.sad);
    expect(joy, isNot(equals(sad)));
  });
}

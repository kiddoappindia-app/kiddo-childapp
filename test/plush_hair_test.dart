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

Future<Uint8List> renderHair(PlushHairStyle style) async {
  final base = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());
  final recorder = ui.PictureRecorder();
  PlushPainter(
    look: base.copyWithHair(style),
    focus: PlushFocus.head,
  ).paint(Canvas(recorder), const Size.square(220));
  final image = await recorder.endRecording().toImage(220, 220);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return data!.buffer.asUint8List();
}

int signature(Uint8List bytes) {
  var hash = 17;
  for (var i = 0; i < bytes.length; i += 97) {
    hash = (hash * 31 + bytes[i]) & 0x7fffffff;
  }
  return hash;
}

void main() {
  test('all fourteen hair styles render distinct silhouettes', () async {
    final seen = <int, PlushHairStyle>{};
    for (final style in PlushHairStyle.values) {
      final bytes = await renderHair(style);
      final sig = signature(bytes);
      expect(
        seen.containsKey(sig),
        isFalse,
        reason: '${seen[sig]} and $style render identically',
      );
      seen[sig] = style;
    }
    expect(seen.length, PlushHairStyle.values.length);
  });
}

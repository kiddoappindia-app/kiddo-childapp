import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_animation_mapping.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';

Future<Uint8List> capture(GlobalKey key, WidgetTester tester) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await tester.runAsync(boundary.toImage);
  final data = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
  );
  return data!.buffer.asUint8List();
}

void main() {
  test('animation presets map onto the rig behaviour', () {
    expect(poseForAnimation(AvatarAnimation.wave), PlushPose.wave);
    expect(poseForAnimation(AvatarAnimation.celebrate), PlushPose.celebrate);
    expect(poseForAnimation(AvatarAnimation.thinking), PlushPose.think);
    expect(poseForAnimation(AvatarAnimation.sleep), PlushPose.sleep);
    expect(expressionForAnimation(AvatarAnimation.sad), PlushExpression.sad);
    expect(
      expressionForAnimation(AvatarAnimation.sleep),
      PlushExpression.sleepy,
    );
    expect(expressionForAnimation(AvatarAnimation.happy), PlushExpression.joy);
  });

  testWidgets('idle breathing repaints the plush', (tester) async {
    final key = GlobalKey();
    final look = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: PlushAvatarView(look: look, size: 200),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 30));
    final first = await capture(key, tester);
    await tester.pump(const Duration(milliseconds: 1200));
    final second = await capture(key, tester);
    expect(first, isNot(equals(second)));
  });
}

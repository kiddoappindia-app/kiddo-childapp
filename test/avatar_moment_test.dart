import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/avatar_moment.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';

void main() {
  final look = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());

  Widget host(
    AvatarMomentKind kind, {
    int points = 0,
    int? level,
    VoidCallback? onSecondary,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: AvatarMomentView(
          look: look,
          kind: kind,
          title: 'Quest complete!',
          message: 'Nice work.',
          points: points,
          level: level,
          onClose: () {},
          primaryLabel: 'Home',
          secondaryLabel: 'Play again',
          onSecondary: onSecondary,
        ),
      ),
    );
  }

  testWidgets('a win moment celebrates and shows the points', (tester) async {
    await tester.pumpWidget(host(AvatarMomentKind.win, points: 20));
    expect(find.text('Quest complete!'), findsOneWidget);
    expect(find.text('+20 XP'), findsOneWidget);
    final avatar = tester.widget<PlushAvatarView>(find.byType(PlushAvatarView));
    expect(avatar.pose, PlushPose.celebrate);
    expect(avatar.expression, PlushExpression.joy);
  });

  testWidgets('a win moment shows the new level', (tester) async {
    await tester.pumpWidget(host(AvatarMomentKind.win, points: 20, level: 5));
    expect(find.text('+20 XP'), findsOneWidget);
    expect(find.text('LEVEL 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a loss moment comforts without points', (tester) async {
    await tester.pumpWidget(host(AvatarMomentKind.loss));
    expect(find.text('+0 XP'), findsNothing);
    final avatar = tester.widget<PlushAvatarView>(find.byType(PlushAvatarView));
    expect(avatar.expression, PlushExpression.sad);
    expect(avatar.pose, PlushPose.idle);
  });

  testWidgets('the secondary action fires after the moment closes', (
    tester,
  ) async {
    var playedAgain = false;
    await tester.pumpWidget(
      host(AvatarMomentKind.win, onSecondary: () => playedAgain = true),
    );
    await tester.tap(find.text('Play again'));
    await tester.pump();
    expect(playedAgain, isTrue);
  });
}

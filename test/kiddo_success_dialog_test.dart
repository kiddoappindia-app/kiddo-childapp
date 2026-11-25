import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_shared/dialogs/kiddo_success_dialog.dart';
import 'package:kiddo_shared/widgets/motion_button.dart';

/// Reproduces the victory dialog every game (Math Blitz, Memory Match,
/// Pattern Tap) shows after a round completes.
Widget _host() {
  return MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => FilledButton(
          onPressed: () => KidDoSuccessDialog.show(
            context,
            title: 'MATH WHIZ!',
            message: 'Excellent work! You scored 5/5.',
            points: 5,
            level: 4,
            primaryActionLabel: 'DONE',
            onPrimaryAction: () => Navigator.pop(context),
          ),
          child: const Text('finish'),
        ),
      ),
    ),
  );
}

Future<void> _showDialog(WidgetTester tester) async {
  await tester.pumpWidget(_host());
  await tester.tap(find.text('finish'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('victory dialog renders without an exception', (tester) async {
    await _showDialog(tester);

    expect(find.text('MATH WHIZ!'), findsOneWidget);
    expect(find.text('+5 POINTS'), findsOneWidget);
    expect(find.text('LEVEL 4'), findsOneWidget);
    expect(find.text('DONE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('victory dialog fits a small phone without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _showDialog(tester);

    expect(find.text('MATH WHIZ!'), findsOneWidget);
    expect(find.text('+5 POINTS'), findsOneWidget);
    expect(find.text('LEVEL 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loss dialog renders without an exception', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () => KidDoSuccessDialog.show(
                context,
                title: 'KEEP GOING!',
                message: 'You got 1/5 correct. Keep practicing to earn more points!',
                points: 0,
                isLoss: true,
                primaryActionLabel: 'DONE',
                onPrimaryAction: () => Navigator.pop(context),
              ),
              child: const Text('finish'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('finish'));
    await tester.pumpAndSettle();

    expect(find.text('KEEP GOING!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('primary button keeps the intended dialog style', (tester) async {
    await _showDialog(tester);

    final button = find.byType(MotionButton);
    expect(button, findsOneWidget);

    final container = tester.widget<AnimatedContainer>(
      find.descendant(of: button, matching: find.byType(AnimatedContainer)),
    );
    final decoration = container.decoration! as BoxDecoration;

    // The dialog asks for a marigold button; the theme primary (dark navy)
    // must not replace it.
    expect(decoration.color, const Color(0xFFF3C44C));
  });

  testWidgets('primary button taps call onPrimaryAction', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () => KidDoSuccessDialog.show(
                context,
                title: 'MATH WHIZ!',
                message: 'Great job!',
                points: 5,
                primaryActionLabel: 'DONE',
                onPrimaryAction: () => tapped = true,
              ),
              child: const Text('finish'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('finish'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('DONE'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue, reason: 'victory button must fire its callback');
    expect(tester.takeException(), isNull);
  });
}

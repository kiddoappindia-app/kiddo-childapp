import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/splash/presentation/pages/splash_screen.dart';

void main() {
  test('the splash video ships inside a declared asset directory', () {
    final video = File(SplashScreen.videoAsset);
    expect(
      video.existsSync(),
      isTrue,
      reason: '${SplashScreen.videoAsset} is missing from the bundle',
    );
    expect(video.lengthSync(), greaterThan(0));

    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      pubspec,
      contains('assets/animations/'),
      reason: 'the video directory must stay listed under flutter.assets',
    );
  });
}

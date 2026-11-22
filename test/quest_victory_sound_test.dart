import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/core/audio/victory_sound.dart';

void main() {
  test('the quest victory cue is a bundled WAV chime', () {
    final file = File(VictorySound.asset);
    expect(file.existsSync(), isTrue, reason: 'missing ${VictorySound.asset}');

    final bytes = file.readAsBytesSync();
    expect(bytes.length, greaterThan(100000));
    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');

    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(
      pubspec,
      contains('assets/audio/'),
      reason: 'the victory cue must stay listed under flutter.assets',
    );
  });
}

import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

/// Plays the short Quest Atlas victory chime.
///
/// This is a normal rising chime, deliberately not a spoken voice cue. Audio is
/// initialized lazily on the first completed quest and any failure is non-fatal
/// so a sound problem can never block the quest flow.
class VictorySound {
  VictorySound._();

  static const String asset = 'assets/audio/quest_victory.wav';
  static Future<void>? _loading;
  static AudioSource? _source;

  static Future<void> play() async {
    try {
      if (_source == null) {
        _loading ??= _load();
        await _loading;
      }
      final source = _source;
      if (source != null) {
        SoLoud.instance.play(source, volume: 0.85);
      }
    } catch (error) {
      // Allow a later quest to retry after a transient audio failure.
      _loading = null;
      _source = null;
      debugPrint('[VictorySound] $error');
    }
  }

  static Future<void> _load() async {
    final soloud = SoLoud.instance;
    if (!soloud.isInitialized) {
      await soloud.init();
    }
    _source = await soloud.loadAsset(asset);
  }
}

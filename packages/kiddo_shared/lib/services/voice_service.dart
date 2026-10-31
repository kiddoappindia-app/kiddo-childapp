import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  static final FlutterTts _tts = FlutterTts();
  static bool _initialized = false;

  static Future<void> _init() async {
    if (_initialized) return;
    await _tts.setLanguage("en-US");
    // Make the voice much higher and playful (like a small robot or animal sidekick)
    await _tts.setPitch(1.8); 
    await _tts.setSpeechRate(0.45); // Slightly slower for clarity and softness
    await _tts.setVolume(0.85); // Not too loud to avoid startling
    _initialized = true;
  }

  static Future<void> speak(String text) async {
    await _init();
    await _tts.speak(text);
  }

  static Future<void> announceTask(String taskTitle) async {
    final phrases = [
      "Hooray! It's time to $taskTitle!",
      "Yippee! Our next mission is $taskTitle. Let's do it together!",
      "Guess what? It's time for $taskTitle! You're going to be great!",
    ];
    final randomPhrase = (phrases..shuffle()).first;
    await speak(randomPhrase);
  }

  static Future<void> cheerSuccess() async {
    final phrases = [
      "Yay! You did it! You're so fast!",
      "Wowee! Mission accomplished! You're a total superstar!",
      "Hooray! Look at those points go up! You're amazing!",
      "Ding ding ding! You finished it! Great work, explorer!",
    ];
    final randomPhrase = (phrases..shuffle()).first;
    await speak(randomPhrase);
  }
}

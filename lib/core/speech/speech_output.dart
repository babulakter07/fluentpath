import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads English aloud with the device's text-to-speech service.
abstract interface class SpeechOutput {
  /// Returns false when the device cannot speak English, for example when no
  /// TTS engine or offline voice is installed.
  Future<bool> speak(String text, {bool slow = false});

  Future<void> stop();
}

class DeviceSpeechOutput implements SpeechOutput {
  DeviceSpeechOutput([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  static const String language = 'en-US';

  /// flutter_tts treats 0.5 as normal speed on Android.
  static const double normalRate = 0.5;
  static const double slowRate = 0.3;

  final FlutterTts _tts;

  @override
  Future<bool> speak(String text, {bool slow = false}) async {
    try {
      if (await _tts.isLanguageAvailable(language) != true) return false;
      await _tts.stop();
      await _tts.setLanguage(language);
      await _tts.setSpeechRate(slow ? slowRate : normalRate);
      return await _tts.speak(text) == 1;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Exception {
      // Nothing to stop if the service is unavailable.
    }
  }
}

final speechOutputProvider = Provider<SpeechOutput>((ref) {
  final output = DeviceSpeechOutput();
  ref.onDispose(output.stop);
  return output;
});

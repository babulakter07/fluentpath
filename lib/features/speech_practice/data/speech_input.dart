import 'package:speech_to_text/speech_to_text.dart';

/// Turns speech into text with the device's recognition service.
abstract interface class SpeechInput {
  /// Asks for microphone permission if needed. False when permission is denied
  /// or the device has no speech recognition service.
  Future<bool> prepare();

  /// [onText] receives the transcript so far; [onDone] is called once when
  /// listening ends for any reason.
  Future<void> listen({
    required void Function(String text) onText,
    required void Function() onDone,
  });

  Future<void> stop();

  Future<void> cancel();
}

class DeviceSpeechInput implements SpeechInput {
  final SpeechToText _speech = SpeechToText();
  void Function()? _onDone;

  void _finish() {
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  Future<bool> prepare() async {
    try {
      return await _speech.initialize(
        onStatus: (status) {
          if (status == SpeechToText.doneStatus) _finish();
        },
        onError: (_) => _finish(),
      );
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> listen({
    required void Function(String text) onText,
    required void Function() onDone,
  }) async {
    _onDone = onDone;
    try {
      await _speech.listen(
        onResult: (result) => onText(result.recognizedWords),
        listenOptions: SpeechListenOptions(
          localeId: 'en_US',
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 4),
          partialResults: true,
          cancelOnError: true,
        ),
      );
    } on Exception {
      _finish();
    }
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() async {
    _onDone = null;
    await _speech.cancel();
  }
}

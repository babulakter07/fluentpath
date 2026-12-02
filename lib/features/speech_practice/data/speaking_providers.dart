import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/features/speech_practice/data/drift_speaking_repository.dart';
import 'package:fluentpath/features/speech_practice/data/speech_input.dart';
import 'package:fluentpath/features/speech_practice/data/voice_recorder.dart';
import 'package:fluentpath/features/speech_practice/domain/speaking_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final speakingRepositoryProvider = Provider<SpeakingRepository>(
  (ref) => DriftSpeakingRepository(ref.watch(appDatabaseProvider)),
);

final speechInputProvider = Provider<SpeechInput>((ref) {
  final input = DeviceSpeechInput();
  ref.onDispose(input.cancel);
  return input;
});

final voiceRecorderProvider = Provider<VoiceRecorder>((ref) {
  final recorder = DeviceVoiceRecorder();
  ref.onDispose(recorder.dispose);
  return recorder;
});

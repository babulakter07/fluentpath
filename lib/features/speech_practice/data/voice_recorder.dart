import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Records the learner so they can hear themselves. There is only ever one
/// temporary recording; it is never stored in history or backups.
abstract interface class VoiceRecorder {
  /// Asks for microphone permission. False if it was refused or recording is
  /// not possible.
  Future<bool> start();

  /// False if nothing was recorded.
  Future<bool> stop();

  Future<void> play();

  /// Deletes the recording.
  Future<void> discard();
}

class DeviceVoiceRecorder implements VoiceRecorder {
  AudioRecorder? _recorder;
  AudioPlayer? _player;
  String? _path;

  @override
  Future<bool> start() async {
    try {
      final recorder = _recorder ??= AudioRecorder();
      if (!await recorder.hasPermission()) return false;
      await _player?.stop();
      final directory = await getTemporaryDirectory();
      final path = p.join(directory.path, 'practice-recording.m4a');
      await recorder.start(const RecordConfig(), path: path);
      _path = path;
      return true;
    } on Exception {
      return false;
    }
  }

  @override
  Future<bool> stop() async {
    try {
      return await _recorder?.stop() != null;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> play() async {
    final path = _path;
    if (path == null) return;
    try {
      final player = _player ??= AudioPlayer();
      await player.setFilePath(path);
      await player.seek(Duration.zero);
      await player.play();
    } on Exception {
      // Nothing playable; the learner can record again.
    }
  }

  @override
  Future<void> discard() async {
    try {
      await _recorder?.cancel();
      await _player?.stop();
      final path = _path;
      _path = null;
      if (path != null) {
        final file = File(path);
        if (file.existsSync()) await file.delete();
      }
    } on Exception {
      // The file is in the temporary directory, which Android may clear.
    }
  }

  Future<void> dispose() async {
    await discard();
    await _recorder?.dispose();
    await _player?.dispose();
  }
}

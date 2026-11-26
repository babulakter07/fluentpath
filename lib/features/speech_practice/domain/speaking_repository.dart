import 'package:fluentpath/features/speech_practice/domain/transcript_comparison.dart';

enum SpeakingMode { speaking, shadowing }

class SpeakingHistoryItem {
  const SpeakingHistoryItem({
    required this.expectedText,
    required this.transcript,
    required this.matched,
    required this.expected,
    required this.createdAt,
  });

  final String expectedText;
  final String transcript;
  final int matched;
  final int expected;
  final DateTime createdAt;
}

abstract interface class SpeakingRepository {
  /// Stores text only; no audio is recorded or kept.
  Future<void> saveAttempt(
    int profileId, {
    required SpeakingMode mode,
    required String expectedText,
    required String transcript,
    required TranscriptComparison comparison,
    required Duration duration,
  });

  /// Newest first.
  Future<List<SpeakingHistoryItem>> history(int profileId, {int limit = 20});
}

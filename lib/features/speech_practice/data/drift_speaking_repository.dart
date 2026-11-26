import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/speech_practice/domain/speaking_repository.dart';
import 'package:fluentpath/features/speech_practice/domain/transcript_comparison.dart';

class DriftSpeakingRepository implements SpeakingRepository {
  DriftSpeakingRepository(this._db, {this._clock = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<void> saveAttempt(
    int profileId, {
    required SpeakingMode mode,
    required String expectedText,
    required String transcript,
    required TranscriptComparison comparison,
    required Duration duration,
  }) {
    final now = _clock().toUtc();
    return _db.transaction(() async {
      final sessionId = await _db
          .into(_db.speakingSessions)
          .insert(
            SpeakingSessionsCompanion.insert(
              profileId: profileId,
              mode: mode.name,
              startedAt: now.subtract(duration),
              durationSeconds: Value(duration.inSeconds),
            ),
          );
      final attemptId = await _db
          .into(_db.speakingAttempts)
          .insert(
            SpeakingAttemptsCompanion.insert(
              sessionId: sessionId,
              expectedText: expectedText,
              transcript: Value(transcript),
              createdAt: now,
            ),
          );
      await _db
          .into(_db.pronunciationResults)
          .insert(
            PronunciationResultsCompanion.insert(
              attemptId: attemptId,
              method: 'transcriptWordMatch',
              matchedWords: comparison.matched,
              expectedWords: comparison.expected,
            ),
          );
    });
  }

  @override
  Future<List<SpeakingHistoryItem>> history(
    int profileId, {
    int limit = 20,
  }) async {
    final query =
        _db.select(_db.speakingAttempts).join([
            innerJoin(
              _db.speakingSessions,
              _db.speakingSessions.id.equalsExp(_db.speakingAttempts.sessionId),
            ),
            innerJoin(
              _db.pronunciationResults,
              _db.pronunciationResults.attemptId.equalsExp(
                _db.speakingAttempts.id,
              ),
            ),
          ])
          ..where(_db.speakingSessions.profileId.equals(profileId))
          ..orderBy([OrderingTerm.desc(_db.speakingAttempts.id)])
          ..limit(limit);
    return [
      for (final row in await query.get())
        SpeakingHistoryItem(
          expectedText: row.readTable(_db.speakingAttempts).expectedText,
          transcript: row.readTable(_db.speakingAttempts).transcript ?? '',
          matched: row.readTable(_db.pronunciationResults).matchedWords,
          expected: row.readTable(_db.pronunciationResults).expectedWords,
          createdAt: row.readTable(_db.speakingAttempts).createdAt.toUtc(),
        ),
    ];
  }
}

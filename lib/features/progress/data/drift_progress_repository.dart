import 'dart:math';

import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';

class DriftProgressRepository implements ProgressRepository {
  DriftProgressRepository(this._db, {this._clock = DateTime.now});

  static const int maxAnswerLength = 2000;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<void> startLesson(int profileId, String lessonId) async {
    final now = _clock().toUtc();
    await _db
        .into(_db.userLessonProgress)
        .insert(
          UserLessonProgressCompanion.insert(
            profileId: profileId,
            lessonId: lessonId,
            status: LessonStatus.inProgress.name,
            startedAt: now,
            updatedAt: now,
          ),
          onConflict: DoNothing(),
        );
  }

  @override
  Future<void> completeLesson(
    int profileId,
    String lessonId, {
    required int scorePercent,
  }) {
    RangeError.checkValueInInterval(scorePercent, 0, 100, 'scorePercent');
    return _db.transaction(() async {
      await startLesson(profileId, lessonId);
      Expression<bool> matches($UserLessonProgressTable row) =>
          row.profileId.equals(profileId) & row.lessonId.equals(lessonId);
      final current = await (_db.select(
        _db.userLessonProgress,
      )..where(matches)).getSingle();
      final now = _clock().toUtc();
      await (_db.update(_db.userLessonProgress)..where(matches)).write(
        UserLessonProgressCompanion(
          status: Value(LessonStatus.completed.name),
          bestScorePercent: Value(
            max(scorePercent, current.bestScorePercent ?? 0),
          ),
          completedAt: Value(current.completedAt ?? now),
          updatedAt: Value(now),
        ),
      );
    });
  }

  @override
  Future<List<LessonProgress>> lessonProgress(int profileId) async {
    final rows =
        await (_db.select(_db.userLessonProgress)
              ..where((row) => row.profileId.equals(profileId))
              ..orderBy([(row) => OrderingTerm.asc(row.lessonId)]))
            .get();
    return [
      for (final row in rows)
        LessonProgress(
          lessonId: row.lessonId,
          status: LessonStatus.values.byName(row.status),
          bestScorePercent: row.bestScorePercent,
          startedAt: row.startedAt.toUtc(),
          completedAt: row.completedAt?.toUtc(),
        ),
    ];
  }

  @override
  Future<void> saveAnswer(
    int profileId, {
    required String exerciseId,
    required String answer,
    required bool isCorrect,
  }) async {
    if (answer.length > maxAnswerLength) {
      throw ArgumentError.value(answer.length, 'answer', 'is too long');
    }
    await _db
        .into(_db.userAnswers)
        .insert(
          UserAnswersCompanion.insert(
            profileId: profileId,
            exerciseId: exerciseId,
            answer: answer,
            isCorrect: isCorrect,
            answeredAt: _clock().toUtc(),
          ),
        );
  }

  @override
  Future<List<AnswerRecord>> recentAnswers(
    int profileId, {
    int limit = 50,
  }) async {
    final rows =
        await (_db.select(_db.userAnswers)
              ..where((row) => row.profileId.equals(profileId))
              ..orderBy([
                (row) => OrderingTerm.desc(row.answeredAt),
                (row) => OrderingTerm.desc(row.id),
              ])
              ..limit(limit.clamp(1, 500)))
            .get();
    return [
      for (final row in rows)
        AnswerRecord(
          exerciseId: row.exerciseId,
          answer: row.answer,
          isCorrect: row.isCorrect,
          answeredAt: row.answeredAt.toUtc(),
        ),
    ];
  }
}

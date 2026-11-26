import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/mistakes/domain/mistake_repository.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';

class DriftMistakeRepository implements MistakeRepository {
  DriftMistakeRepository(
    this._db,
    this._progress, {
    this._clock = DateTime.now,
  });

  final AppDatabase _db;
  final ProgressRepository _progress;
  final DateTime Function() _clock;

  static const int daysNeededToResolve = 2;

  @override
  Future<bool> recordOutcome(
    int profileId, {
    required String lessonId,
    required String exerciseId,
    required String answer,
    required String correctAnswer,
    required String category,
    required String explanation,
    required bool isCorrect,
  }) {
    return _db.transaction(() async {
      final now = _clock().toUtc();
      await _progress.saveAnswer(
        profileId,
        exerciseId: exerciseId,
        answer: answer,
        isCorrect: isCorrect,
      );
      final existing =
          await (_db.select(_db.mistakeNotebook)..where(
                (row) =>
                    row.profileId.equals(profileId) &
                    row.exerciseId.equals(exerciseId),
              ))
              .getSingleOrNull();

      if (!isCorrect) {
        if (existing == null) {
          await _db
              .into(_db.mistakeNotebook)
              .insert(
                MistakeNotebookCompanion.insert(
                  profileId: profileId,
                  lessonId: Value(lessonId),
                  exerciseId: Value(exerciseId),
                  originalAnswer: answer,
                  correctAnswer: correctAnswer,
                  category: category,
                  explanation: explanation,
                  firstMadeAt: now,
                  lastMadeAt: now,
                ),
              );
        } else {
          await _update(
            existing.id,
            MistakeNotebookCompanion(
              originalAnswer: Value(answer),
              correctAnswer: Value(correctAnswer),
              explanation: Value(explanation),
              occurrences: Value(existing.occurrences + 1),
              lastMadeAt: Value(now),
              resolvedAt: const Value(null),
            ),
          );
        }
        return false;
      }

      if (existing == null || existing.resolvedAt != null) return false;
      final since =
          await (_db.select(_db.userAnswers)..where(
                (row) =>
                    row.profileId.equals(profileId) &
                    row.exerciseId.equals(exerciseId) &
                    row.isCorrect &
                    row.answeredAt.isBiggerThanValue(existing.lastMadeAt),
              ))
              .get();
      final days = {for (final row in since) localDateKey(row.answeredAt)};
      if (days.length < daysNeededToResolve) return false;
      await _update(
        existing.id,
        MistakeNotebookCompanion(resolvedAt: Value(now)),
      );
      return true;
    });
  }

  Future<void> _update(int id, MistakeNotebookCompanion changes) async {
    await (_db.update(
      _db.mistakeNotebook,
    )..where((row) => row.id.equals(id))).write(changes);
  }

  @override
  Future<List<Mistake>> open(int profileId) async {
    final rows =
        await (_db.select(_db.mistakeNotebook)
              ..where(
                (row) =>
                    row.profileId.equals(profileId) & row.resolvedAt.isNull(),
              )
              ..orderBy([
                (row) => OrderingTerm.desc(row.occurrences),
                (row) => OrderingTerm.desc(row.lastMadeAt),
              ]))
            .get();
    return [
      for (final row in rows)
        Mistake(
          id: row.id,
          exerciseId: row.exerciseId,
          lessonId: row.lessonId,
          originalAnswer: row.originalAnswer,
          correctAnswer: row.correctAnswer,
          category: row.category,
          occurrences: row.occurrences,
          lastMadeAt: row.lastMadeAt.toUtc(),
          resolvedAt: row.resolvedAt?.toUtc(),
        ),
    ];
  }

  @override
  Future<int> resolvedCount(int profileId) async {
    final rows =
        await (_db.select(_db.mistakeNotebook)..where(
              (row) =>
                  row.profileId.equals(profileId) & row.resolvedAt.isNotNull(),
            ))
            .get();
    return rows.length;
  }
}

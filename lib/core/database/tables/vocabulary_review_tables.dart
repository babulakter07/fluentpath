/// Per-learner vocabulary state and spaced repetition. The columns follow the
/// FSRS memory model; the scheduler itself is Phase 4.
library;

import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/tables/content_tables.dart';
import 'package:fluentpath/core/database/tables/profile_tables.dart';

@DataClassName('UserVocabularyRow')
@TableIndex(name: 'idx_user_vocabulary_word', columns: {#vocabularyId})
class UserVocabulary extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get vocabularyId => text().references(Vocabulary, #id)();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// The learner's own notebook entry for this word.
  TextColumn get note => text().nullable()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {profileId, vocabularyId},
  ];
}

@DataClassName('VocabularyReviewScheduleRow')
@TableIndex(name: 'idx_review_schedule_due', columns: {#dueAt})
class VocabularyReviewSchedule extends Table {
  IntColumn get userVocabularyId =>
      integer().references(UserVocabulary, #id, onDelete: KeyAction.cascade)();
  TextColumn get state => text()();

  /// Null until the first review.
  RealColumn get stability => real().nullable()();
  RealColumn get difficulty => real().nullable()();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  IntColumn get lapses => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  DateTimeColumn get dueAt => dateTime()();

  /// FSRS learning or relearning step. Declared last: added in schema v3.
  IntColumn get step => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {userVocabularyId};

  @override
  List<String> get customConstraints => [
    "CHECK (state IN ('new','learning','review','relearning'))",
    'CHECK (stability > 0)',
    'CHECK (difficulty BETWEEN 1 AND 10)',
    'CHECK (repetitions >= 0 AND lapses >= 0)',
  ];
}

/// Append-only. Kept so schedules can be recalculated or optimized later.
@DataClassName('VocabularyReviewHistoryRow')
@TableIndex(
  name: 'idx_review_history_word_time',
  columns: {#userVocabularyId, #reviewedAt},
)
class VocabularyReviewHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userVocabularyId =>
      integer().references(UserVocabulary, #id, onDelete: KeyAction.cascade)();

  /// 1 again, 2 hard, 3 good, 4 easy.
  IntColumn get rating => integer()();
  DateTimeColumn get reviewedAt => dateTime()();
  RealColumn get stabilityAfter => real()();
  RealColumn get difficultyAfter => real()();
  DateTimeColumn get dueAtAfter => dateTime()();

  @override
  List<String> get customConstraints => ['CHECK (rating BETWEEN 1 AND 4)'];
}

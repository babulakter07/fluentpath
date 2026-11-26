/// Speaking, writing, mistakes and conversation practice. Features that use
/// these arrive in Phases 4 to 6.
library;

import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/tables/content_tables.dart';
import 'package:fluentpath/core/database/tables/profile_tables.dart';

@DataClassName('ConversationScenarioRow')
class ConversationScenarios extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get levelCode => text().references(LearningLevels, #code)();
  TextColumn get category => text()();
  TextColumn get titleEn => text()();
  TextColumn get titleBn => text()();
  TextColumn get promptEn => text()();
  BoolColumn get isRetired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SpeakingSessionRow')
@TableIndex(
  name: 'idx_speaking_sessions_profile',
  columns: {#profileId, #startedAt},
)
class SpeakingSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get scenarioId =>
      text().nullable().references(ConversationScenarios, #id)();
  TextColumn get mode => text()();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get durationSeconds => integer().withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => [
    "CHECK (mode IN ('speaking','shadowing','conversation'))",
    'CHECK (duration_seconds >= 0)',
  ];
}

@DataClassName('SpeakingAttemptRow')
@TableIndex(name: 'idx_speaking_attempts_session', columns: {#sessionId})
class SpeakingAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(
    SpeakingSessions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get expectedText => text()();
  TextColumn get transcript => text().nullable()();

  /// Null when no recording was kept or the learner deleted it.
  TextColumn get recordingPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('PronunciationResultRow')
@TableIndex(name: 'idx_pronunciation_results_attempt', columns: {#attemptId})
class PronunciationResults extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get attemptId => integer().references(
    SpeakingAttempts,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Names what produced the result, so a word-match score from speech to text
  /// is never presented as phoneme-level pronunciation assessment.
  TextColumn get method => text()();
  IntColumn get matchedWords => integer()();
  IntColumn get expectedWords => integer()();

  @override
  List<String> get customConstraints => [
    "CHECK (method IN ('transcriptWordMatch'))",
    'CHECK (matched_words >= 0 AND matched_words <= expected_words)',
  ];
}

@DataClassName('WritingSubmissionRow')
@TableIndex(
  name: 'idx_writing_submissions_profile',
  columns: {#profileId, #createdAt},
)
class WritingSubmissions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('sentence','paragraph','story','email','professional'))",
  ];
}

@DataClassName('WritingCorrectionRow')
@TableIndex(
  name: 'idx_writing_corrections_submission',
  columns: {#submissionId},
)
class WritingCorrections extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get submissionId => integer().references(
    WritingSubmissions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get startOffset => integer()();
  IntColumn get endOffset => integer()();
  TextColumn get suggestion => text()();
  TextColumn get explanation => text()();

  /// Which checker produced the suggestion.
  TextColumn get source => text()();

  @override
  List<String> get customConstraints => [
    'CHECK (start_offset >= 0 AND end_offset >= start_offset)',
  ];
}

@DataClassName('MistakeRow')
@TableIndex(
  name: 'idx_mistakes_profile_resolved',
  columns: {#profileId, #resolvedAt},
)
@TableIndex(name: 'idx_mistakes_lesson', columns: {#lessonId})
@TableIndex(name: 'idx_mistakes_exercise', columns: {#exerciseId})
class MistakeNotebook extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get lessonId => text().nullable().references(Lessons, #id)();
  TextColumn get exerciseId => text().nullable().references(Exercises, #id)();
  TextColumn get originalAnswer => text()();
  TextColumn get correctAnswer => text()();
  TextColumn get category => text()();
  TextColumn get explanation => text()();
  IntColumn get occurrences => integer().withDefault(const Constant(1))();
  DateTimeColumn get firstMadeAt => dateTime()();
  DateTimeColumn get lastMadeAt => dateTime()();

  /// Null while unresolved.
  DateTimeColumn get resolvedAt => dateTime().nullable()();

  @override
  List<String> get customConstraints => ['CHECK (occurrences >= 1)'];
}

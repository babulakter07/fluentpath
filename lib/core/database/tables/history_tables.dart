/// Learning history. References to content never cascade: content is retired,
/// not deleted.
///
/// Columns named `localDate` hold the learner's calendar day as `YYYY-MM-DD`.
/// They are deliberately not UTC instants: streaks and daily goals follow the
/// day as the learner experienced it.
library;

import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/tables/content_tables.dart';
import 'package:fluentpath/core/database/tables/profile_tables.dart';

@DataClassName('UserLessonProgressRow')
@TableIndex(name: 'idx_lesson_progress_lesson', columns: {#lessonId})
class UserLessonProgress extends Table {
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get lessonId => text().references(Lessons, #id)();
  TextColumn get status => text()();
  IntColumn get bestScorePercent => integer().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, lessonId};

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('inProgress','completed'))",
    'CHECK (best_score_percent BETWEEN 0 AND 100)',
    "CHECK ((status = 'completed') = (completed_at IS NOT NULL))",
  ];
}

@DataClassName('LearningSessionRow')
@TableIndex(
  name: 'idx_learning_sessions_profile',
  columns: {#profileId, #startedAt},
)
class LearningSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get activity => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  IntColumn get activeSeconds => integer().withDefault(const Constant(0))();
  TextColumn get localDate => text()();

  @override
  List<String> get customConstraints => [
    'CHECK (active_seconds >= 0)',
    "CHECK (local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
  ];
}

@DataClassName('UserAnswerRow')
@TableIndex(
  name: 'idx_user_answers_profile_time',
  columns: {#profileId, #answeredAt},
)
@TableIndex(name: 'idx_user_answers_exercise', columns: {#exerciseId})
@TableIndex(name: 'idx_user_answers_session', columns: {#sessionId})
class UserAnswers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get sessionId => integer().nullable().references(
    LearningSessions,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  TextColumn get answer => text()();
  BoolColumn get isCorrect => boolean()();
  DateTimeColumn get answeredAt => dateTime()();
}

@DataClassName('DailyLearningGoalRow')
class DailyLearningGoals extends Table {
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get localDate => text()();
  IntColumn get targetMinutes => integer()();
  IntColumn get achievedSeconds => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {profileId, localDate};

  @override
  List<String> get customConstraints => [
    'CHECK (target_minutes > 0 AND achieved_seconds >= 0)',
    "CHECK (local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
  ];
}

@DataClassName('DailyChallengeRow')
class DailyChallenges extends Table {
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get localDate => text()();
  TextColumn get kind => text()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, localDate, kind};

  @override
  List<String> get customConstraints => [
    "CHECK (local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
  ];
}

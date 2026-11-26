/// Local learner profiles. No account is required; every learner-owned table
/// carries a profile ID so several profiles can coexist. Deleting a profile
/// deletes its history through cascades.
library;

import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/tables/content_tables.dart';

@DataClassName('UserProfileRow')
class UserProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get displayName => text()();
  TextColumn get currentLevelCode => text().references(LearningLevels, #code)();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<String> get customConstraints => [
    'CHECK (length(trim(display_name)) BETWEEN 1 AND 50)',
  ];
}

@DataClassName('UserLearningPreferenceRow')
class UserLearningPreferences extends Table {
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get dailyStudyMinutes => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId};

  @override
  List<String> get customConstraints => [
    'CHECK (daily_study_minutes BETWEEN 5 AND 180)',
  ];
}

@DataClassName('UserLearningGoalRow')
class UserLearningGoals extends Table {
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get goal => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, goal};
}

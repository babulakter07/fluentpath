/// Adaptive learning and gamification state.
library;

import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/tables/content_tables.dart';
import 'package:fluentpath/core/database/tables/profile_tables.dart';

@DataClassName('UserSkillScoreRow')
class UserSkillScores extends Table {
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get skill => text()();
  RealColumn get score => real()();

  /// How many observations support the score.
  IntColumn get evidenceCount => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, skill};

  @override
  List<String> get customConstraints => [
    'CHECK (score BETWEEN 0 AND 1 AND evidence_count >= 0)',
  ];
}

@DataClassName('UserWeakTopicRow')
@TableIndex(name: 'idx_weak_topics_topic', columns: {#grammarTopicId})
class UserWeakTopics extends Table {
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get grammarTopicId => text().references(GrammarTopics, #id)();
  RealColumn get weakness => real()();
  DateTimeColumn get detectedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, grammarTopicId};

  @override
  List<String> get customConstraints => ['CHECK (weakness BETWEEN 0 AND 1)'];
}

@DataClassName('LearningRecommendationRow')
@TableIndex(
  name: 'idx_recommendations_profile',
  columns: {#profileId, #createdAt},
)
@TableIndex(name: 'idx_recommendations_lesson', columns: {#lessonId})
class LearningRecommendations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  TextColumn get lessonId => text().nullable().references(Lessons, #id)();
  TextColumn get reasonCode => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get dismissedAt => dateTime().nullable()();
}

@DataClassName('LearningStreakRow')
class LearningStreaks extends Table {
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get currentDays => integer().withDefault(const Constant(0))();
  IntColumn get longestDays => integer().withDefault(const Constant(0))();
  TextColumn get lastActiveLocalDate => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {profileId};

  @override
  List<String> get customConstraints => [
    'CHECK (current_days >= 0 AND longest_days >= current_days)',
  ];
}

@DataClassName('UserAchievementRow')
class UserAchievements extends Table {
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get achievementCode => text()();
  DateTimeColumn get earnedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, achievementCode};
}

@DataClassName('UserXpEntryRow')
@TableIndex(name: 'idx_xp_profile_time', columns: {#profileId, #earnedAt})
class UserXpHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId =>
      integer().references(UserProfiles, #id, onDelete: KeyAction.cascade)();
  IntColumn get points => integer()();
  TextColumn get reason => text()();

  /// Identifies what earned the points. The unique key stops the same
  /// achievement being rewarded twice through repetition.
  TextColumn get sourceKey => text()();
  DateTimeColumn get earnedAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {profileId, sourceKey},
  ];

  @override
  List<String> get customConstraints => ['CHECK (points > 0)'];
}

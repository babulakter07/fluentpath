import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:fluentpath/core/database/app_database.steps.dart';
import 'package:fluentpath/core/database/tables/app_tables.dart';
import 'package:fluentpath/core/database/tables/communication_tables.dart';
import 'package:fluentpath/core/database/tables/content_tables.dart';
import 'package:fluentpath/core/database/tables/database_metadata_table.dart';
import 'package:fluentpath/core/database/tables/history_tables.dart';
import 'package:fluentpath/core/database/tables/intelligence_tables.dart';
import 'package:fluentpath/core/database/tables/profile_tables.dart';
import 'package:fluentpath/core/database/tables/vocabulary_review_tables.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    // Content
    LearningLevels,
    Courses,
    Modules,
    GrammarTopics,
    Lessons,
    LessonContents,
    Vocabulary,
    VocabularyExamples,
    VocabularyRelations,
    LessonVocabulary,
    Exercises,
    ExerciseOptions,
    AudioAssets,
    ReadingPassages,
    // Profile
    UserProfiles,
    UserLearningPreferences,
    UserLearningGoals,
    // History
    UserLessonProgress,
    LearningSessions,
    UserAnswers,
    DailyLearningGoals,
    DailyChallenges,
    // Vocabulary review
    UserVocabulary,
    VocabularyReviewSchedule,
    VocabularyReviewHistory,
    // Communication
    ConversationScenarios,
    SpeakingSessions,
    SpeakingAttempts,
    PronunciationResults,
    WritingSubmissions,
    WritingCorrections,
    MistakeNotebook,
    // Adaptive learning and gamification
    UserSkillScores,
    UserWeakTopics,
    LearningRecommendations,
    LearningStreaks,
    UserAchievements,
    UserXpHistory,
    // Application
    AppSettingEntries,
    ContentVersions,
    DownloadedContent,
    DatabaseMetadata,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The on-device database, in application-private storage. Queries run on a
  /// background isolate.
  AppDatabase.onDevice()
    : super(
        driftDatabase(
          name: fileName,
          native: const DriftNativeOptions(
            databaseDirectory: getApplicationSupportDirectory,
          ),
        ),
      );

  static const String fileName = 'fluentpath';

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // Drift also calls this for downgrades. Fail loudly instead of guessing:
      // silently continuing or recreating tables could destroy learner data.
      if (from > to || from < 1) {
        throw UnsupportedSchemaMigration(from: from, to: to);
      }
      // All steps apply together or not at all.
      await transaction(() => _upgrade(migrator, from, to));
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Every schemaVersion bump must add a step here.
  static final OnUpgrade _upgrade = stepByStep(
    from1To2: (m, schema) async {
      for (final entity in schema.entities) {
        if (entity.entityName == schema.databaseMetadata.entityName) continue;
        await m.create(entity);
      }
    },
    from2To3: (m, schema) async {
      await m.addColumn(
        schema.vocabularyReviewSchedule,
        schema.vocabularyReviewSchedule.step,
      );
    },
  );
}

class UnsupportedSchemaMigration implements Exception {
  const UnsupportedSchemaMigration({required this.from, required this.to});

  final int from;
  final int to;

  @override
  String toString() => 'No migration path from schema $from to $to.';
}

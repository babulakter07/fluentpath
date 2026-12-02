import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/profile/domain/learner_profile.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/progress_providers.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/activity_repository.dart';
import 'package:fluentpath/features/progress/domain/daily_challenges.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';
import 'package:fluentpath/features/progress/domain/recommendation_engine.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/vocabulary/domain/study_vocabulary_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Everything the Home and Profile screens summarize about the learner.
class Dashboard {
  const Dashboard({
    required this.profile,
    required this.lessons,
    required this.progress,
    required this.week,
    required this.streakDays,
    required this.xp,
    required this.vocabulary,
    required this.openMistakes,
    required this.skills,
    required this.recommendations,
    required this.achievements,
    required this.canAdvance,
    required this.challengesDone,
    required this.weeklyTestDone,
    this.wordOfTheDay,
  });

  final LearnerProfile profile;

  /// Lessons of the learner's current level.
  final List<LessonSummary> lessons;
  final Map<String, LessonProgress> progress;
  final List<DayStudy> week;
  final int streakDays;
  final int xp;
  final VocabularyStats vocabulary;
  final int openMistakes;
  final List<SkillAccuracy> skills;
  final List<Recommendation> recommendations;
  final Set<String> achievements;

  /// Ready to take the level test.
  final bool canAdvance;
  final Set<ChallengeKind> challengesDone;
  final bool weeklyTestDone;
  final VocabularyEntry? wordOfTheDay;

  int get todaySeconds => week.last.seconds;

  /// Days with study since Monday.
  int get studyDaysThisWeek {
    final monday = weekKey(DateTime.now());
    return week
        .where((day) => day.seconds > 0 && day.localDate.compareTo(monday) >= 0)
        .length;
  }

  int get completedInLevel => lessons
      .where((lesson) => progress[lesson.id]?.status == LessonStatus.completed)
      .length;

  LessonSummary? lessonById(String? id) =>
      lessons.where((lesson) => lesson.id == id).firstOrNull;
}

final dashboardProvider = FutureProvider<Dashboard>((ref) async {
  ref.watch(learnerDataRevisionProvider);
  final profile = await ref.watch(currentProfileProvider.future);
  final content = ref.watch(contentRepositoryProvider);
  final activity = ref.watch(activityRepositoryProvider);
  final vocabularyRepository = ref.watch(studyVocabularyRepositoryProvider);
  final mistakes = ref.watch(mistakeRepositoryProvider);

  final lessons = await content.lessonsForLevel(profile.levelCode);
  final allProgress = await ref
      .watch(progressRepositoryProvider)
      .lessonProgress(profile.id);
  final progress = {for (final item in allProgress) item.lessonId: item};
  final week = await activity.recentDays(profile.id);
  final streak = await activity.streak(profile.id);
  final vocabulary = await vocabularyRepository.stats(profile.id);
  final openMistakes = (await mistakes.open(profile.id)).length;
  final skills = await activity.skillAccuracy(profile.id);

  final recommendations = const LearningRecommendationEngine().recommend(
    LearningSnapshot(
      lessons: [
        for (final lesson in lessons)
          LessonState(
            lessonId: lesson.id,
            started: progress.containsKey(lesson.id),
            completed: progress[lesson.id]?.status == LessonStatus.completed,
            bestScorePercent: progress[lesson.id]?.bestScorePercent,
          ),
      ],
      dueReviews: vocabulary.due,
      openMistakes: openMistakes,
      skills: skills,
      daysSinceListening: await activity.daysSince(profile.id, 'listening'),
    ),
  );

  final earned = await activity.syncAchievements(
    profile.id,
    LearnerTotals(
      lessonsCompleted: allProgress
          .where((item) => item.status == LessonStatus.completed)
          .length,
      longestStreak: streak.longest,
      wordsReviewed: vocabulary.reviewedWords,
      mistakesResolved: await mistakes.resolvedCount(profile.id),
    ),
  );

  // One word per day from the learner's level, stable through the day.
  final words = await content.searchVocabulary(
    levelCode: profile.levelCode,
    limit: 100,
  );
  final today = localDateKey(DateTime.now());

  final practisedToday = await activity.activitiesToday(profile.id);
  final challengesDone = {
    for (final kind in ChallengeKind.values)
      if (practisedToday.contains(kind.activity)) kind,
  };
  final weekly = await activity.earnedSources(profile.id, 'weekly:');

  return Dashboard(
    challengesDone: challengesDone,
    weeklyTestDone: weekly.contains('weekly:${weekKey(DateTime.now())}'),
    profile: profile,
    lessons: lessons,
    progress: progress,
    week: week,
    streakDays: streak.visibleOn(today),
    xp: await activity.totalXp(profile.id),
    vocabulary: vocabulary,
    openMistakes: openMistakes,
    skills: skills,
    recommendations: recommendations,
    achievements: earned,
    canAdvance:
        LevelProgression.nextLevel(profile.levelCode) != null &&
        LevelProgression.canAdvance([
          for (final lesson in lessons)
            progress[lesson.id]?.status == LessonStatus.completed
                ? progress[lesson.id]?.bestScorePercent
                : null,
        ]),
    wordOfTheDay: words.isEmpty
        ? null
        : words[daysBetween('2026-01-01', today).abs() % words.length],
  );
});

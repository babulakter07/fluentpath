/// Offline, rule-based recommendations. Every suggestion has a stated reason.
library;

import 'package:fluentpath/features/progress/domain/study_rules.dart';

enum RecommendationKind {
  reviewVocabulary,
  reviseMistakes,
  continueLesson,
  retryLesson,
  nextLesson,
  weakSkill,
  practiseListening,
}

class Recommendation {
  const Recommendation(this.kind, {this.lessonId, this.skill, this.count});

  final RecommendationKind kind;
  final String? lessonId;
  final String? skill;
  final int? count;
}

class LessonState {
  const LessonState({
    required this.lessonId,
    this.started = false,
    this.completed = false,
    this.bestScorePercent,
  });

  final String lessonId;
  final bool started;
  final bool completed;
  final int? bestScorePercent;
}

class SkillAccuracy {
  const SkillAccuracy({
    required this.skill,
    required this.correct,
    required this.total,
  });

  final String skill;
  final int correct;
  final int total;

  double get share => total == 0 ? 0 : correct / total;
}

class LearningSnapshot {
  const LearningSnapshot({
    required this.lessons,
    this.dueReviews = 0,
    this.openMistakes = 0,
    this.skills = const [],
    this.daysSinceListening,
  });

  /// The learner's current level, in teaching order.
  final List<LessonState> lessons;
  final int dueReviews;
  final int openMistakes;
  final List<SkillAccuracy> skills;

  /// Null means never practised.
  final int? daysSinceListening;
}

class LearningRecommendationEngine {
  const LearningRecommendationEngine();

  /// Too few answers say little about a skill.
  static const int minimumEvidence = 5;
  static const double weakShare = 0.7;
  static const int listeningGapDays = 3;

  /// Highest priority first: forgetting is time-sensitive, then unfinished
  /// work, then new material.
  List<Recommendation> recommend(LearningSnapshot snapshot) {
    final result = <Recommendation>[];
    if (snapshot.dueReviews > 0) {
      result.add(
        Recommendation(
          RecommendationKind.reviewVocabulary,
          count: snapshot.dueReviews,
        ),
      );
    }
    if (snapshot.openMistakes >= 3) {
      result.add(
        Recommendation(
          RecommendationKind.reviseMistakes,
          count: snapshot.openMistakes,
        ),
      );
    }

    final unfinished = snapshot.lessons
        .where((lesson) => lesson.started && !lesson.completed)
        .firstOrNull;
    final next = snapshot.lessons
        .where((lesson) => !lesson.started && !lesson.completed)
        .firstOrNull;
    if (unfinished != null) {
      result.add(
        Recommendation(
          RecommendationKind.continueLesson,
          lessonId: unfinished.lessonId,
        ),
      );
    } else if (next != null) {
      result.add(
        Recommendation(RecommendationKind.nextLesson, lessonId: next.lessonId),
      );
    }

    final weakScore = snapshot.lessons
        .where(
          (lesson) =>
              lesson.completed &&
              (lesson.bestScorePercent ?? 0) <
                  LevelProgression.requiredAveragePercent,
        )
        .firstOrNull;
    if (weakScore != null) {
      result.add(
        Recommendation(
          RecommendationKind.retryLesson,
          lessonId: weakScore.lessonId,
        ),
      );
    }

    final weakest =
        snapshot.skills
            .where(
              (skill) =>
                  skill.total >= minimumEvidence && skill.share < weakShare,
            )
            .toList()
          ..sort((a, b) => a.share.compareTo(b.share));
    if (weakest.isNotEmpty) {
      result.add(
        Recommendation(
          RecommendationKind.weakSkill,
          skill: weakest.first.skill,
        ),
      );
    }

    final gap = snapshot.daysSinceListening;
    final hasStudied = snapshot.lessons.any((lesson) => lesson.completed);
    if (hasStudied && (gap == null || gap >= listeningGapDays)) {
      result.add(const Recommendation(RecommendationKind.practiseListening));
    }
    return result;
  }
}

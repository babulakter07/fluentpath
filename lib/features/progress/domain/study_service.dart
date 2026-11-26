import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/mistakes/domain/mistake_repository.dart';
import 'package:fluentpath/features/progress/domain/activity_repository.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';

/// Coordinates what happens when a learner answers or finishes something.
class StudyService {
  const StudyService(this._progress, this._mistakes, this._activity);

  final ProgressRepository _progress;
  final MistakeRepository _mistakes;
  final ActivityRepository _activity;

  Future<void> recordAnswer(
    int profileId, {
    required String lessonId,
    required Exercise exercise,
    required String answer,
    required String correctAnswer,
    required bool isCorrect,
  }) async {
    final resolved = await _mistakes.recordOutcome(
      profileId,
      lessonId: lessonId,
      exerciseId: exercise.id,
      answer: answer,
      correctAnswer: correctAnswer,
      category: exercise.skill.name,
      explanation: exercise.explanation.en,
      isCorrect: isCorrect,
    );
    if (resolved) {
      await _activity.awardXp(
        profileId,
        points: XpRules.mistakeResolved,
        reason: 'mistakeResolved',
        sourceKey: 'mistake:${exercise.id}',
      );
    }
  }

  /// Returns true if the assessment score completes the lesson.
  Future<bool> finishAssessment(
    int profileId, {
    required String lessonId,
    required int scorePercent,
  }) async {
    if (scorePercent < lessonPassPercent) return false;
    await _progress.completeLesson(
      profileId,
      lessonId,
      scorePercent: scorePercent,
    );
    await _activity.awardXp(
      profileId,
      points: XpRules.lessonCompleted,
      reason: 'lessonCompleted',
      sourceKey: 'lesson:$lessonId',
    );
    return true;
  }
}

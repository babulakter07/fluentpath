enum LessonStatus { inProgress, completed }

class LessonProgress {
  const LessonProgress({
    required this.lessonId,
    required this.status,
    required this.startedAt,
    this.bestScorePercent,
    this.completedAt,
  });

  final String lessonId;
  final LessonStatus status;
  final int? bestScorePercent;

  /// UTC.
  final DateTime startedAt;
  final DateTime? completedAt;
}

class AnswerRecord {
  const AnswerRecord({
    required this.exerciseId,
    required this.answer,
    required this.isCorrect,
    required this.answeredAt,
  });

  final String exerciseId;
  final String answer;
  final bool isCorrect;
  final DateTime answeredAt;
}

/// Stores what the learner did. Deciding whether an answer is correct, or a
/// level is unlocked, is not this repository's job.
abstract interface class ProgressRepository {
  /// Does nothing if the lesson was already started or completed.
  Future<void> startLesson(int profileId, String lessonId);

  /// Revisiting never lowers the best score or moves the first completion date.
  Future<void> completeLesson(
    int profileId,
    String lessonId, {
    required int scorePercent,
  });

  Future<List<LessonProgress>> lessonProgress(int profileId);

  Future<void> saveAnswer(
    int profileId, {
    required String exerciseId,
    required String answer,
    required bool isCorrect,
  });

  /// Newest first.
  Future<List<AnswerRecord>> recentAnswers(int profileId, {int limit = 50});
}

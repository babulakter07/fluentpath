class Mistake {
  const Mistake({
    required this.id,
    required this.originalAnswer,
    required this.correctAnswer,
    required this.category,
    required this.occurrences,
    required this.lastMadeAt,
    this.exerciseId,
    this.lessonId,
    this.resolvedAt,
  });

  final int id;
  final String? exerciseId;
  final String? lessonId;
  final String originalAnswer;
  final String correctAnswer;
  final String category;
  final int occurrences;
  final DateTime lastMadeAt;
  final DateTime? resolvedAt;
}

abstract interface class MistakeRepository {
  /// Saves the answer and updates the mistake notebook in one transaction.
  ///
  /// A wrong answer opens a mistake or counts a repeat (reopening a resolved
  /// one). A mistake is resolved only after correct answers on two different
  /// days following the last wrong one, so an immediate retry is not enough.
  /// Returns true when this answer resolved a mistake.
  Future<bool> recordOutcome(
    int profileId, {
    required String lessonId,
    required String exerciseId,
    required String answer,
    required String correctAnswer,
    required String category,
    required String explanation,
    required bool isCorrect,
  });

  /// Most repeated first.
  Future<List<Mistake>> open(int profileId);

  Future<int> resolvedCount(int profileId);
}

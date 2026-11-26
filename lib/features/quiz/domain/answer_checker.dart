import 'package:fluentpath/features/content/domain/content_types.dart';

abstract final class AnswerChecker {
  /// Ignores case, extra spaces, curly apostrophes and end punctuation, none of
  /// which these exercises are testing.
  static String normalize(String answer) => answer
      .replaceAll(RegExp('[‘’]'), "'")
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r'[.!?]+$'), '')
      .trim();

  static bool isCorrect(Exercise exercise, String answer) {
    final given = normalize(answer);
    return given.isNotEmpty &&
        exercise.options.any(
          (option) => option.isCorrect && normalize(option.answer) == given,
        );
  }

  static String correctAnswer(Exercise exercise) =>
      exercise.options.firstWhere((option) => option.isCorrect).answer;
}

import 'dart:math';

import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';

class AnsweredQuestion {
  const AnsweredQuestion({
    required this.exercise,
    required this.answer,
    required this.isCorrect,
  });

  final Exercise exercise;
  final String answer;
  final bool isCorrect;
}

/// One pass through a list of exercises. Each is answered exactly once.
class QuizSession {
  QuizSession(List<Exercise> exercises, {Random? random})
    : _exercises = List.unmodifiable(exercises) {
    final shuffler = random ?? Random();
    // Content lists the correct choice first, so choices must be shuffled.
    _choices = [
      for (final exercise in _exercises)
        [for (final option in exercise.options) option.answer]
          ..shuffle(shuffler),
    ];
  }

  final List<Exercise> _exercises;
  late final List<List<String>> _choices;
  final List<AnsweredQuestion> _answers = [];
  int _index = 0;

  int get length => _exercises.length;
  int get index => _index;
  bool get isFinished => _index >= _exercises.length;
  Exercise get current => _exercises[_index];
  List<String> get currentChoices => List.unmodifiable(_choices[_index]);
  List<AnsweredQuestion> get answers => List.unmodifiable(_answers);

  /// The answer to the current question, once submitted.
  AnsweredQuestion? get currentAnswer =>
      _answers.length > _index ? _answers[_index] : null;

  int get correctCount => _answers.where((answer) => answer.isCorrect).length;

  int get scorePercent =>
      length == 0 ? 0 : (correctCount * 100 / length).round();

  AnsweredQuestion submit(String answer) {
    if (isFinished || currentAnswer != null) {
      throw StateError('This question cannot be answered again');
    }
    final result = AnsweredQuestion(
      exercise: current,
      answer: answer.trim(),
      isCorrect: AnswerChecker.isCorrect(current, answer),
    );
    _answers.add(result);
    return result;
  }

  void advance() {
    if (currentAnswer == null) throw StateError('Answer the question first');
    _index++;
  }
}

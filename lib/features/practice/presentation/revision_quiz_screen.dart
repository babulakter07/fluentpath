import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/practice/presentation/practice_material.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/presentation/study_tracker.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';
import 'package:fluentpath/features/quiz/domain/quiz_session.dart';
import 'package:fluentpath/features/quiz/presentation/quiz_view.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum RevisionSource { completedLessons, mistakes, dailyChallenge }

class RevisionQuizScreen extends ConsumerStatefulWidget {
  const RevisionQuizScreen({required this.source, super.key});

  final RevisionSource source;

  @override
  ConsumerState<RevisionQuizScreen> createState() => _RevisionQuizState();
}

class _RevisionQuizState extends ConsumerState<RevisionQuizScreen> {
  late final StudyTracker _tracker;

  /// Fixed once loaded: answering must not change the questions mid-quiz.
  List<ExerciseRef>? _questions;
  Object? _error;
  int? _score;

  @override
  void initState() {
    super.initState();
    _tracker = StudyTracker(ref, 'quiz');
    _load();
  }

  @override
  void dispose() {
    _tracker.finish();
    super.dispose();
  }

  Future<void> _load() async {
    final provider = widget.source == RevisionSource.mistakes
        ? mistakeExercisesProvider
        : revisionQuizProvider;
    ref.invalidate(provider);
    final subscription = ref.listenManual(provider, (_, _) {});
    try {
      final loaded = await ref.read(provider.future);
      final limit = widget.source == RevisionSource.dailyChallenge ? 5 : 10;
      if (mounted) setState(() => _questions = loaded.take(limit).toList());
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      subscription.close();
    }
  }

  Future<void> _record(AnsweredQuestion answer) async {
    final profile = await ref.read(currentProfileProvider.future);
    _tracker.didSomething(profile.id);
    await ref
        .read(studyServiceProvider)
        .recordAnswer(
          profile.id,
          lessonId: _questions!
              .firstWhere((item) => item.exercise.id == answer.exercise.id)
              .lessonId,
          exercise: answer.exercise,
          answer: answer.answer,
          correctAnswer: AnswerChecker.correctAnswer(answer.exercise),
          isCorrect: answer.isCorrect,
        );
  }

  Future<void> _finish(QuizSession session) async {
    final profile = await ref.read(currentProfileProvider.future);
    if (widget.source == RevisionSource.dailyChallenge) {
      await ref
          .read(activityRepositoryProvider)
          .completeChallenge(profile.id, 'quiz');
    }
    await _tracker.finish();
    if (!mounted) return;
    ref.read(learnerDataRevisionProvider.notifier).bump();
    setState(() => _score = session.scorePercent);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (widget.source) {
      RevisionSource.completedLessons => l10n.practiceQuiz,
      RevisionSource.mistakes => l10n.mistakesTitle,
      RevisionSource.dailyChallenge => l10n.dailyChallenge,
    };
    final questions = _questions;
    final Widget body;
    if (_error != null) {
      body = AppErrorState(
        title: l10n.loadErrorTitle,
        message: l10n.loadErrorMessage,
        actionLabel: l10n.actionRetry,
        onAction: () {
          setState(() => _error = null);
          _load();
        },
      );
    } else if (questions == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (questions.isEmpty) {
      body = AppEmptyState(
        icon: Icons.quiz_outlined,
        title: l10n.quizEmptyTitle,
        message: l10n.quizEmptyMessage,
      );
    } else if (_score != null) {
      body = AppEmptyState(
        icon: Icons.check_circle_outline,
        title: l10n.scoreResult(_score!),
        message: l10n.quizDone,
        action: AppButton(
          label: l10n.actionDone,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      );
    } else {
      body = QuizView(
        exercises: [for (final item in questions) item.exercise],
        onAnswered: _record,
        onFinished: _finish,
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );
  }
}

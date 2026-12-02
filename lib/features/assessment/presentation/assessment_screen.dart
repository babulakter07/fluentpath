import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/profile/data/profile_providers.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/progress_providers.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/progress/presentation/study_tracker.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';
import 'package:fluentpath/features/quiz/domain/quiz_session.dart';
import 'package:fluentpath/features/quiz/presentation/quiz_view.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum AssessmentKind {
  /// Across the learner's whole level; passing moves them up.
  levelTest,

  /// A mix from completed lessons, rewarded once a week.
  weekly,
}

class _Paper {
  const _Paper(this.profileId, this.levelCode, this.questions);

  final int profileId;
  final String levelCode;
  final List<ExerciseRef> questions;
}

/// Answers are not revealed during an assessment.
class AssessmentScreen extends ConsumerStatefulWidget {
  const AssessmentScreen({required this.kind, super.key});

  final AssessmentKind kind;

  @override
  ConsumerState<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends ConsumerState<AssessmentScreen> {
  late final StudyTracker _tracker;
  _Paper? _paper;
  Object? _error;
  int? _score;
  String? _newLevel;
  bool _started = false;

  bool get _isLevelTest => widget.kind == AssessmentKind.levelTest;

  @override
  void initState() {
    super.initState();
    _tracker = StudyTracker(ref, 'assessment');
    _load();
  }

  @override
  void dispose() {
    _tracker.close();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final profile = await ref.read(currentProfileProvider.future);
      final content = ref.read(contentRepositoryProvider);
      final progress = await ref
          .read(progressRepositoryProvider)
          .lessonProgress(profile.id);
      final completed = {
        for (final item in progress)
          if (item.status == LessonStatus.completed)
            item.lessonId: item.bestScorePercent,
      };

      final lessonIds = <String>[];
      if (_isLevelTest) {
        final lessons = await content.lessonsForLevel(profile.levelCode);
        // The route can be opened directly, so the entry rule is checked here.
        if (LevelProgression.nextLevel(profile.levelCode) != null &&
            LevelProgression.canAdvance([
              for (final lesson in lessons) completed[lesson.id],
            ])) {
          lessonIds.addAll(lessons.map((lesson) => lesson.id));
        }
      } else {
        lessonIds.addAll(completed.keys);
      }

      final groups = <List<ExerciseRef>>[];
      for (final lesson in await content.lessonsByIds(lessonIds)) {
        groups.add(
          [
            for (final exercise in [...lesson.assessment, ...lesson.practice])
              // Reading questions need their passage.
              if (exercise.skill != Skill.reading)
                ExerciseRef(lessonId: lesson.id, exercise: exercise),
          ]..shuffle(),
        );
      }
      // Take turns between lessons so every one is represented.
      final questions = <ExerciseRef>[];
      for (var round = 0; questions.length < LevelTest.questionCount; round++) {
        final before = questions.length;
        for (final group in groups..shuffle()) {
          if (round < group.length &&
              questions.length < LevelTest.questionCount) {
            questions.add(group[round]);
          }
        }
        if (questions.length == before) break;
      }
      questions.shuffle();
      if (mounted) {
        setState(
          () => _paper = _Paper(profile.id, profile.levelCode, questions),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  Future<void> _record(AnsweredQuestion answer) async {
    final paper = _paper!;
    _tracker.didSomething(paper.profileId);
    await ref
        .read(studyServiceProvider)
        .recordAnswer(
          paper.profileId,
          lessonId: paper.questions
              .firstWhere((item) => item.exercise.id == answer.exercise.id)
              .lessonId,
          exercise: answer.exercise,
          answer: answer.answer,
          correctAnswer: AnswerChecker.correctAnswer(answer.exercise),
          isCorrect: answer.isCorrect,
        );
  }

  Future<void> _finish(QuizSession session) async {
    final paper = _paper!;
    final activity = ref.read(activityRepositoryProvider);
    final profiles = ref.read(profileRepositoryProvider);
    final revision = ref.read(learnerDataRevisionProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    final score = session.scorePercent;
    String? newLevel;
    try {
      if (_isLevelTest) {
        if (score >= LevelTest.passPercent) {
          await activity.awardXp(
            paper.profileId,
            points: XpRules.levelTestPassed,
            reason: 'levelTest',
            sourceKey: LevelTest.sourceKey(paper.levelCode),
          );
          newLevel = LevelProgression.nextLevel(paper.levelCode);
          await profiles.setLevel(paper.profileId, newLevel!);
        }
      } else {
        await activity.awardXp(
          paper.profileId,
          points: XpRules.weeklyAssessment,
          reason: 'weeklyAssessment',
          sourceKey: 'weekly:${weekKey(DateTime.now())}',
        );
      }
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      newLevel = null;
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
    await _tracker.finish();
    if (!mounted) return;
    revision.bump();
    setState(() {
      _score = score;
      _newLevel = newLevel;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = _isLevelTest ? l10n.levelTestTitle : l10n.weeklyTitle;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _body(l10n, title),
    );
  }

  Widget _body(AppLocalizations l10n, String title) {
    final paper = _paper;
    final score = _score;
    if (_error != null) {
      return AppErrorState(
        title: l10n.loadErrorTitle,
        message: l10n.loadErrorMessage,
        actionLabel: l10n.actionRetry,
        onAction: () {
          setState(() => _error = null);
          _load();
        },
      );
    }
    if (paper == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (score != null) {
      final newLevel = _newLevel;
      return AppEmptyState(
        icon: newLevel != null
            ? Icons.emoji_events_outlined
            : Icons.insights_outlined,
        title: l10n.scoreResult(score),
        message: !_isLevelTest
            ? l10n.weeklyDone
            : newLevel != null
            ? l10n.levelTestPassed(newLevel)
            : l10n.levelTestFailed(LevelTest.passPercent),
        action: AppButton(
          label: l10n.actionDone,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      );
    }
    if (paper.questions.isEmpty) {
      return AppEmptyState(
        icon: Icons.lock_outline,
        title: title,
        message: _isLevelTest ? l10n.levelTestLocked : l10n.quizEmptyMessage,
      );
    }
    if (!_started) {
      return AppEmptyState(
        icon: Icons.assignment_outlined,
        title: title,
        message: _isLevelTest
            ? l10n.levelTestIntro(paper.questions.length, LevelTest.passPercent)
            : l10n.weeklyIntro(paper.questions.length),
        action: AppButton(
          label: l10n.startAssessment,
          onPressed: () => setState(() => _started = true),
        ),
      );
    }
    return QuizView(
      exercises: [for (final item in paper.questions) item.exercise],
      showFeedback: false,
      onAnswered: _record,
      onFinished: _finish,
    );
  }
}

import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/speech/speech_output.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/progress_providers.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/progress/presentation/study_tracker.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';
import 'package:fluentpath/features/quiz/domain/quiz_session.dart';
import 'package:fluentpath/features/quiz/presentation/quiz_view.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final _lessonProvider = FutureProvider.autoDispose
    .family<LessonDetail?, String>(
      (ref, id) => ref.watch(contentRepositoryProvider).lesson(id),
    );

enum _Phase { study, practice, assessment, result }

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({required this.lessonId, super.key});

  final String lessonId;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  _Phase _phase = _Phase.study;
  int _attempt = 0;
  int _score = 0;
  bool _passed = false;
  late final StudyTracker _tracker;
  int? _profileId;
  bool _starting = false;
  late final SpeechOutput _speech;

  @override
  void initState() {
    super.initState();
    _tracker = StudyTracker(ref, 'lesson');
    _speech = ref.read(speechOutputProvider);
  }

  @override
  void dispose() {
    _speech.stop();
    _tracker.close();
    super.dispose();
  }

  Future<void> _startPractice(LessonDetail lesson) async {
    if (_starting) return;
    _starting = true;
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    try {
      final profile = await ref.read(currentProfileProvider.future);
      _profileId = profile.id;
      await ref
          .read(progressRepositoryProvider)
          .startLesson(profile.id, lesson.id);
      await ref
          .read(studyVocabularyRepositoryProvider)
          .addToReview(profile.id, lesson.vocabulary.map((word) => word.id));
      if (!mounted) return;
      ref.read(learnerDataRevisionProvider.notifier).bump();
      setState(() => _phase = _Phase.practice);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
    _starting = false;
  }

  Future<void> _record(AnsweredQuestion answer) async {
    final profileId = _profileId!;
    _tracker.didSomething(profileId);
    await ref
        .read(studyServiceProvider)
        .recordAnswer(
          profileId,
          lessonId: widget.lessonId,
          exercise: answer.exercise,
          answer: answer.answer,
          correctAnswer: AnswerChecker.correctAnswer(answer.exercise),
          isCorrect: answer.isCorrect,
        );
  }

  Future<void> _finishAssessment(QuizSession session) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    var passed = false;
    try {
      passed = await ref
          .read(studyServiceProvider)
          .finishAssessment(
            _profileId!,
            lessonId: widget.lessonId,
            scorePercent: session.scorePercent,
          );
    } catch (error, stackTrace) {
      // Still show the score; the lesson stays incomplete and can be retried.
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
    await _tracker.finish();
    if (!mounted) return;
    ref.read(learnerDataRevisionProvider.notifier).bump();
    setState(() {
      _score = session.scorePercent;
      _passed = passed;
      _phase = _Phase.result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(_lessonProvider(widget.lessonId));
    final l10n = AppLocalizations.of(context);
    final lesson = value.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson == null ? '' : context.explain(lesson.title)),
        actions: [
          if (lesson != null &&
              lesson.readings.isNotEmpty &&
              (_phase == _Phase.practice || _phase == _Phase.assessment))
            IconButton(
              tooltip: l10n.skillReading,
              icon: const Icon(Icons.article_outlined),
              onPressed: () => _showReading(lesson),
            ),
        ],
      ),
      body: AppAsyncView(
        value: value,
        onRetry: () => ref.invalidate(_lessonProvider(widget.lessonId)),
        builder: (lesson) => lesson == null
            ? AppEmptyState(
                icon: Icons.search_off,
                title: l10n.pageNotFoundTitle,
                message: l10n.pageNotFoundMessage,
              )
            : _body(lesson, l10n),
      ),
    );
  }

  void _showReading(LessonDetail lesson) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final passage in lesson.readings) ..._passage(passage),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _passage(ReadingPassage passage) => [
    Row(
      children: [
        Expanded(
          child: Text(
            passage.titleEn,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        SpeakButton(passage.bodyEn),
        SpeakButton(passage.bodyEn, slow: true),
      ],
    ),
    SelectableText(
      passage.bodyEn,
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  ];

  Widget _body(LessonDetail lesson, AppLocalizations l10n) {
    switch (_phase) {
      case _Phase.study:
        return _study(lesson, l10n);
      case _Phase.practice:
        return QuizView(
          key: ValueKey('practice-$_attempt'),
          exercises: lesson.practice,
          header: Text(l10n.practiceHeading),
          onAnswered: _record,
          onFinished: (_) => setState(() => _phase = _Phase.assessment),
        );
      case _Phase.assessment:
        return QuizView(
          key: ValueKey('assessment-$_attempt'),
          exercises: lesson.assessment,
          header: Text(l10n.assessmentHeading(lessonPassPercent)),
          onAnswered: _record,
          onFinished: _finishAssessment,
        );
      case _Phase.result:
        return AppEmptyState(
          icon: _passed ? Icons.emoji_events_outlined : Icons.replay,
          title: l10n.scoreResult(_score),
          message: _passed
              ? l10n.lessonPassed
              : l10n.lessonNotPassed(lessonPassPercent),
          action: Column(
            children: [
              AppButton(
                label: l10n.actionRetry,
                variant: AppButtonVariant.secondary,
                onPressed: () => setState(() {
                  _attempt++;
                  _phase = _Phase.study;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.actionDone,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        );
    }
  }

  Widget _study(LessonDetail lesson, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return AppPage(
      children: [
        AppSectionTitle(l10n.objective),
        Text(context.explain(lesson.objective)),
        for (final section in lesson.sections) ...[
          const SizedBox(height: AppSpacing.sm),
          switch (section.kind) {
            SectionKind.explanation => Text(
              context.explain(section.text),
              style: theme.textTheme.bodyLarge,
            ),
            SectionKind.example => AppCard(
              child: EnglishSentence(en: section.text.en, bn: section.text.bn),
            ),
            SectionKind.commonMistake => AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.commonMistake, style: theme.textTheme.titleMedium),
                  Text(
                    '✗ ${section.incorrect}',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  Text('✓ ${section.text.en}'),
                  if (context.explainsInBangla) Text(section.text.bn),
                ],
              ),
            ),
          },
        ],
        if (lesson.vocabulary.isNotEmpty) ...[
          AppSectionTitle(l10n.skillVocabulary),
          for (final word in lesson.vocabulary) ...[
            VocabularyCard(entry: word),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
        if (lesson.readings.isNotEmpty) ...[
          AppSectionTitle(l10n.skillReading),
          for (final passage in lesson.readings) ..._passage(passage),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: l10n.startPractice,
          expand: true,
          onPressed: () => _startPractice(lesson),
        ),
      ],
    );
  }
}

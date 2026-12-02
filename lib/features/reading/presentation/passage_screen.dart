import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/speech/speech_output.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:fluentpath/features/online_lookup/presentation/online_lookup_panel.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/progress/presentation/study_tracker.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';
import 'package:fluentpath/features/quiz/domain/quiz_session.dart';
import 'package:fluentpath/features/quiz/presentation/quiz_view.dart';
import 'package:fluentpath/features/reading/domain/word_lookup.dart';
import 'package:fluentpath/features/reading/presentation/passage_catalog.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _Stage { text, questions, result }

/// Reading shows the text with tap-to-look-up words. Listening plays it and
/// hides the transcript until the learner asks or finishes.
class PassageScreen extends ConsumerStatefulWidget {
  const PassageScreen({required this.passage, required this.mode, super.key});

  final Passage passage;
  final PassageMode mode;

  @override
  ConsumerState<PassageScreen> createState() => _PassageScreenState();
}

class _PassageScreenState extends ConsumerState<PassageScreen> {
  late final StudyTracker _tracker;
  late final SpeechOutput _speech;
  _Stage _stage = _Stage.text;
  bool _showTranscript = false;
  int _score = 0;
  bool _completing = false;

  bool get _listening => widget.mode == PassageMode.listening;

  @override
  void initState() {
    super.initState();
    _tracker = StudyTracker(ref, widget.mode.activity);
    _speech = ref.read(speechOutputProvider);
  }

  @override
  void dispose() {
    _speech.stop();
    _tracker.close();
    super.dispose();
  }

  Future<void> _record(AnsweredQuestion answer) async {
    final profile = await ref.read(currentProfileProvider.future);
    _tracker.didSomething(profile.id);
    // Listening answers are not stored: the questions count as reading, and
    // storing them would distort the reading accuracy shown on the profile.
    if (_listening) return;
    await ref
        .read(studyServiceProvider)
        .recordAnswer(
          profile.id,
          lessonId: widget.passage.lessonId,
          exercise: answer.exercise,
          answer: answer.answer,
          correctAnswer: AnswerChecker.correctAnswer(answer.exercise),
          isCorrect: answer.isCorrect,
        );
  }

  /// [score] is null for a passage without questions.
  Future<void> _complete(int? score) async {
    if (_completing) return;
    _completing = true;
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    final activity = ref.read(activityRepositoryProvider);
    final revision = ref.read(learnerDataRevisionProvider.notifier);
    var saved = true;
    try {
      final profile = await ref.read(currentProfileProvider.future);
      _tracker.didSomething(profile.id);
      if (score == null || score >= lessonPassPercent) {
        await activity.awardXp(
          profile.id,
          points: XpRules.passageCompleted,
          reason: 'passageCompleted',
          sourceKey: widget.mode.sourceKey(widget.passage.text.id),
        );
      }
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      saved = false;
    }
    await _tracker.finish();
    revision.bump();
    if (!mounted) return;
    if (score == null) {
      if (saved) {
        await Navigator.of(context).maybePop();
      } else {
        // Stay here so the learner can try again.
        _completing = false;
      }
    } else {
      setState(() {
        _score = score;
        _stage = _Stage.result;
      });
    }
  }

  Future<void> _lookUp(String tapped) async {
    final l10n = AppLocalizations.of(context);
    final content = ref.read(contentRepositoryProvider);
    VocabularyEntry? entry;
    for (final form in baseForms(tapped)) {
      final found = await content.searchVocabulary(query: form, limit: 10);
      entry = found.where((e) => e.word.toLowerCase() == form).firstOrNull;
      if (entry != null) break;
    }
    if (!mounted) return;
    final word = entry;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: word == null
              ? [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tapped,
                          style: Theme.of(sheet).textTheme.titleLarge,
                        ),
                      ),
                      SpeakButton(tapped),
                    ],
                  ),
                  Text(l10n.wordNotInDictionary),
                  if (searchableTerm(tapped) case final term?) ...[
                    const SizedBox(height: AppSpacing.sm),
                    OnlineLookupPanel(term: term),
                  ],
                ]
              : [
                  VocabularyCard(entry: word),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: l10n.addToReview,
                    icon: Icons.add,
                    onPressed: () async {
                      final profile = await ref.read(
                        currentProfileProvider.future,
                      );
                      await ref
                          .read(studyVocabularyRepositoryProvider)
                          .addToReview(profile.id, [word.id]);
                      ref.read(learnerDataRevisionProvider.notifier).bump();
                      if (sheet.mounted) Navigator.of(sheet).pop();
                    },
                  ),
                ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final passage = widget.passage;
    return Scaffold(
      appBar: AppBar(
        title: Text(_listening ? l10n.listeningLabTitle : passage.text.titleEn),
      ),
      body: switch (_stage) {
        _Stage.text => _text(l10n),
        _Stage.questions => QuizView(
          exercises: passage.questions,
          // The learner may look back at the text, or replay the audio.
          header: _listening ? _audioControls() : _passageTile(l10n),
          onAnswered: _record,
          onFinished: (session) => _complete(session.scorePercent),
        ),
        _Stage.result => AppPage(
          children: [
            Text(
              l10n.scoreResult(_score),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              _score >= lessonPassPercent
                  ? l10n.passageCompleted
                  : l10n.passageTryAgain(lessonPassPercent),
            ),
            AppSectionTitle(l10n.transcript),
            _audioControls(),
            SelectableText(
              passage.text.bodyEn,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.actionDone,
              expand: true,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      },
    );
  }

  Widget _audioControls() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      SpeakButton(widget.passage.text.bodyEn),
      SpeakButton(widget.passage.text.bodyEn, slow: true),
      IconButton(
        tooltip: AppLocalizations.of(context).stopAudio,
        icon: const Icon(Icons.stop_circle_outlined),
        onPressed: _speech.stop,
      ),
    ],
  );

  Widget _passageTile(AppLocalizations l10n) => ExpansionTile(
    title: Text(l10n.showPassage),
    childrenPadding: const EdgeInsets.all(AppSpacing.md),
    children: [Text(widget.passage.text.bodyEn)],
  );

  Widget _text(AppLocalizations l10n) {
    final hasQuestions = widget.passage.questions.isNotEmpty;
    return AppPage(
      children: [
        _audioControls(),
        if (_listening) ...[
          Text(l10n.listenFirst, textAlign: TextAlign.center),
          SwitchListTile(
            title: Text(l10n.transcript),
            value: _showTranscript,
            onChanged: (value) => setState(() => _showTranscript = value),
          ),
          if (_showTranscript)
            TappableText(widget.passage.text.bodyEn, onWord: _lookUp),
        ] else ...[
          Text(l10n.tapWordHint, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          TappableText(widget.passage.text.bodyEn, onWord: _lookUp),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: hasQuestions ? l10n.answerQuestions : l10n.markAsRead,
          expand: true,
          onPressed: hasQuestions
              ? () => setState(() => _stage = _Stage.questions)
              : () => _complete(null),
        ),
      ],
    );
  }
}

/// Text whose words can be tapped. The tapped word stays highlighted.
class TappableText extends StatefulWidget {
  const TappableText(this.text, {required this.onWord, super.key});

  final String text;
  final ValueChanged<String> onWord;

  @override
  State<TappableText> createState() => _TappableTextState();
}

class _TappableTextState extends State<TappableText> {
  static final RegExp _word = RegExp(r"[A-Za-z]+(?:['’-][A-Za-z]+)*");

  final Map<int, TapGestureRecognizer> _recognizers = {};
  int? _selected;

  @override
  void dispose() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _recognizer(int start, String word) =>
      _recognizers.putIfAbsent(start, TapGestureRecognizer.new)
        ..onTap = () {
          setState(() => _selected = start);
          widget.onWord(word);
        };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spans = <InlineSpan>[];
    var end = 0;
    for (final match in _word.allMatches(widget.text)) {
      spans
        ..add(TextSpan(text: widget.text.substring(end, match.start)))
        ..add(
          TextSpan(
            text: match[0],
            style: _selected == match.start
                ? TextStyle(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    color: theme.colorScheme.onPrimaryContainer,
                  )
                : null,
            recognizer: _recognizer(match.start, match[0]!),
          ),
        );
      end = match.end;
    }
    spans.add(TextSpan(text: widget.text.substring(end)));
    return Text.rich(
      TextSpan(children: spans),
      style: theme.textTheme.bodyLarge?.copyWith(height: 1.8),
    );
  }
}

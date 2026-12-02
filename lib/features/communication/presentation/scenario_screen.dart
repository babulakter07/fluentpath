import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/speech/speech_output.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/communication/domain/scenario.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/progress/presentation/study_tracker.dart';
import 'package:fluentpath/features/speech_practice/data/speaking_providers.dart';
import 'package:fluentpath/features/speech_practice/data/speech_input.dart';
import 'package:fluentpath/features/writing/data/writing_providers.dart';
import 'package:fluentpath/features/writing/domain/writing_checker.dart';
import 'package:fluentpath/features/writing/presentation/writing_issue_list.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class _Reply {
  const _Reply(this.text, this.phrases, this.issues);

  final String text;
  final List<String> phrases;
  final List<WritingIssue> issues;
}

/// Hear the partner, answer by typing or speaking, then compare with samples.
class ScenarioScreen extends ConsumerStatefulWidget {
  const ScenarioScreen({required this.scenario, super.key});

  final Scenario scenario;

  @override
  ConsumerState<ScenarioScreen> createState() => _ScenarioScreenState();
}

class _ScenarioScreenState extends ConsumerState<ScenarioScreen> {
  late final StudyTracker _tracker;
  late final SpeechInput _input;
  late final SpeechOutput _speech;
  bool _finishing = false;
  final TextEditingController _text = TextEditingController();
  int _index = 0;
  _Reply? _reply;
  bool _listening = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _tracker = StudyTracker(ref, 'conversation');
    _input = ref.read(speechInputProvider);
    _speech = ref.read(speechOutputProvider);
  }

  @override
  void dispose() {
    _input.cancel();
    _speech.stop();
    _tracker.close();
    _text.dispose();
    super.dispose();
  }

  Future<void> _speakReply() async {
    final messenger = ScaffoldMessenger.of(context);
    final unavailable = AppLocalizations.of(context).recognitionUnavailable;
    await ref.read(speechOutputProvider).stop();
    final ready = await _input.prepare();
    if (!mounted) return;
    if (!ready) {
      messenger.showSnackBar(SnackBar(content: Text(unavailable)));
      return;
    }
    setState(() => _listening = true);
    // Speech is added after anything already typed.
    final typed = _text.text.trim();
    await _input.listen(
      onText: (text) {
        if (!mounted) return;
        final combined = typed.isEmpty ? text : '$typed $text';
        setState(
          () => _text.text = String.fromCharCodes(combined.runes.take(600)),
        );
      },
      onDone: () {
        if (mounted) setState(() => _listening = false);
      },
    );
  }

  Future<void> _send(ScenarioTurn turn) async {
    FocusScope.of(context).unfocus();
    final reply = _text.text.trim();
    setState(
      () => _reply = _Reply(
        reply,
        turn.phrasesUsedIn(reply),
        ref.read(writingCorrectorProvider).check(reply),
      ),
    );
    final profile = await ref.read(currentProfileProvider.future);
    _tracker.didSomething(profile.id);
  }

  Future<void> _next() async {
    if (_index + 1 < widget.scenario.turns.length) {
      setState(() {
        _index++;
        _reply = null;
        _text.clear();
      });
      return;
    }
    if (_finishing) return;
    _finishing = true;
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    final activity = ref.read(activityRepositoryProvider);
    final revision = ref.read(learnerDataRevisionProvider.notifier);
    try {
      final profile = await ref.read(currentProfileProvider.future);
      await activity.awardXp(
        profile.id,
        points: XpRules.scenarioCompleted,
        reason: 'scenarioCompleted',
        sourceKey: 'scenario:${widget.scenario.id}',
      );
      await _tracker.finish();
      revision.bump();
      if (mounted) setState(() => _finished = true);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
    _finishing = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.explain(widget.scenario.title))),
      body: _finished
          ? AppEmptyState(
              icon: Icons.check_circle_outline,
              title: l10n.sessionDone,
              message: l10n.scenarioDone,
              action: AppButton(
                label: l10n.actionDone,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            )
          : _turn(l10n),
    );
  }

  Widget _turn(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final turn = widget.scenario.turns[_index];
    final reply = _reply;
    return AppPage(
      key: ValueKey(_index),
      children: [
        Text(context.explain(widget.scenario.situation)),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.questionOf(_index + 1, widget.scenario.turns.length)),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: EnglishSentence(en: turn.partner, bn: turn.partnerBn),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(context.explain(turn.task), style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _text,
          enabled: reply == null,
          minLines: 2,
          maxLines: 6,
          maxLength: 600,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(labelText: l10n.yourReply),
          onChanged: (_) => setState(() {}),
        ),
        if (reply == null) ...[
          AppButton(
            label: _listening ? l10n.stopListening : l10n.speakYourReply,
            icon: _listening ? Icons.stop : Icons.mic,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: _listening ? _input.stop : _speakReply,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.compareReply,
            expand: true,
            onPressed: _listening || _text.text.trim().isEmpty
                ? null
                : () => _send(turn),
          ),
        ] else ...[
          AppSectionTitle(l10n.sampleAnswers),
          for (final sample in turn.samples)
            Row(
              children: [
                Expanded(child: Text(sample)),
                SpeakButton(sample),
              ],
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            reply.phrases.isEmpty
                ? l10n.tryPhrases(turn.keyPhrases.join(', '))
                : l10n.phrasesUsed(reply.phrases.join(', ')),
          ),
          const SizedBox(height: AppSpacing.sm),
          WritingIssueList(text: reply.text, issues: reply.issues),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.actionRetry,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: () => setState(() => _reply = null),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(label: l10n.actionContinue, expand: true, onPressed: _next),
        ],
      ],
    );
  }
}

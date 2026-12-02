import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/speech/speech_output.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/presentation/study_tracker.dart';
import 'package:fluentpath/features/speech_practice/data/speaking_providers.dart';
import 'package:fluentpath/features/speech_practice/data/speech_input.dart';
import 'package:fluentpath/features/speech_practice/domain/speaking_repository.dart';
import 'package:fluentpath/features/speech_practice/domain/transcript_comparison.dart';
import 'package:fluentpath/features/speech_practice/presentation/comparison_view.dart';
import 'package:fluentpath/features/speech_practice/presentation/recording_panel.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Speaking and shadowing practice. In shadowing the sentence is played when it
/// appears and can be replayed before speaking.
class SpeakingScreen extends ConsumerStatefulWidget {
  const SpeakingScreen({
    required this.mode,
    required this.sentences,
    required this.onRetry,
    super.key,
  });

  final SpeakingMode mode;
  final AsyncValue<List<ExampleSentence>> sentences;
  final VoidCallback onRetry;

  @override
  ConsumerState<SpeakingScreen> createState() => _SpeakingScreenState();
}

class _SpeakingScreenState extends ConsumerState<SpeakingScreen> {
  late final StudyTracker _tracker;
  late final SpeechInput _input;
  late final SpeechOutput _speech;
  bool _recording = false;
  final Stopwatch _speaking = Stopwatch();
  int _index = 0;
  int? _played;
  bool _listening = false;
  bool _unavailable = false;
  String _transcript = '';
  TranscriptComparison? _result;

  @override
  void initState() {
    super.initState();
    _tracker = StudyTracker(
      ref,
      widget.mode == SpeakingMode.speaking ? 'speaking' : 'shadowing',
    );
    _input = ref.read(speechInputProvider);
    _speech = ref.read(speechOutputProvider);
  }

  @override
  void dispose() {
    _input.cancel();
    _speech.stop();
    _tracker.close();
    super.dispose();
  }

  Future<void> _start(String expected) async {
    await ref.read(speechOutputProvider).stop();
    final ready = await _input.prepare();
    if (!mounted) return;
    if (!ready) {
      setState(() => _unavailable = true);
      return;
    }
    setState(() {
      _unavailable = false;
      _listening = true;
      _transcript = '';
      _result = null;
    });
    _speaking
      ..reset()
      ..start();
    await _input.listen(
      onText: (text) {
        if (mounted) setState(() => _transcript = text);
      },
      onDone: () => _finished(expected),
    );
  }

  Future<void> _finished(String expected) async {
    _speaking.stop();
    if (!mounted) return;
    final transcript = _transcript.trim();
    final comparison = transcript.isEmpty
        ? null
        : TranscriptComparison.of(expected, transcript);
    setState(() {
      _listening = false;
      _result = comparison;
    });
    if (comparison == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).progressSaveError;
    try {
      final profile = await ref.read(currentProfileProvider.future);
      await ref
          .read(speakingRepositoryProvider)
          .saveAttempt(
            profile.id,
            mode: widget.mode,
            expectedText: expected,
            transcript: transcript,
            comparison: comparison,
            duration: _speaking.elapsed,
          );
      _tracker.didSomething(profile.id);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.mode == SpeakingMode.speaking
              ? l10n.speakingTitle
              : l10n.shadowingTitle,
        ),
      ),
      body: AppAsyncView(
        value: widget.sentences,
        onRetry: widget.onRetry,
        builder: (sentences) => _body(l10n, sentences),
      ),
    );
  }

  Widget _body(AppLocalizations l10n, List<ExampleSentence> sentences) {
    if (_index >= sentences.length) {
      return AppEmptyState(
        icon: Icons.check_circle_outline,
        title: l10n.sessionDone,
        message: l10n.quizDone,
        action: AppButton(
          label: l10n.actionDone,
          onPressed: () async {
            await _tracker.finish();
            if (mounted) await Navigator.of(context).maybePop();
          },
        ),
      );
    }
    final sentence = sentences[_index];
    if (widget.mode == SpeakingMode.shadowing && _played != _index) {
      _played = _index;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(speechOutputProvider).speak(sentence.en);
      });
    }
    return AppPage(
      children: [
        Text(l10n.questionOf(_index + 1, sentences.length)),
        const SizedBox(height: AppSpacing.sm),
        Text(
          widget.mode == SpeakingMode.speaking
              ? l10n.speakingHint
              : l10n.shadowingHint,
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: EnglishSentence(en: sentence.en, bn: sentence.bn),
        ),
        Align(child: SpeakButton(sentence.en, slow: true)),
        AppButton(
          label: _listening ? l10n.stopListening : l10n.startSpeaking,
          icon: _listening ? Icons.stop : Icons.mic,
          expand: true,
          // Android gives the microphone to only one of them at a time.
          onPressed: _listening
              ? _input.stop
              : _recording
              ? null
              : () => _start(sentence.en),
        ),
        const SizedBox(height: AppSpacing.sm),
        RecordingPanel(
          key: ValueKey('recording-$_index'),
          enabled: !_listening,
          onRecordingChanged: (value) => setState(() => _recording = value),
        ),
        if (_unavailable) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.recognitionUnavailable),
        ],
        if (_transcript.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.youSaid(_transcript)),
        ],
        if (_result != null) ...[
          const SizedBox(height: AppSpacing.sm),
          ComparisonView(comparison: _result!),
        ],
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.recognitionNotice,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.nextSentence,
          variant: AppButtonVariant.secondary,
          expand: true,
          onPressed: _listening
              ? null
              : () {
                  setState(() {
                    _index++;
                    _recording = false;
                    _transcript = '';
                    _result = null;
                  });
                  if (_index >= sentences.length) _tracker.finish();
                },
        ),
      ],
    );
  }
}

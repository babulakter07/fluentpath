import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/speech/speech_output.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/practice/presentation/practice_material.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/presentation/study_tracker.dart';
import 'package:fluentpath/features/speech_practice/domain/transcript_comparison.dart';
import 'package:fluentpath/features/speech_practice/presentation/comparison_view.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Dictation: hear a sentence, type it, see the differences.
class ListeningScreen extends ConsumerStatefulWidget {
  const ListeningScreen({super.key});

  @override
  ConsumerState<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends ConsumerState<ListeningScreen> {
  late final StudyTracker _tracker;
  late final SpeechOutput _speech;
  final TextEditingController _answer = TextEditingController();
  TranscriptComparison? _result;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _tracker = StudyTracker(ref, 'listening');
    _speech = ref.read(speechOutputProvider);
  }

  @override
  void dispose() {
    _speech.stop();
    _tracker.close();
    _answer.dispose();
    super.dispose();
  }

  Future<void> _check(String expected) async {
    setState(() => _result = TranscriptComparison.of(expected, _answer.text));
    final profile = await ref.read(currentProfileProvider.future);
    _tracker.didSomething(profile.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.listeningTitle)),
      body: AppAsyncView(
        value: ref.watch(practiceSentencesProvider),
        onRetry: () => ref.invalidate(practiceSentencesProvider),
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
    final result = _result;
    return AppPage(
      children: [
        Text(l10n.questionOf(_index + 1, sentences.length)),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.listeningHint),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SpeakButton(sentence.en),
            SpeakButton(sentence.en, slow: true),
          ],
        ),
        TextField(
          key: ValueKey(_index),
          controller: _answer,
          enabled: result == null,
          autocorrect: false,
          enableSuggestions: false,
          maxLength: 300,
          maxLines: 3,
          minLines: 1,
          decoration: InputDecoration(labelText: l10n.typeWhatYouHear),
          onChanged: (_) => setState(() {}),
        ),
        if (result != null) ...[
          ComparisonView(comparison: result),
          const SizedBox(height: AppSpacing.sm),
          EnglishSentence(en: sentence.en, bn: sentence.bn),
          AppButton(
            label: l10n.actionContinue,
            expand: true,
            onPressed: () {
              setState(() {
                _index++;
                _result = null;
                _answer.clear();
              });
              if (_index >= sentences.length) _tracker.finish();
            },
          ),
        ] else
          AppButton(
            label: l10n.actionCheck,
            expand: true,
            onPressed: _answer.text.trim().isEmpty
                ? null
                : () => _check(sentence.en),
          ),
      ],
    );
  }
}

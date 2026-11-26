import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/speech/speech_output.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

extension ContentLanguage on BuildContext {
  bool get explainsInBangla =>
      Localizations.localeOf(this).languageCode == 'bn';

  /// Explanation text in the learner's explanation language.
  String explain(LocalizedText text) => explainsInBangla ? text.bn : text.en;
}

class SpeakButton extends ConsumerWidget {
  const SpeakButton(this.text, {this.slow = false, super.key});

  final String text;
  final bool slow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: slow ? l10n.speakSlowly : l10n.speak,
      icon: Icon(slow ? Icons.slow_motion_video : Icons.volume_up_outlined),
      onPressed: () async {
        final spoke = await ref
            .read(speechOutputProvider)
            .speak(text, slow: slow);
        if (!spoke && context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.speechUnavailable)));
        }
      },
    );
  }
}

/// An English sentence with audio and, in Bangla mode, its translation.
class EnglishSentence extends StatelessWidget {
  const EnglishSentence({required this.en, required this.bn, super.key});

  final String en;
  final String bn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(en, style: theme.textTheme.bodyLarge),
                if (context.explainsInBangla)
                  Text(
                    bn,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
        SpeakButton(en),
      ],
    );
  }
}

class VocabularyCard extends StatelessWidget {
  const VocabularyCard({required this.entry, this.onTap, super.key});

  final VocabularyEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.word, style: theme.textTheme.titleMedium),
                Text('/${entry.ipa}/ · ${entry.partOfSpeech}'),
                Text(
                  context.explainsInBangla
                      ? entry.meaningBn
                      : entry.definitionEn,
                ),
              ],
            ),
          ),
          SpeakButton(entry.word),
        ],
      ),
    );
  }
}

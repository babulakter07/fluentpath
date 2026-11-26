import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/speech_practice/domain/transcript_comparison.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ComparisonView extends StatelessWidget {
  const ComparisonView({required this.comparison, super.key});

  final TranscriptComparison comparison;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.wordsMatched(comparison.matched, comparison.expected),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final word in comparison.words)
                // Underline and strike-through, so color is not the only cue.
                Text(
                  word.word,
                  semanticsLabel: switch (word.match) {
                    WordMatch.matched => word.word,
                    WordMatch.missing => '${l10n.wordMissing}: ${word.word}',
                    WordMatch.extra => '${l10n.wordExtra}: ${word.word}',
                  },
                  style: switch (word.match) {
                    WordMatch.matched => TextStyle(color: scheme.secondary),
                    WordMatch.missing => TextStyle(
                      color: scheme.error,
                      decoration: TextDecoration.underline,
                    ),
                    WordMatch.extra => TextStyle(
                      color: scheme.onSurfaceVariant,
                      decoration: TextDecoration.lineThrough,
                    ),
                  },
                ),
            ],
          ),
          if (!comparison.isExact) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.comparisonLegend),
          ],
        ],
      ),
    );
  }
}

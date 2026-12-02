import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/writing/domain/writing_checker.dart';
import 'package:fluentpath/features/writing/domain/writing_repository.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

String writingKindLabelFor(AppLocalizations l10n, WritingKind kind) =>
    switch (kind) {
      WritingKind.sentence => l10n.kindSentence,
      WritingKind.paragraph => l10n.kindParagraph,
      WritingKind.story => l10n.kindStory,
      WritingKind.email => l10n.kindEmail,
      WritingKind.professional => l10n.kindProfessional,
    };

/// Shows what the offline checker found, with its limits stated every time.
class WritingIssueList extends StatelessWidget {
  const WritingIssueList({
    required this.text,
    required this.issues,
    this.onApplyAll,
    super.key,
  });

  final String text;
  final List<WritingIssue> issues;
  final VoidCallback? onApplyAll;

  /// The problem with a little text around it, so short matches make sense.
  String _context(WritingIssue issue) {
    final start = (issue.start - 15).clamp(0, text.length);
    final end = (issue.end + 15).clamp(0, text.length);
    return text.substring(start, end).replaceAll('\n', ' ').trim();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          issues.isEmpty ? l10n.noIssuesFound : l10n.issuesFound(issues.length),
          style: theme.textTheme.titleMedium,
        ),
        Text(l10n.checkerLimits, style: theme.textTheme.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        for (final issue in issues)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '“…${_context(issue)}…”',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  Text(
                    l10n.suggestionLine(
                      text.substring(issue.start, issue.end),
                      issue.suggestion,
                    ),
                  ),
                  Text(context.explain(issue.explanation)),
                ],
              ),
            ),
          ),
        if (issues.isNotEmpty && onApplyAll != null)
          AppButton(
            label: l10n.applySuggestions,
            variant: AppButtonVariant.text,
            onPressed: onApplyAll,
          ),
      ],
    );
  }
}

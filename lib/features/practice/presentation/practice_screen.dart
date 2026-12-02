import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class PracticeItem {
  const PracticeItem(this.icon, this.title, this.onTap);

  final IconData icon;
  final String Function(AppLocalizations l10n) title;
  final VoidCallback onTap;
}

class PracticeSection {
  const PracticeSection(this.title, this.items);

  final String Function(AppLocalizations l10n) title;
  final List<PracticeItem> items;
}

/// Everything to practise, grouped by skill.
class PracticeScreen extends StatelessWidget {
  const PracticeScreen({required this.sections, super.key});

  final List<PracticeSection> sections;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPractice)),
      body: AppPage(
        children: [
          for (final section in sections) ...[
            AppSectionTitle(section.title(l10n)),
            LayoutBuilder(
              builder: (context, constraints) {
                // One column with very large text, so labels are not squeezed.
                final large = MediaQuery.textScalerOf(context).scale(10) > 14;
                final columns = large ? 1 : 2;
                final width =
                    (constraints.maxWidth - AppSpacing.sm * (columns - 1)) /
                    columns;
                return Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final item in section.items)
                      SizedBox(width: width, child: _Tile(item)),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.item);

  final PracticeItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: item.onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 88),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              foregroundColor: theme.colorScheme.onPrimaryContainer,
              child: Icon(item.icon),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              item.title(AppLocalizations.of(context)),
              style: theme.textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}

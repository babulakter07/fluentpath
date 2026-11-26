import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class PracticeItem {
  const PracticeItem(this.icon, this.title, this.onTap);

  final IconData icon;
  final String Function(AppLocalizations l10n) title;
  final VoidCallback onTap;
}

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({required this.items, super.key});

  final List<PracticeItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPractice)),
      body: AppPage(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                onTap: item.onTap,
                child: Row(
                  children: [
                    Icon(item.icon),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        item.title(l10n),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

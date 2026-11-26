import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Phase 1 shell. The dashboard arrives in Phase 3; no sample data is shown.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('FluentPath')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeWelcomeTitle,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(l10n.tagline, style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppEmptyState(
                icon: Icons.route_outlined,
                title: l10n.homeEmptyTitle,
                message: l10n.homeEmptyMessage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

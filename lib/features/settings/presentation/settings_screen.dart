import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:fluentpath/features/settings/presentation/settings_controller.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    required this.onOpenReminders,
    required this.onOpenBackup,
    required this.onOpenAbout,
    super.key,
  });

  final VoidCallback onOpenReminders;
  final VoidCallback onOpenBackup;
  final VoidCallback onOpenAbout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    Future<void> save(Future<bool> result) async {
      if (await result || !context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.settingsSaveError)));
    }

    final themeLabels = {
      AppThemePreference.system: l10n.themeSystem,
      AppThemePreference.light: l10n.themeLight,
      AppThemePreference.dark: l10n.themeDark,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined),
                      title: Text(l10n.remindersTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: onOpenReminders,
                    ),
                    ListTile(
                      leading: const Icon(Icons.backup_outlined),
                      title: Text(l10n.backupTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: onOpenBackup,
                    ),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(l10n.aboutTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: onOpenAbout,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.settingsAppearance, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: RadioGroup<AppThemePreference>(
                  groupValue: settings.theme,
                  onChanged: (value) {
                    if (value != null) save(controller.setTheme(value));
                  },
                  child: Column(
                    children: [
                      for (final option in AppThemePreference.values)
                        RadioListTile<AppThemePreference>(
                          value: option,
                          title: Text(themeLabels[option]!),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.settingsExplanationLanguage,
                style: theme.textTheme.titleMedium,
              ),
              Text(
                l10n.settingsExplanationLanguageHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: RadioGroup<ExplanationLanguage>(
                  groupValue: settings.explanationLanguage,
                  onChanged: (value) {
                    if (value != null) {
                      save(controller.setExplanationLanguage(value));
                    }
                  },
                  child: Column(
                    children: [
                      for (final option in ExplanationLanguage.values)
                        RadioListTile<ExplanationLanguage>(
                          value: option,
                          title: Text(option.nativeName),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

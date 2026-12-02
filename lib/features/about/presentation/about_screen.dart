import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/about/domain/app_info.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// About the app and its developer: version, profession and an email address
/// for feedback. The address is copied, so no mail app is needed.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: AppPage(
        children: [
          AppCard(
            child: Column(
              children: [
                Icon(Icons.school_outlined, size: 48, color: scheme.primary),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  // The name under the launcher icon.
                  'Learn English',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  l10n.aboutVersion(AppInfo.version, AppInfo.buildNumber),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.aboutTagline, textAlign: TextAlign.center),
              ],
            ),
          ),
          AppSectionTitle(l10n.aboutDeveloper),
          AppCard(
            child: Row(
              children: [
                const ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 28,
                    child: Text(DeveloperInfo.initials),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DeveloperInfo.name,
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(l10n.aboutRole),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AppSectionTitle(l10n.aboutContact),
          Text(l10n.aboutFeedback),
          const SizedBox(height: AppSpacing.sm),
          _CopyTile(
            icon: Icons.email_outlined,
            label: l10n.aboutEmail,
            value: DeveloperInfo.email,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.aboutTapToCopy,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _CopyTile extends StatelessWidget {
  const _CopyTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
      trailing: const Icon(Icons.copy, size: 18),
      onTap: () async {
        final messenger = ScaffoldMessenger.of(context);
        await Clipboard.setData(ClipboardData(text: value));
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.aboutCopied(label))),
        );
      },
    );
  }
}

import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.onOpenSettings, super.key});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.settingsTitle,
            onPressed: onOpenSettings,
          ),
        ],
      ),
      body: AppEmptyState(
        icon: Icons.person_outline,
        title: l10n.profileEmptyTitle,
        message: l10n.profileEmptyMessage,
      ),
    );
  }
}

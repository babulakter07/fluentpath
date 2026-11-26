import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPractice)),
      body: AppEmptyState(
        icon: Icons.fitness_center_outlined,
        title: l10n.practiceEmptyTitle,
        message: l10n.practiceEmptyMessage,
      ),
    );
  }
}

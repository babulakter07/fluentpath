import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class AiTutorScreen extends StatelessWidget {
  const AiTutorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navAiTutor)),
      body: AppEmptyState(
        icon: Icons.forum_outlined,
        title: l10n.aiTutorEmptyTitle,
        message: l10n.aiTutorEmptyMessage,
      ),
    );
  }
}

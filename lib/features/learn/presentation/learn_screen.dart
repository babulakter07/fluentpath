import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navLearn)),
      body: AppEmptyState(
        icon: Icons.menu_book_outlined,
        title: l10n.learnEmptyTitle,
        message: l10n.learnEmptyMessage,
      ),
    );
  }
}

import 'package:fluentpath/core/design_system/widgets/app_button.dart';
import 'package:fluentpath/core/design_system/widgets/app_empty_state.dart';
import 'package:material_ui/material_ui.dart';

class AppErrorState extends StatelessWidget {
  const AppErrorState({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.error_outline,
      iconColor: Theme.of(context).colorScheme.error,
      title: title,
      message: message,
      action: AppButton(label: actionLabel, onPressed: onAction),
    );
  }
}

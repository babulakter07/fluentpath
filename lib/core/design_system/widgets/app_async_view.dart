import 'package:fluentpath/core/design_system/widgets/app_error_state.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Loading, error with retry, or data. Keeps showing old data while reloading.
class AppAsyncView<T> extends StatelessWidget {
  const AppAsyncView({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return value.when(
      skipLoadingOnReload: true,
      data: builder,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => AppErrorState(
        title: l10n.loadErrorTitle,
        message: l10n.loadErrorMessage,
        actionLabel: l10n.actionRetry,
        onAction: onRetry,
      ),
    );
  }
}

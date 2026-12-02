import 'package:fluentpath/app/lifecycle/app_lifecycle_sync.dart';
import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Work that must succeed before any screen is shown. Writing to the database
/// forces it to open, so creation or migration failures surface here. Bundled
/// content is then imported if the app ships a newer version.
final appStartupProvider = FutureProvider<void>((ref) async {
  final metadata = ref.watch(databaseMetadataRepositoryProvider);
  final content = ref.watch(contentSynchronizerProvider);
  await metadata.recordLaunch(DateTime.now());
  await content.synchronize();
  // Loaded before the first screen so routing knows whether to onboard.
  await ref.read(activeProfileProvider.future);
});

class AppStartupGate extends ConsumerWidget {
  const AppStartupGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(appStartupProvider)
        .when(
          skipLoadingOnRefresh: false,
          data: (_) => AppLifecycleSync(child: child),
          loading: () => _StartupLoading(message: l10n.startupLoading),
          error: (_, _) => Scaffold(
            body: SafeArea(
              child: AppErrorState(
                title: l10n.startupErrorTitle,
                message: l10n.startupErrorMessage,
                actionLabel: l10n.actionRetry,
                onAction: () => ref
                  // A connection that failed to open cannot be reused.
                  ..invalidate(appDatabaseProvider)
                  ..invalidate(appStartupProvider),
              ),
            ),
          ),
        );
  }
}

class _StartupLoading extends StatelessWidget {
  const _StartupLoading({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        // Scrolls rather than overflowing with very large text.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'FluentPath',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.md),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

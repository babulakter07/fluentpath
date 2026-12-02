import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/backup/data/backup_providers.dart';
import 'package:fluentpath/features/backup/domain/backup_repository.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({this.onRestored, super.key});

  final VoidCallback? onRestored;

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;
  bool _exporting = false;

  Future<void> _run(Future<String?> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    String? message;
    try {
      message = await action();
    } on BackupException catch (error) {
      message = switch (error.problem) {
        BackupProblem.notABackup => l10n.backupNotABackup,
        BackupProblem.tooNew => l10n.backupTooNew,
        BackupProblem.damaged => l10n.backupDamaged,
        BackupProblem.unknownContent => l10n.backupUnknownContent,
      };
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      message = l10n.backupFailed;
    }
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _exporting = false;
      });
    }
  }

  Future<String?> _export() async {
    final l10n = AppLocalizations.of(context);
    final files = ref.read(backupFilesProvider);
    final content = await ref.read(backupRepositoryProvider).export();
    final saved = await files.save(
      'fluentpath-backup-${localDateKey(DateTime.now())}.json',
      content,
    );
    return saved ? l10n.backupSaved : null;
  }

  Future<String?> _restore() async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(backupRepositoryProvider);
    final revision = ref.read(learnerDataRevisionProvider.notifier);
    final content = await ref.read(backupFilesProvider).open();
    if (content == null) return null;
    final summary = repository.inspect(content);
    if (!mounted) return null;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.restoreConfirmTitle,
      message: l10n.restoreConfirmMessage(
        summary.profileNames.join(', '),
        localDateKey(summary.createdAt),
        summary.lessonsCompleted,
        summary.wordsInReview,
      ),
      confirmLabel: l10n.restoreAction,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (!confirmed) return null;
    await repository.restore(content);
    revision.bump();
    // Wait for the restored profile, or the router would still see none.
    if (mounted) await ref.read(activeProfileProvider.future);
    if (mounted) widget.onRestored?.call();
    return l10n.restoreDone;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupTitle)),
      body: AppPage(
        children: [
          Text(l10n.backupExplanation),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.backupExport,
            icon: Icons.upload_file,
            expand: true,
            isLoading: _exporting,
            onPressed: _busy
                ? null
                : () {
                    _exporting = true;
                    _run(_export);
                  },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.backupImport,
            icon: Icons.settings_backup_restore,
            variant: AppButtonVariant.secondary,
            expand: true,
            onPressed: _busy ? null : () => _run(_restore),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.backupPrivacy,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

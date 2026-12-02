import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/writing/data/writing_providers.dart';
import 'package:fluentpath/features/writing/domain/writing_prompt.dart';
import 'package:fluentpath/features/writing/domain/writing_repository.dart';
import 'package:fluentpath/features/writing/presentation/writing_editor_screen.dart';
import 'package:fluentpath/features/writing/presentation/writing_issue_list.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class _Studio {
  const _Studio(this.level, this.prompts, this.history, this.words, this.goal);

  final String level;
  final List<WritingPrompt> prompts;
  final List<WritingEntry> history;
  final int words;
  final int goal;
}

final _studioProvider = FutureProvider.autoDispose<_Studio>((ref) async {
  ref.watch(learnerDataRevisionProvider);
  final profile = await ref.watch(currentProfileProvider.future);
  final repository = ref.watch(writingRepositoryProvider);
  final prompts = await ref.watch(writingPromptsProvider.future);
  final now = DateTime.now();
  final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  return _Studio(
    profile.levelCode,
    prompts,
    await repository.history(profile.id),
    await repository.wordsSince(profile.id, monday),
    await repository.weeklyWordGoal(profile.id),
  );
});

class WritingScreen extends ConsumerWidget {
  const WritingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.writingTitle)),
      body: AppAsyncView(
        value: ref.watch(_studioProvider),
        onRetry: () => ref.invalidate(_studioProvider),
        builder: (studio) => _content(context, ref, studio),
      ),
    );
  }

  void _open(BuildContext context, WritingPrompt? prompt) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WritingEditorScreen(prompt: prompt),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, _Studio studio) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final unlocked = studio.prompts
        .where(
          (prompt) =>
              LevelProgression.isUnlocked(prompt.levelCode, studio.level),
        )
        .toList()
        // The learner's own level first.
        .reversed;
    return AppPage(
      children: [
        AppCard(
          onTap: () => _editGoal(context, ref, studio.goal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.writingGoalTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              AppProgressIndicator(
                value: studio.words / studio.goal,
                semanticsLabel: l10n.writingGoalTitle,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.writingGoalProgress(studio.words, studio.goal)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.freeWriting,
          icon: Icons.edit_outlined,
          expand: true,
          onPressed: () => _open(context, null),
        ),
        AppSectionTitle(l10n.writingPromptsTitle),
        for (final prompt in unlocked)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                onTap: () => _open(context, prompt),
                title: Text(context.explain(prompt.title)),
                subtitle: Text(
                  '${prompt.levelCode} · '
                  '${writingKindLabelFor(l10n, prompt.kind)} · '
                  '${l10n.minimumWords(prompt.minimumWords)}',
                ),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ),
        if (studio.history.isNotEmpty) ...[
          AppSectionTitle(l10n.writingHistoryTitle),
          for (final entry in studio.history)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: Text(
                    entry.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${localDateKey(entry.updatedAt)} · '
                    '${writingKindLabelFor(l10n, entry.kind)} · '
                    '${l10n.issuesFound(entry.issueCount)}',
                  ),
                  trailing: IconButton(
                    tooltip: l10n.actionDelete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, ref, entry.id),
                  ),
                  onTap: () => _read(context, entry),
                ),
              ),
            ),
        ],
      ],
    );
  }

  void _read(BuildContext context, WritingEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: SizedBox(
          width: double.infinity,
          child: SelectableText(entry.body),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, int id) async {
    final l10n = AppLocalizations.of(context);
    final revision = ref.read(learnerDataRevisionProvider.notifier);
    final repository = ref.read(writingRepositoryProvider);
    final profile = await ref.read(currentProfileProvider.future);
    if (!context.mounted) return;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteWritingTitle,
      message: l10n.deleteWritingMessage,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (!confirmed) return;
    await repository.delete(profile.id, id);
    revision.bump();
  }

  Future<void> _editGoal(BuildContext context, WidgetRef ref, int goal) async {
    final l10n = AppLocalizations.of(context);
    final revision = ref.read(learnerDataRevisionProvider.notifier);
    final repository = ref.read(writingRepositoryProvider);
    final profile = await ref.read(currentProfileProvider.future);
    if (!context.mounted) return;
    final chosen = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.writingGoalTitle),
        children: [
          for (final option in {50, 150, 300, 500, 1000, goal}.toList()..sort())
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(option),
              child: Text(l10n.wordsPerWeek(option)),
            ),
        ],
      ),
    );
    if (chosen == null) return;
    await repository.setWeeklyWordGoal(profile.id, chosen);
    revision.bump();
  }
}

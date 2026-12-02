import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/home/presentation/dashboard.dart';
import 'package:fluentpath/features/profile/data/profile_providers.dart';
import 'package:fluentpath/features/profile/domain/learner_profile.dart';
import 'package:fluentpath/features/profile/presentation/goal_fields.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/activity_repository.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/progress/presentation/labels.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({required this.onOpenSettings, super.key});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      body: AppAsyncView(
        value: ref.watch(dashboardProvider),
        onRetry: () => ref.invalidate(dashboardProvider),
        builder: (data) => _content(context, ref, data),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, Dashboard data) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vocabulary = data.vocabulary;
    final weekMinutes =
        data.week.fold<int>(0, (total, day) => total + day.seconds) ~/ 60;

    return AppPage(
      children: [
        Text(data.profile.displayName, style: theme.textTheme.headlineMedium),
        Text(l10n.currentLevel(data.profile.levelCode)),
        Text('${l10n.streakDays(data.streakDays)} · ${data.xp} XP'),
        AppSectionTitle(l10n.weekStudy(weekMinutes)),
        _WeekChart(week: data.week),
        AppSectionTitle(l10n.statistics),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.statLessons(data.completedInLevel, data.lessons.length),
              ),
              Text(l10n.statWords(vocabulary.inReview, vocabulary.mastered)),
              Text(
                vocabulary.reviews == 0
                    ? l10n.statNoReviews
                    : l10n.statRetention(
                        (vocabulary.remembered * 100 / vocabulary.reviews)
                            .round(),
                        vocabulary.reviews,
                      ),
              ),
              Text(l10n.statMistakes(data.openMistakes)),
              for (final skill in data.skills)
                Text(
                  l10n.statSkill(
                    skillLabel(l10n, skill.skill),
                    (skill.share * 100).round(),
                    skill.total,
                  ),
                ),
            ],
          ),
        ),
        AppSectionTitle(l10n.achievementsTitle),
        for (final achievement in achievements)
          ListTile(
            leading: Icon(
              data.achievements.contains(achievement.code)
                  ? Icons.emoji_events
                  : Icons.lock_outline,
              semanticLabel: data.achievements.contains(achievement.code)
                  ? l10n.statusDone
                  : l10n.statusNotDone,
            ),
            title: Text(achievementLabel(l10n, achievement.code)),
          ),
        AppSectionTitle(l10n.goalsTitle),
        Text(
          [for (final goal in data.profile.goals) goalLabel(l10n, goal)]
              .join(', '),
        ),
        Text(l10n.minutesValue(data.profile.dailyStudyMinutes)),
        AppButton(
          label: l10n.editGoals,
          variant: AppButtonVariant.secondary,
          onPressed: () => _editGoals(context, data.profile),
        ),
        AppSectionTitle(l10n.privacyTitle),
        Text(l10n.privacyText),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.deleteHistory,
          variant: AppButtonVariant.text,
          onPressed: () => _confirm(
            context,
            ref,
            l10n.deleteHistory,
            l10n.deleteHistoryMessage,
            () => ref
                .read(activityRepositoryProvider)
                .clearHistory(data.profile.id),
          ),
        ),
        AppButton(
          label: l10n.deleteProfile,
          variant: AppButtonVariant.text,
          onPressed: () => _confirm(
            context,
            ref,
            l10n.deleteProfile,
            l10n.deleteProfileMessage,
            () => ref.read(profileRepositoryProvider).delete(data.profile.id),
          ),
        ),
      ],
    );
  }

  Future<void> _confirm(
    BuildContext context,
    WidgetRef ref,
    String title,
    String message,
    Future<void> Function() action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final revision = ref.read(learnerDataRevisionProvider.notifier);
    final confirmed = await showAppConfirmDialog(
      context,
      title: title,
      message: message,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (!confirmed) return;
    await action();
    revision.bump();
  }

  Future<void> _editGoals(BuildContext context, LearnerProfile profile) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _GoalEditor(profile: profile),
    );
  }
}

class _GoalEditor extends ConsumerStatefulWidget {
  const _GoalEditor({required this.profile});

  final LearnerProfile profile;

  @override
  ConsumerState<_GoalEditor> createState() => _GoalEditorState();
}

class _GoalEditorState extends ConsumerState<_GoalEditor> {
  late Set<LearningGoal> _goals = widget.profile.goals;
  late int _minutes = widget.profile.dailyStudyMinutes;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        GoalPicker(
          selected: _goals,
          onChanged: (goals) => setState(() => _goals = goals),
        ),
        DailyTimePicker(
          minutes: _minutes,
          onChanged: (minutes) => setState(() => _minutes = minutes),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.actionSave,
          onPressed: _goals.isEmpty || _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  await ref
                      .read(profileRepositoryProvider)
                      .updatePreferences(
                        widget.profile.id,
                        dailyStudyMinutes: _minutes,
                        goals: _goals,
                      );
                  ref.read(learnerDataRevisionProvider.notifier).bump();
                  if (context.mounted) Navigator.of(context).pop();
                },
        ),
      ],
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.week});

  final List<DayStudy> week;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final minutes = [for (final day in week) day.seconds / 60];
    return Semantics(
      label: [for (final day in week) '${day.localDate}: ${day.seconds ~/ 60}']
          .join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: 160,
          child: BarChart(
            BarChartData(
              maxY: max(5, minutes.reduce(max)).toDouble(),
              minY: 0,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: true, reservedSize: 36),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    // Day of month.
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(week[value.toInt()].localDate.substring(8)),
                    ),
                  ),
                ),
              ),
              barGroups: [
                for (final (index, value) in minutes.indexed)
                  BarChartGroupData(
                    x: index,
                    barRods: [BarChartRodData(toY: value, color: color)],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

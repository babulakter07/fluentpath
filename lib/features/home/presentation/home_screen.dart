import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/home/presentation/dashboard.dart';
import 'package:fluentpath/features/progress/domain/daily_challenges.dart';
import 'package:fluentpath/features/progress/domain/recommendation_engine.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/progress/presentation/labels.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class HomeActions {
  const HomeActions({
    required this.openLesson,
    required this.openReview,
    required this.openMistakes,
    required this.openListening,
    required this.openPractice,
    required this.openDailyChallenge,
    required this.openLevelTest,
    required this.openWeeklyTest,
  });

  final ValueChanged<String> openLesson;
  final VoidCallback openReview;
  final VoidCallback openMistakes;
  final VoidCallback openListening;
  final VoidCallback openPractice;
  final VoidCallback openDailyChallenge;
  final VoidCallback openLevelTest;
  final VoidCallback openWeeklyTest;
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({required this.actions, super.key});

  final HomeActions actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('FluentPath')),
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
    final goalSeconds = data.profile.dailyStudyMinutes * 60;
    final next = data.recommendations
        .where(
          (item) =>
              item.kind == RecommendationKind.continueLesson ||
              item.kind == RecommendationKind.nextLesson,
        )
        .firstOrNull;
    final nextLesson = data.lessonById(next?.lessonId);
    final word = data.wordOfTheDay;

    return AppPage(
      children: [
        Text(
          l10n.greeting(data.profile.displayName),
          style: theme.textTheme.headlineMedium,
        ),
        Text(l10n.currentLevel(data.profile.levelCode)),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.todayGoal, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              AppProgressIndicator(
                value: data.todaySeconds / goalSeconds,
                semanticsLabel: l10n.todayGoal,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.goalProgress(
                  data.todaySeconds ~/ 60,
                  data.profile.dailyStudyMinutes,
                ),
              ),
              Text('${l10n.streakDays(data.streakDays)} · ${data.xp} XP'),
            ],
          ),
        ),
        if (data.canAdvance) ...[
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.levelReady(data.profile.levelCode)),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: l10n.takeLevelTest(
                    LevelProgression.nextLevel(data.profile.levelCode)!,
                  ),
                  onPressed: actions.openLevelTest,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.today_outlined),
                title: Text(l10n.dailyChallenge),
                subtitle: Text(
                  l10n.challengesDone(
                    data.challengesDone.length,
                    ChallengeKind.values.length,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: actions.openDailyChallenge,
              ),
              ListTile(
                leading: Icon(
                  data.weeklyTestDone
                      ? Icons.check_circle
                      : Icons.assignment_outlined,
                  semanticLabel: data.weeklyTestDone ? l10n.statusDone : null,
                ),
                title: Text(l10n.weeklyTitle),
                subtitle: Text(
                  l10n.weeklyGoalDays(
                    data.studyDaysThisWeek,
                    weeklyStudyDayGoal,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: actions.openWeeklyTest,
              ),
            ],
          ),
        ),
        if (nextLesson != null) ...[
          AppSectionTitle(l10n.continueLearning),
          AppCard(
            onTap: () => actions.openLesson(nextLesson.id),
            child: Row(
              children: [
                const Icon(Icons.play_circle_outline),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    context.explain(nextLesson.title),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (data.recommendations.any((item) => item != next)) ...[
          AppSectionTitle(l10n.recommended),
          for (final item in data.recommendations)
            if (item != next)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  onTap: () => _open(item),
                  child: Text(_describe(context, l10n, data, item)),
                ),
              ),
        ],
        if (word != null) ...[
          AppSectionTitle(l10n.wordOfTheDay),
          VocabularyCard(entry: word),
        ],
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: l10n.listeningTitle,
          icon: Icons.headphones,
          variant: AppButtonVariant.secondary,
          expand: true,
          onPressed: actions.openListening,
        ),
      ],
    );
  }

  void _open(Recommendation item) {
    switch (item.kind) {
      case RecommendationKind.reviewVocabulary:
        actions.openReview();
      case RecommendationKind.reviseMistakes:
        actions.openMistakes();
      case RecommendationKind.practiseListening:
        actions.openListening();
      case RecommendationKind.weakSkill:
        actions.openPractice();
      case RecommendationKind.continueLesson ||
          RecommendationKind.nextLesson ||
          RecommendationKind.retryLesson:
        actions.openLesson(item.lessonId!);
    }
  }

  String _describe(
    BuildContext context,
    AppLocalizations l10n,
    Dashboard data,
    Recommendation item,
  ) {
    final lesson = data.lessonById(item.lessonId);
    final title = lesson == null ? '' : context.explain(lesson.title);
    return switch (item.kind) {
      RecommendationKind.reviewVocabulary => l10n.recReview(item.count!),
      RecommendationKind.reviseMistakes => l10n.recMistakes(item.count!),
      RecommendationKind.continueLesson ||
      RecommendationKind.nextLesson => title,
      RecommendationKind.retryLesson => l10n.recRetry(title),
      RecommendationKind.weakSkill => l10n.recWeakSkill(
        skillLabel(l10n, item.skill!),
      ),
      RecommendationKind.practiseListening => l10n.recListening,
    };
  }
}

import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/progress_providers.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class _Catalog {
  const _Catalog({
    required this.learnerLevel,
    required this.levels,
    required this.lessons,
    required this.progress,
    required this.topics,
  });

  final String learnerLevel;
  final List<LearningLevel> levels;
  final Map<String, List<LessonSummary>> lessons;
  final Map<String, LessonProgress> progress;
  final List<GrammarTopic> topics;
}

final _catalogProvider = FutureProvider<_Catalog>((ref) async {
  ref.watch(learnerDataRevisionProvider);
  final profile = await ref.watch(currentProfileProvider.future);
  final content = ref.watch(contentRepositoryProvider);
  final levels = await content.levels();
  final progress = await ref
      .watch(progressRepositoryProvider)
      .lessonProgress(profile.id);
  return _Catalog(
    learnerLevel: profile.levelCode,
    levels: levels,
    lessons: {
      for (final level in levels)
        level.code: await content.lessonsForLevel(level.code),
    },
    progress: {for (final item in progress) item.lessonId: item},
    topics: await content.grammarTopics(),
  );
});

class LearnScreen extends ConsumerWidget {
  const LearnScreen({
    required this.onOpenLesson,
    required this.vocabularyTab,
    super.key,
  });

  final ValueChanged<String> onOpenLesson;

  /// Supplied by the app so this feature does not depend on vocabulary UI.
  final Widget vocabularyTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(_catalogProvider);
    void retry() => ref.invalidate(_catalogProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navLearn),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.tabLessons),
              Tab(text: l10n.skillGrammar),
              Tab(text: l10n.skillVocabulary),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            AppAsyncView(
              value: catalog,
              onRetry: retry,
              builder: (data) => _lessons(context, data),
            ),
            AppAsyncView(
              value: catalog,
              onRetry: retry,
              builder: (data) => _grammar(context, data),
            ),
            vocabularyTab,
          ],
        ),
      ),
    );
  }

  Widget _lessons(BuildContext context, _Catalog data) {
    return AppPage(
      children: [
        for (final level in data.levels)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _level(context, data, level),
          ),
      ],
    );
  }

  Widget _level(BuildContext context, _Catalog data, LearningLevel level) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = Text(
      '${level.code} · ${context.explain(level.title)}',
      style: theme.textTheme.titleMedium,
    );
    if (!LevelProgression.isUnlocked(level.code, data.learnerLevel)) {
      return AppCard(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.lock_outline),
          title: title,
          subtitle: Text(l10n.levelLocked),
        ),
      );
    }
    final lessons = data.lessons[level.code]!;
    final completed = lessons
        .where(
          (lesson) =>
              data.progress[lesson.id]?.status == LessonStatus.completed,
        )
        .length;
    return AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        // Keeps open and closed levels as the list scrolls.
        key: PageStorageKey(level.code),
        initiallyExpanded: level.code == data.learnerLevel,
        shape: const Border(),
        title: title,
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.lessonsCompletedOf(completed, lessons.length)),
            const SizedBox(height: AppSpacing.xs),
            AppProgressIndicator(
              value: lessons.isEmpty ? 0 : completed / lessons.length,
              semanticsLabel: l10n.lessonsCompletedOf(
                completed,
                lessons.length,
              ),
            ),
          ],
        ),
        childrenPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        children: [
          for (final lesson in lessons)
            _lessonTile(
              context,
              title: lesson.title,
              subtitle:
                  '${context.explain(lesson.description)}\n'
                  '${l10n.minutesValue(lesson.estimatedMinutes)}',
              progress: data.progress[lesson.id],
              onTap: () => onOpenLesson(lesson.id),
            ),
        ],
      ),
    );
  }

  Widget _lessonTile(
    BuildContext context, {
    required LocalizedText title,
    required String subtitle,
    required LessonProgress? progress,
    required VoidCallback onTap,
  }) {
    final completed = progress?.status == LessonStatus.completed;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(
            completed
                ? Icons.check_circle
                : progress != null
                ? Icons.timelapse
                : Icons.circle_outlined,
            semanticLabel: completed
                ? l10n.statusCompleted
                : progress != null
                ? l10n.statusInProgress
                : l10n.statusNotStarted,
          ),
          title: Text(context.explain(title)),
          subtitle: Text(
            completed ? '$subtitle · ${progress!.bestScorePercent}%' : subtitle,
          ),
        ),
      ),
    );
  }

  Widget _grammar(BuildContext context, _Catalog data) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      children: [
        for (final topic in data.topics)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${topic.levelCode} · ${context.explain(topic.title)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(context.explain(topic.summary)),
                  if (LevelProgression.isUnlocked(
                    topic.levelCode,
                    data.learnerLevel,
                  ))
                    for (final id in topic.lessonIds)
                      AppButton(
                        label: l10n.openLesson,
                        variant: AppButtonVariant.text,
                        onPressed: () => onOpenLesson(id),
                      )
                  else
                    Text(l10n.levelLocked),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

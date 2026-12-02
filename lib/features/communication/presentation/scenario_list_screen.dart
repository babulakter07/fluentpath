import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/communication/data/scenario_providers.dart';
import 'package:fluentpath/features/communication/domain/scenario.dart';
import 'package:fluentpath/features/communication/presentation/scenario_screen.dart';
import 'package:fluentpath/features/content/presentation/content_widgets.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class _Scenarios {
  const _Scenarios(this.items, this.level, this.done);

  final List<Scenario> items;
  final String level;
  final Set<String> done;
}

final _listProvider = FutureProvider.autoDispose<_Scenarios>((ref) async {
  ref.watch(learnerDataRevisionProvider);
  final profile = await ref.watch(currentProfileProvider.future);
  return _Scenarios(
    await ref.watch(scenariosProvider.future),
    profile.levelCode,
    await ref
        .watch(activityRepositoryProvider)
        .earnedSources(profile.id, 'scenario:'),
  );
});

String categoryLabel(AppLocalizations l10n, ScenarioCategory category) =>
    switch (category) {
      ScenarioCategory.daily => l10n.categoryDaily,
      ScenarioCategory.selfIntroduction => l10n.categorySelfIntroduction,
      ScenarioCategory.hrInterview => l10n.categoryHrInterview,
      ScenarioCategory.office => l10n.categoryOffice,
      ScenarioCategory.meeting => l10n.categoryMeeting,
      ScenarioCategory.projectExplanation => l10n.categoryProject,
      ScenarioCategory.presentation => l10n.categoryPresentation,
      ScenarioCategory.clientCommunication => l10n.categoryClient,
    };

/// Everyday conversations, or Career English.
///
/// Every scenario is open at any level: a job interview does not wait. The
/// level shown tells the learner how hard it is.
class ScenarioListScreen extends ConsumerWidget {
  const ScenarioListScreen({required this.career, super.key});

  final bool career;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(career ? l10n.careerTitle : l10n.conversationTitle),
      ),
      body: AppAsyncView(
        value: ref.watch(_listProvider),
        onRetry: () => ref.invalidate(_listProvider),
        builder: (data) => AppPage(
          children: [
            Text(l10n.scenarioIntro),
            const SizedBox(height: AppSpacing.md),
            for (final scenario in data.items)
              if (scenario.category.isCareer == career)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: Icon(
                        data.done.contains('scenario:${scenario.id}')
                            ? Icons.check_circle
                            : Icons.forum_outlined,
                        semanticLabel:
                            data.done.contains('scenario:${scenario.id}')
                            ? l10n.statusDone
                            : null,
                      ),
                      title: Text(context.explain(scenario.title)),
                      subtitle: Text(
                        '${scenario.levelCode} · '
                        '${categoryLabel(l10n, scenario.category)}'
                        '${LevelProgression.isUnlocked(scenario.levelCode, data.level) ? '' : ' · ${l10n.aboveYourLevel}'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ScenarioScreen(scenario: scenario),
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

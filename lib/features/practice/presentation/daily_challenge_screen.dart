import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/home/presentation/dashboard.dart';
import 'package:fluentpath/features/progress/domain/daily_challenges.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DailyChallengeScreen extends ConsumerWidget {
  const DailyChallengeScreen({required this.onOpen, super.key});

  final ValueChanged<ChallengeKind> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    String label(ChallengeKind kind) => switch (kind) {
      ChallengeKind.vocabulary => l10n.challengeVocabulary,
      ChallengeKind.grammar => l10n.challengeGrammar,
      ChallengeKind.listening => l10n.challengeListening,
      ChallengeKind.speaking => l10n.challengeSpeaking,
      ChallengeKind.writing => l10n.challengeWriting,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.dailyChallenge)),
      body: AppAsyncView(
        value: ref.watch(dashboardProvider),
        onRetry: () => ref.invalidate(dashboardProvider),
        builder: (data) => AppPage(
          children: [
            Text(
              l10n.challengesDone(
                data.challengesDone.length,
                ChallengeKind.values.length,
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppProgressIndicator(
              value: data.challengesDone.length / ChallengeKind.values.length,
              semanticsLabel: l10n.dailyChallenge,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final kind in ChallengeKind.values)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: Icon(
                      data.challengesDone.contains(kind)
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      semanticLabel: data.challengesDone.contains(kind)
                          ? l10n.statusDone
                          : l10n.statusNotDone,
                    ),
                    title: Text(label(kind)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => onOpen(kind),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

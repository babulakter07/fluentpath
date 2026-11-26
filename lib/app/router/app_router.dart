import 'package:fluentpath/app/router/app_routes.dart';
import 'package:fluentpath/app/shell/app_shell.dart';
import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/ai_tutor/presentation/ai_tutor_screen.dart';
import 'package:fluentpath/features/home/presentation/home_screen.dart';
import 'package:fluentpath/features/learn/presentation/learn_screen.dart';
import 'package:fluentpath/features/lessons/presentation/lesson_screen.dart';
import 'package:fluentpath/features/onboarding/presentation/onboarding_screen.dart';
import 'package:fluentpath/features/practice/presentation/listening_screen.dart';
import 'package:fluentpath/features/practice/presentation/practice_material.dart';
import 'package:fluentpath/features/practice/presentation/practice_screen.dart';
import 'package:fluentpath/features/practice/presentation/revision_quiz_screen.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/profile/presentation/profile_screen.dart';
import 'package:fluentpath/features/settings/presentation/settings_screen.dart';
import 'package:fluentpath/features/speech_practice/domain/speaking_repository.dart';
import 'package:fluentpath/features/speech_practice/presentation/speaking_screen.dart';
import 'package:fluentpath/features/vocabulary/presentation/flashcards_screen.dart';
import 'package:fluentpath/features/vocabulary/presentation/vocabulary_browser.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final profileChanged = ValueNotifier<int>(0);
  ref.listen(activeProfileProvider, (_, _) => profileChanged.value++);
  final router = createAppRouter(
    refreshListenable: profileChanged,
    // Null while the profile is still loading.
    hasProfile: () {
      final profile = ref.read(activeProfileProvider);
      return profile.hasValue ? profile.value != null : null;
    },
  );
  ref.onDispose(() {
    router.dispose();
    profileChanged.dispose();
  });
  return router;
});

GoRouter createAppRouter({
  required bool? Function() hasProfile,
  Listenable? refreshListenable,
  String initialLocation = AppRoutes.home,
}) {
  final rootKey = GlobalKey<NavigatorState>();

  StatefulShellBranch branch(GoRoute route) =>
      StatefulShellBranch(routes: [route]);

  GoRoute fullScreen(String path, Widget Function(GoRouterState) build) =>
      GoRoute(
        path: path,
        parentNavigatorKey: rootKey,
        builder: (_, state) => build(state),
      );

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final exists = hasProfile();
      if (exists == null) return null;
      final onboarding = state.matchedLocation == AppRoutes.onboarding;
      if (!exists) return onboarding ? null : AppRoutes.onboarding;
      return onboarding ? AppRoutes.home : null;
    },
    errorBuilder: (context, state) {
      final l10n = AppLocalizations.of(context);
      return Scaffold(
        body: SafeArea(
          child: AppErrorState(
            title: l10n.pageNotFoundTitle,
            message: l10n.pageNotFoundMessage,
            actionLabel: l10n.actionGoHome,
            onAction: () => context.go(AppRoutes.home),
          ),
        ),
      );
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.home),
      fullScreen(AppRoutes.onboarding, (_) => const OnboardingScreen()),
      fullScreen(
        AppRoutes.lessonPattern,
        (state) => LessonScreen(lessonId: state.pathParameters['id']!),
      ),
      fullScreen(AppRoutes.flashcards, (_) => const FlashcardsScreen()),
      fullScreen(
        AppRoutes.quiz,
        (_) =>
            const RevisionQuizScreen(source: RevisionSource.completedLessons),
      ),
      fullScreen(
        AppRoutes.mistakes,
        (_) => const RevisionQuizScreen(source: RevisionSource.mistakes),
      ),
      fullScreen(
        AppRoutes.dailyChallenge,
        (_) => const RevisionQuizScreen(source: RevisionSource.dailyChallenge),
      ),
      fullScreen(AppRoutes.listening, (_) => const ListeningScreen()),
      fullScreen(
        AppRoutes.speaking,
        (_) => const _Speaking(SpeakingMode.speaking),
      ),
      fullScreen(
        AppRoutes.shadowing,
        (_) => const _Speaking(SpeakingMode.shadowing),
      ),
      // Each tab keeps its own navigation stack and scroll position. The
      // branch order must match the destinations in AppShell.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          branch(
            GoRoute(
              path: AppRoutes.home,
              builder: (context, _) => HomeScreen(
                actions: HomeActions(
                  openLesson: (id) => context.push(AppRoutes.lesson(id)),
                  openReview: () => context.push(AppRoutes.flashcards),
                  openMistakes: () => context.push(AppRoutes.mistakes),
                  openListening: () => context.push(AppRoutes.listening),
                  openPractice: () => context.go(AppRoutes.practice),
                ),
              ),
            ),
          ),
          branch(
            GoRoute(
              path: AppRoutes.learn,
              builder: (context, _) => LearnScreen(
                onOpenLesson: (id) => context.push(AppRoutes.lesson(id)),
                vocabularyTab: const VocabularyBrowser(),
              ),
            ),
          ),
          branch(
            GoRoute(
              path: AppRoutes.practice,
              builder: (context, _) {
                PracticeItem item(
                  IconData icon,
                  String Function(AppLocalizations) title,
                  String route,
                ) => PracticeItem(icon, title, () => context.push(route));
                return PracticeScreen(
                  items: [
                    item(
                      Icons.today_outlined,
                      (l) => l.dailyChallenge,
                      AppRoutes.dailyChallenge,
                    ),
                    item(
                      Icons.style_outlined,
                      (l) => l.flashcardsTitle,
                      AppRoutes.flashcards,
                    ),
                    item(
                      Icons.quiz_outlined,
                      (l) => l.practiceQuiz,
                      AppRoutes.quiz,
                    ),
                    item(
                      Icons.edit_note,
                      (l) => l.mistakesTitle,
                      AppRoutes.mistakes,
                    ),
                    item(
                      Icons.headphones,
                      (l) => l.listeningTitle,
                      AppRoutes.listening,
                    ),
                    item(
                      Icons.mic_none,
                      (l) => l.speakingTitle,
                      AppRoutes.speaking,
                    ),
                    item(
                      Icons.record_voice_over_outlined,
                      (l) => l.shadowingTitle,
                      AppRoutes.shadowing,
                    ),
                  ],
                );
              },
            ),
          ),
          branch(
            GoRoute(
              path: AppRoutes.aiTutor,
              builder: (_, _) => const AiTutorScreen(),
            ),
          ),
          branch(
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, _) => ProfileScreen(
                onOpenSettings: () => context.go(AppRoutes.settings),
              ),
              routes: [
                GoRoute(
                  path: AppRoutes.settingsSegment,
                  builder: (_, _) => const SettingsScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

class _Speaking extends ConsumerWidget {
  const _Speaking(this.mode);

  final SpeakingMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SpeakingScreen(
      mode: mode,
      sentences: ref.watch(practiceSentencesProvider),
      onRetry: () => ref.invalidate(practiceSentencesProvider),
    );
  }
}

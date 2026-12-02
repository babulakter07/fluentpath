import 'package:fluentpath/app/router/app_routes.dart';
import 'package:fluentpath/app/shell/app_shell.dart';
import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/about/presentation/about_screen.dart';
import 'package:fluentpath/features/ai_tutor/presentation/ai_tutor_screen.dart';
import 'package:fluentpath/features/assessment/presentation/assessment_screen.dart';
import 'package:fluentpath/features/backup/presentation/backup_screen.dart';
import 'package:fluentpath/features/communication/presentation/scenario_list_screen.dart';
import 'package:fluentpath/features/home/presentation/home_screen.dart';
import 'package:fluentpath/features/learn/presentation/learn_screen.dart';
import 'package:fluentpath/features/lessons/presentation/lesson_screen.dart';
import 'package:fluentpath/features/news/presentation/news_screen.dart';
import 'package:fluentpath/features/onboarding/presentation/onboarding_screen.dart';
import 'package:fluentpath/features/practice/presentation/daily_challenge_screen.dart';
import 'package:fluentpath/features/practice/presentation/listening_screen.dart';
import 'package:fluentpath/features/practice/presentation/practice_material.dart';
import 'package:fluentpath/features/practice/presentation/practice_screen.dart';
import 'package:fluentpath/features/practice/presentation/revision_quiz_screen.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/profile/presentation/profile_screen.dart';
import 'package:fluentpath/features/progress/domain/daily_challenges.dart';
import 'package:fluentpath/features/reading/presentation/passage_catalog.dart';
import 'package:fluentpath/features/reading/presentation/passage_list_screen.dart';
import 'package:fluentpath/features/reminders/presentation/reminders_screen.dart';
import 'package:fluentpath/features/settings/presentation/settings_screen.dart';
import 'package:fluentpath/features/speech_practice/domain/speaking_repository.dart';
import 'package:fluentpath/features/speech_practice/presentation/speaking_screen.dart';
import 'package:fluentpath/features/videos/presentation/video_screens.dart';
import 'package:fluentpath/features/vocabulary/presentation/flashcards_screen.dart';
import 'package:fluentpath/features/vocabulary/presentation/vocabulary_browser.dart';
import 'package:fluentpath/features/writing/presentation/writing_screen.dart';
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
      if (!exists) {
        // A learner moving to a new phone restores before having a profile.
        final restoring = state.matchedLocation == AppRoutes.backup;
        return onboarding || restoring ? null : AppRoutes.onboarding;
      }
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
      GoRoute(
        path: AppRoutes.onboarding,
        parentNavigatorKey: rootKey,
        builder: (context, _) => OnboardingScreen(
          onRestoreBackup: () => context.push(AppRoutes.backup),
        ),
      ),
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
      GoRoute(
        path: AppRoutes.dailyChallenge,
        parentNavigatorKey: rootKey,
        builder: (context, _) => DailyChallengeScreen(
          onOpen: (kind) => context.push(switch (kind) {
            ChallengeKind.vocabulary => AppRoutes.flashcards,
            ChallengeKind.grammar => AppRoutes.grammarQuiz,
            ChallengeKind.listening => AppRoutes.listening,
            ChallengeKind.speaking => AppRoutes.speaking,
            ChallengeKind.writing => AppRoutes.writing,
          }),
        ),
      ),
      fullScreen(
        AppRoutes.grammarQuiz,
        (_) => const RevisionQuizScreen(source: RevisionSource.dailyChallenge),
      ),
      fullScreen(
        AppRoutes.reading,
        (_) => const PassageListScreen(mode: PassageMode.reading),
      ),
      GoRoute(
        path: AppRoutes.listeningLab,
        parentNavigatorKey: rootKey,
        builder: (context, _) => PassageListScreen(
          mode: PassageMode.listening,
          onDictation: () => context.push(AppRoutes.listening),
        ),
      ),
      fullScreen(AppRoutes.writing, (_) => const WritingScreen()),
      fullScreen(
        AppRoutes.conversation,
        (_) => const ScenarioListScreen(career: false),
      ),
      fullScreen(
        AppRoutes.career,
        (_) => const ScenarioListScreen(career: true),
      ),
      fullScreen(
        AppRoutes.levelTest,
        (_) => const AssessmentScreen(kind: AssessmentKind.levelTest),
      ),
      fullScreen(
        AppRoutes.weeklyTest,
        (_) => const AssessmentScreen(kind: AssessmentKind.weekly),
      ),
      fullScreen(AppRoutes.reminders, (_) => const RemindersScreen()),
      fullScreen(AppRoutes.videos, (_) => const VideoListScreen()),
      fullScreen(AppRoutes.news, (_) => const NewsScreen()),
      fullScreen(AppRoutes.about, (_) => const AboutScreen()),
      GoRoute(
        path: AppRoutes.backup,
        parentNavigatorKey: rootKey,
        builder: (context, _) =>
            BackupScreen(onRestored: () => context.go(AppRoutes.home)),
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
                  openDailyChallenge: () =>
                      context.push(AppRoutes.dailyChallenge),
                  openLevelTest: () => context.push(AppRoutes.levelTest),
                  openWeeklyTest: () => context.push(AppRoutes.weeklyTest),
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
                  sections: [
                    PracticeSection((l) => l.sectionReview, [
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
                        Icons.assignment_outlined,
                        (l) => l.weeklyTitle,
                        AppRoutes.weeklyTest,
                      ),
                    ]),
                    PracticeSection((l) => l.sectionInput, [
                      item(
                        Icons.video_library_outlined,
                        (l) => l.videosTitle,
                        AppRoutes.videos,
                      ),
                      item(
                        Icons.auto_stories_outlined,
                        (l) => l.readingTitle,
                        AppRoutes.reading,
                      ),
                      item(Icons.newspaper, (l) => l.newsTitle, AppRoutes.news),
                      item(
                        Icons.headphones,
                        (l) => l.listeningLabTitle,
                        AppRoutes.listeningLab,
                      ),
                      item(
                        Icons.keyboard_outlined,
                        (l) => l.dictationTitle,
                        AppRoutes.listening,
                      ),
                    ]),
                    PracticeSection((l) => l.sectionOutput, [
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
                      item(
                        Icons.draw_outlined,
                        (l) => l.writingTitle,
                        AppRoutes.writing,
                      ),
                      item(
                        Icons.forum_outlined,
                        (l) => l.conversationTitle,
                        AppRoutes.conversation,
                      ),
                      item(
                        Icons.work_outline,
                        (l) => l.careerTitle,
                        AppRoutes.career,
                      ),
                    ]),
                  ],
                );
              },
            ),
          ),
          branch(
            GoRoute(
              path: AppRoutes.aiTutor,
              builder: (context, _) => AiTutorScreen(
                onOpenLesson: (id) => context.push(AppRoutes.lesson(id)),
                onOpenConversation: () => context.push(AppRoutes.conversation),
                onOpenSpeaking: () => context.push(AppRoutes.speaking),
              ),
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
                  builder: (context, _) => SettingsScreen(
                    onOpenReminders: () => context.push(AppRoutes.reminders),
                    onOpenBackup: () => context.push(AppRoutes.backup),
                    onOpenAbout: () => context.push(AppRoutes.about),
                  ),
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

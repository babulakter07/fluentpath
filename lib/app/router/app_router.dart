import 'package:fluentpath/app/router/app_routes.dart';
import 'package:fluentpath/app/shell/app_shell.dart';
import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/ai_tutor/presentation/ai_tutor_screen.dart';
import 'package:fluentpath/features/home/presentation/home_screen.dart';
import 'package:fluentpath/features/learn/presentation/learn_screen.dart';
import 'package:fluentpath/features/practice/presentation/practice_screen.dart';
import 'package:fluentpath/features/profile/presentation/profile_screen.dart';
import 'package:fluentpath/features/settings/presentation/settings_screen.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter();
  ref.onDispose(router.dispose);
  return router;
});

GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  StatefulShellBranch branch(GoRoute route) =>
      StatefulShellBranch(routes: [route]);

  return GoRouter(
    initialLocation: initialLocation,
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
      // Each tab keeps its own navigation stack and scroll position. The
      // branch order must match the destinations in AppShell.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          branch(
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const HomeScreen(),
            ),
          ),
          branch(
            GoRoute(
              path: AppRoutes.learn,
              builder: (_, _) => const LearnScreen(),
            ),
          ),
          branch(
            GoRoute(
              path: AppRoutes.practice,
              builder: (_, _) => const PracticeScreen(),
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

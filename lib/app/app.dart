import 'package:fluentpath/app/router/app_router.dart';
import 'package:fluentpath/app/startup/app_startup.dart';
import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:fluentpath/features/settings/presentation/settings_controller.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FluentPathApp extends ConsumerWidget {
  const FluentPathApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);

    return MaterialApp.router(
      // Shown in Android's recent apps. The launcher name is in the manifest.
      title: 'Learn English - FluentPath',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (settings.theme) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      },
      locale: Locale(settings.explanationLanguage.languageCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        // From material_ui, not flutter_localizations: it must match the
        // Material library the widgets come from. Includes the Cupertino and
        // widgets delegates.
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) => AppStartupGate(child: child!),
    );
  }
}

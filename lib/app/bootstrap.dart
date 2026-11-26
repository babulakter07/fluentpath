import 'package:fluentpath/app/app.dart';
import 'package:fluentpath/features/settings/data/shared_preferences_settings_repository.dart';
import 'package:fluentpath/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Composition root: the only place that binds interfaces to implementations
/// that need asynchronous setup.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences =
      await SharedPreferencesSettingsRepository.openPreferences();

  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers by default. Startup failures should
      // show the error screen and let the user decide when to retry.
      retry: (_, _) => null,
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          SharedPreferencesSettingsRepository(preferences),
        ),
      ],
      child: const FluentPathApp(),
    ),
  );
}

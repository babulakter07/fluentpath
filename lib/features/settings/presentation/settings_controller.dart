import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:fluentpath/features/settings/domain/settings_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bound to a concrete implementation in `bootstrap.dart` (and in tests).
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError('settingsRepositoryProvider not bound'),
);

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  /// Returns false if the value could not be persisted; state is then unchanged.
  Future<bool> setTheme(AppThemePreference theme) => _persist(
    () => ref.read(settingsRepositoryProvider).saveTheme(theme),
    () => state = state.copyWith(theme: theme),
  );

  /// Returns false if the value could not be persisted; state is then unchanged.
  Future<bool> setExplanationLanguage(ExplanationLanguage language) => _persist(
    () =>
        ref.read(settingsRepositoryProvider).saveExplanationLanguage(language),
    () => state = state.copyWith(explanationLanguage: language),
  );

  Future<bool> _persist(
    Future<void> Function() save,
    void Function() apply,
  ) async {
    try {
      await save();
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          context: ErrorDescription('while saving a setting'),
        ),
      );
      return false;
    }
    apply();
    return true;
  }
}

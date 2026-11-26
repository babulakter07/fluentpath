import 'package:fluentpath/features/settings/domain/app_settings.dart';

abstract interface class SettingsRepository {
  /// Synchronous so the first frame already uses the saved theme and language.
  AppSettings load();

  Future<void> saveTheme(AppThemePreference theme);

  Future<void> saveExplanationLanguage(ExplanationLanguage language);
}

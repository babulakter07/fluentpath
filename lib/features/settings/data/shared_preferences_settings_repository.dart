import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:fluentpath/features/settings/domain/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository(this._preferences);

  static const String themeKey = 'settings.theme';
  static const String explanationLanguageKey = 'settings.explanation_language';

  static Future<SharedPreferencesWithCache> openPreferences() {
    return SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {themeKey, explanationLanguageKey},
      ),
    );
  }

  final SharedPreferencesWithCache _preferences;

  @override
  AppSettings load() {
    const defaults = AppSettings();
    final theme = _readString(themeKey);
    final language = _readString(explanationLanguageKey);
    return AppSettings(
      theme: AppThemePreference.values.asNameMap()[theme] ?? defaults.theme,
      explanationLanguage:
          ExplanationLanguage.values.asNameMap()[language] ??
          defaults.explanationLanguage,
    );
  }

  /// A value of the wrong type is treated as missing rather than crashing.
  String? _readString(String key) {
    final value = _preferences.get(key);
    return value is String ? value : null;
  }

  @override
  Future<void> saveTheme(AppThemePreference theme) =>
      _preferences.setString(themeKey, theme.name);

  @override
  Future<void> saveExplanationLanguage(ExplanationLanguage language) =>
      _preferences.setString(explanationLanguageKey, language.name);
}

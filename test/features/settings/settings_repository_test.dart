import 'package:fluentpath/features/settings/data/shared_preferences_settings_repository.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  Future<SharedPreferencesSettingsRepository> openRepository() async {
    return SharedPreferencesSettingsRepository(
      await SharedPreferencesSettingsRepository.openPreferences(),
    );
  }

  void useStore([Map<String, Object> values = const {}]) {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(values);
  }

  test('defaults to system theme and Bangla explanations', () async {
    useStore();

    expect((await openRepository()).load(), const AppSettings());
  });

  test('saved values are read back by a new instance', () async {
    useStore();
    final repository = await openRepository();

    await repository.saveTheme(AppThemePreference.dark);
    await repository.saveExplanationLanguage(ExplanationLanguage.english);

    expect(
      (await openRepository()).load(),
      const AppSettings(
        theme: AppThemePreference.dark,
        explanationLanguage: ExplanationLanguage.english,
      ),
    );
  });

  test('unknown or wrongly typed values fall back to defaults', () async {
    useStore({
      SharedPreferencesSettingsRepository.themeKey: 'sepia',
      SharedPreferencesSettingsRepository.explanationLanguageKey: 42,
    });

    expect((await openRepository()).load(), const AppSettings());
  });
}

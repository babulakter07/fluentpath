import 'package:fluentpath/app/app.dart';
import 'package:fluentpath/core/database/database_metadata_repository.dart';
import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_synchronizer.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:fluentpath/features/settings/domain/settings_repository.dart';
import 'package:fluentpath/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

class MockDatabaseMetadataRepository extends Mock
    implements DatabaseMetadataRepository {}

/// Widget tests skip content import; it is covered by the content tests.
class NoOpContentSynchronizer implements ContentSynchronizer {
  @override
  Future<void> synchronize() async {}
}

class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this.settings = const AppSettings()]);

  AppSettings settings;
  bool failSaves = false;

  @override
  AppSettings load() => settings;

  @override
  Future<void> saveTheme(AppThemePreference theme) async {
    if (failSaves) throw StateError('disk full');
    settings = settings.copyWith(theme: theme);
  }

  @override
  Future<void> saveExplanationLanguage(ExplanationLanguage language) async {
    if (failSaves) throw StateError('disk full');
    settings = settings.copyWith(explanationLanguage: language);
  }
}

const englishSettings = AppSettings(
  explanationLanguage: ExplanationLanguage.english,
);

MockDatabaseMetadataRepository workingMetadataRepository() {
  final repository = MockDatabaseMetadataRepository();
  when(() => repository.recordLaunch(any())).thenAnswer((_) async {});
  return repository;
}

ProviderScope buildTestApp({
  InMemorySettingsRepository? settings,
  DatabaseMetadataRepository? metadata,
}) {
  return ProviderScope(
    retry: (_, _) => null,
    overrides: [
      contentSynchronizerProvider.overrideWithValue(NoOpContentSynchronizer()),
      settingsRepositoryProvider.overrideWithValue(
        settings ?? InMemorySettingsRepository(englishSettings),
      ),
      databaseMetadataRepositoryProvider.overrideWithValue(
        metadata ?? workingMetadataRepository(),
      ),
    ],
    child: const FluentPathApp(),
  );
}

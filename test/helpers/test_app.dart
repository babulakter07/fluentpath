import 'dart:io';

import 'package:drift/native.dart';
import 'package:fluentpath/app/app.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/core/speech/speech_output.dart';
import 'package:fluentpath/features/backup/data/backup_providers.dart';
import 'package:fluentpath/features/communication/data/scenario_providers.dart';
import 'package:fluentpath/features/communication/domain/scenario.dart';
import 'package:fluentpath/features/content/data/content_importer.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_synchronizer.dart';
import 'package:fluentpath/features/news/data/news_providers.dart';
import 'package:fluentpath/features/news/data/news_repository.dart';
import 'package:fluentpath/features/news/data/sentence_translator.dart';
import 'package:fluentpath/features/onboarding/data/placement_providers.dart';
import 'package:fluentpath/features/online_lookup/data/http_online_dictionary.dart';
import 'package:fluentpath/features/online_lookup/data/online_lookup_providers.dart';
import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:fluentpath/features/profile/data/drift_profile_repository.dart';
import 'package:fluentpath/features/reminders/data/reminder_service.dart';
import 'package:fluentpath/features/reminders/domain/reminder_plan.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:fluentpath/features/settings/domain/settings_repository.dart';
import 'package:fluentpath/features/settings/presentation/settings_controller.dart';
import 'package:fluentpath/features/speech_practice/data/speaking_providers.dart';
import 'package:fluentpath/features/speech_practice/data/speech_input.dart';
import 'package:fluentpath/features/videos/data/video_providers.dart';
import 'package:fluentpath/features/videos/domain/video_lesson.dart';
import 'package:fluentpath/features/writing/data/writing_providers.dart';
import 'package:fluentpath/features/writing/domain/writing_prompt.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'content_fixtures.dart';
import 'database_fixtures.dart';

class _BundledContent implements ContentSynchronizer {
  _BundledContent(this._db);

  final AppDatabase _db;

  @override
  Future<void> synchronize() =>
      ContentImporter(_db).importPacks(bundledPacks());
}

class FakeSpeechOutput implements SpeechOutput {
  final List<String> spoken = [];
  bool available = true;

  @override
  Future<bool> speak(String text, {bool slow = false}) async {
    if (available) spoken.add(text);
    return available;
  }

  @override
  Future<void> stop() async {}
}

/// "Hears" [transcript] and finishes immediately.
class FakeSpeechInput implements SpeechInput {
  bool available = true;
  String transcript = '';

  @override
  Future<bool> prepare() async => available;

  @override
  Future<void> listen({
    required void Function(String text) onText,
    required void Function() onDone,
  }) async {
    onText(transcript);
    onDone();
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}

/// No test reaches the internet. Offline unless [answers] has the word.
class FakeOnlineDictionary implements OnlineDictionary {
  final List<String> asked = [];
  final Map<String, LookupOutcome> answers = {};

  @override
  Future<LookupOutcome> lookUp(String term) async {
    asked.add(term);
    return answers[term] ?? const LookupOffline();
  }
}

class FakeBackupFiles implements BackupFiles {
  /// What the learner "picks" when restoring.
  String? file;

  @override
  Future<bool> save(String fileName, String content) async {
    file = content;
    return true;
  }

  @override
  Future<String?> open() async => file;
}

class FakeReminderService implements ReminderService {
  ReminderSettings settings = const ReminderSettings();
  int refreshes = 0;

  @override
  Future<ReminderSettings> load() async => settings;

  @override
  Future<bool> apply(
    ReminderSettings value,
    ReminderMessage Function(ReminderCategory category) message,
  ) async {
    settings = value;
    return true;
  }

  @override
  Future<void> refresh(
    ReminderMessage Function(ReminderCategory category) message,
  ) async => refreshes++;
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

/// A bottom navigation destination.
Finder tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

const englishSettings = AppSettings(
  explanationLanguage: ExplanationLanguage.english,
);

/// The real app over an in-memory database with the bundled content. Only
/// device services are faked.
class TestApp {
  TestApp({InMemorySettingsRepository? settings})
    : settings = settings ?? InMemorySettingsRepository(englishSettings);

  final InMemorySettingsRepository settings;
  final AppDatabase db = AppDatabase(NativeDatabase.memory());
  final FakeSpeechOutput speech = FakeSpeechOutput();
  final FakeSpeechInput microphone = FakeSpeechInput();
  final FakeReminderService reminders = FakeReminderService();
  final FakeBackupFiles backupFiles = FakeBackupFiles();
  final FakeOnlineDictionary online = FakeOnlineDictionary();
  final List<Uri> openedLinks = [];

  /// What the news sites and the translator answer, by full address or by
  /// host. Anything else is as if there were no connection.
  final Map<String, HttpReply> web = {};

  Future<HttpReply> _fetch(Uri uri) async =>
      web[uri.toString()] ??
      web[uri.host] ??
      (throw const SocketException('no network'));

  /// The video list the app ships with is replaced by this.
  List<VideoLesson> videos = const [];

  /// Fails startup this many times.
  int startupFailures = 0;

  Future<void> pump(WidgetTester tester, {bool withProfile = true}) async {
    addTearDown(db.close);
    if (withProfile) {
      await ContentImporter(db).importPacks(bundledPacks());
      await DriftProfileRepository(db).create(newLearner);
    }
    final content = _BundledContent(db);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          appDatabaseProvider.overrideWithValue(db),
          contentSynchronizerProvider.overrideWithValue(
            _Flaky(content, () => startupFailures-- > 0),
          ),
          placementBandsProvider.overrideWith(
            (ref) =>
                parsePlacement(File(placementAssetPath).readAsStringSync()),
          ),
          writingPromptsProvider.overrideWith(
            (ref) => parseWritingPrompts(
              File(writingPromptsAsset).readAsStringSync(),
            ),
          ),
          scenariosProvider.overrideWith(
            (ref) => parseScenarios(File(scenariosAsset).readAsStringSync()),
          ),
          reminderServiceProvider.overrideWithValue(reminders),
          backupFilesProvider.overrideWithValue(backupFiles),
          onlineDictionaryProvider.overrideWithValue(online),
          newsRepositoryProvider.overrideWithValue(
            NewsRepository(fetch: _fetch),
          ),
          sentenceTranslatorProvider.overrideWithValue(
            SentenceTranslator(fetch: _fetch),
          ),
          videoLessonsProvider.overrideWith((ref) => videos),
          // A web view needs a real device.
          youTubePlayerProvider.overrideWithValue(
            (source) => Text(
              'player ${source.videoId ?? source.playlistId}',
              key: const Key('fake-player'),
            ),
          ),
          linkOpenerProvider.overrideWithValue((uri) async {
            openedLinks.add(uri);
            return true;
          }),
          speechOutputProvider.overrideWithValue(speech),
          speechInputProvider.overrideWithValue(microphone),
        ],
        child: const FluentPathApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
}

class _Flaky implements ContentSynchronizer {
  _Flaky(this._inner, this._shouldFail);

  final ContentSynchronizer _inner;
  final bool Function() _shouldFail;

  @override
  Future<void> synchronize() async {
    if (_shouldFail()) throw StateError('cannot prepare');
    await _inner.synchronize();
  }
}

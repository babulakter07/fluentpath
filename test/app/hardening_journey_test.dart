import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/about/domain/app_info.dart';
import 'package:fluentpath/features/backup/data/drift_backup_repository.dart';
import 'package:fluentpath/features/content/data/content_importer.dart';
import 'package:fluentpath/features/profile/data/drift_profile_repository.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/content_fixtures.dart';
import '../helpers/database_fixtures.dart';
import '../helpers/test_app.dart';

void main() {
  Future<void> open(WidgetTester tester, String route) async {
    unawaited(tester.element(find.byType(NavigationBar)).push<void>(route));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
  }

  testWidgets('About shows the version and developer, and copies the email', (
    tester,
  ) async {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await TestApp().pump(tester);
    await open(tester, '/about');
    expect(
      find.text('Version ${AppInfo.version} (build ${AppInfo.buildNumber})'),
      findsOneWidget,
    );
    expect(find.text(DeveloperInfo.name), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text(DeveloperInfo.email),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text(DeveloperInfo.email));
    await tester.pumpAndSettle();
    await tester.tap(find.text(DeveloperInfo.email));
    await tester.pumpAndSettle();

    expect(copied, [DeveloperInfo.email]);
    expect(find.text('Email copied'), findsOneWidget);
  });

  test('the version shown matches pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('\nversion: ${AppInfo.version}+${AppInfo.buildNumber}\n'),
    );
  });

  testWidgets('leaving unsaved writing asks first', (tester) async {
    await TestApp().pump(tester);
    await open(tester, '/writing');
    await tester.tap(find.text('Free writing'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'My unfinished work.');
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Keep writing'));
    await tester.pumpAndSettle();
    expect(find.text('My unfinished work.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('My unfinished work.'), findsNothing);
  });

  testWidgets('a new phone can restore a backup before onboarding', (
    tester,
  ) async {
    // The "old phone".
    final old = AppDatabase(NativeDatabase.memory());
    await ContentImporter(old).importPacks(bundledPacks());
    await DriftProfileRepository(old).create(newLearner);
    final file = await DriftBackupRepository(old).export();
    await old.close();

    final app = TestApp()..backupFiles.file = file;
    await app.pump(tester, withProfile: false);
    await tester.scrollUntilVisible(
      find.text('Restore a backup'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Restore a backup'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Restore from a backup'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();

    // Straight to Home, without being sent back to onboarding.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(await app.db.select(app.db.userProfiles).get(), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('reminders are scheduled again when the app starts', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    expect(app.reminders.refreshes, greaterThan(0));
  });

  testWidgets('the tutor fits a small phone with the keyboard open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await TestApp().pump(tester);
    await tester.tap(tab('AI Tutor'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.enterText(
      find.byType(TextField),
      'one line\ntwo lines\nthree lines\nfour lines',
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  // Automated checks of what TalkBack and low-vision users need. They do not
  // replace a pass with TalkBack on a phone.
  for (final theme in [AppThemePreference.light, AppThemePreference.dark]) {
    testWidgets('screens meet accessibility guidelines, ${theme.name}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await TestApp(
        settings: InMemorySettingsRepository(
          englishSettings.copyWith(theme: theme),
        ),
      ).pump(tester);

      final problems = <String>[];
      Future<void> audit(String screen) async {
        for (final guideline in [
          androidTapTargetGuideline,
          labeledTapTargetGuideline,
          textContrastGuideline,
        ]) {
          final result = await guideline.evaluate(tester);
          if (!result.passed) problems.add('$screen: ${result.reason}');
        }
      }

      await audit('home');
      for (final label in ['Learn', 'Practice', 'AI Tutor', 'Profile']) {
        await tester.tap(tab(label));
        await tester.pumpAndSettle();
        await audit(label);
      }
      await tester.tap(tab('Home'));
      await tester.pumpAndSettle();
      for (final route in [
        '/daily-challenge',
        '/reading',
        '/listening-lab',
        '/writing',
        '/conversation',
        '/career',
        '/backup',
        '/about',
        '/reminders',
        '/speaking',
        '/flashcards',
      ]) {
        await open(tester, route);
        await audit(route);
        await back(tester);
      }

      expect(problems, isEmpty, reason: problems.join('\n'));
      semantics.dispose();
    });
  }
}

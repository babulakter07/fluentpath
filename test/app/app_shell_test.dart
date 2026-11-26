import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/test_app.dart';

void main() {
  setUpAll(() => registerFallbackValue(DateTime.utc(2026)));

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  testWidgets('starts on Home and every tab opens its screen', (tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to FluentPath'), findsOneWidget);

    const expected = {
      'Learn': 'Lessons are not available yet',
      'Practice': 'Practice is not available yet',
      'AI Tutor': 'The tutor is not available yet',
      'Profile': 'No learner profile yet',
      'Home': 'Welcome to FluentPath',
    };
    for (final MapEntry(key: label, value: content) in expected.entries) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      expect(find.text(content), findsOneWidget, reason: label);
    }
  });

  testWidgets('a tab keeps its stack; re-tapping returns to its root', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Explanation language'), findsOneWidget);

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Explanation language'), findsOneWidget);

    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('No learner profile yet'), findsOneWidget);
  });

  testWidgets('an unknown route shows an error with a way home', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    tester.element(find.byType(NavigationBar)).go('/does-not-exist');
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsOneWidget);

    await tester.tap(find.text('Go to Home'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to FluentPath'), findsOneWidget);
  });

  testWidgets('shows Bangla by default', (tester) async {
    await tester.pumpWidget(
      buildTestApp(settings: InMemorySettingsRepository()),
    );
    await tester.pumpAndSettle();

    expect(tab('শিখুন'), findsOneWidget);
    final context = tester.element(find.byType(NavigationBar));
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'বাতিল করুন');
  });

  testWidgets('settings change language and theme, and persist', (
    tester,
  ) async {
    final settings = InMemorySettingsRepository(englishSettings);
    await tester.pumpWidget(buildTestApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(settings.settings.theme, AppThemePreference.dark);
    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).brightness, Brightness.dark);

    await tester.scrollUntilVisible(find.text('বাংলা'), 100);
    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();
    expect(settings.settings.explanationLanguage, ExplanationLanguage.bangla);
    expect(find.text('ব্যাখ্যার ভাষা'), findsOneWidget);
  });

  testWidgets('a failed save keeps the old value and tells the user', (
    tester,
  ) async {
    final settings = InMemorySettingsRepository(englishSettings)
      ..failSaves = true;
    await tester.pumpWidget(buildTestApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pump();

    // The controller reports the underlying error for diagnostics.
    expect(tester.takeException(), isStateError);
    await tester.pumpAndSettle();
    expect(
      find.text('Your setting could not be saved. Please try again.'),
      findsOneWidget,
    );
    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).brightness, Brightness.light);
  });

  testWidgets('startup failure shows an error and retry recovers', (
    tester,
  ) async {
    final metadata = MockDatabaseMetadataRepository();
    var attempts = 0;
    when(() => metadata.recordLaunch(any())).thenAnswer((_) async {
      if (++attempts == 1) throw StateError('cannot open');
    });
    await tester.pumpWidget(buildTestApp(metadata: metadata));
    await tester.pumpAndSettle();

    expect(find.text('FluentPath could not start'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Welcome to FluentPath'), findsOneWidget);
  });

  testWidgets('no overflow on a small screen with 2x text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();
    for (final label in ['Learn', 'Practice', 'AI Tutor', 'Profile']) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
    }
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

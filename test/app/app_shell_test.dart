import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
  }

  testWidgets('starts on Home and every tab opens its screen', (tester) async {
    await TestApp().pump(tester);

    expect(find.text('Hello, Learner'), findsOneWidget);

    const expected = {
      'Learn': 'Lessons',
      'Practice': 'Daily challenge',
      'AI Tutor': 'Study helper (rules, not AI)',
      'Profile': 'Statistics',
      'Home': 'Hello, Learner',
    };
    for (final MapEntry(key: label, value: content) in expected.entries) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      expect(find.text(content), findsWidgets, reason: label);
    }
  });

  testWidgets('a tab keeps its stack; re-tapping returns to its root', (
    tester,
  ) async {
    await TestApp().pump(tester);
    await openSettings(tester);

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Explanation language'), findsOneWidget);

    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Explanation language'), findsNothing);
    expect(find.byTooltip('Settings'), findsOneWidget);
  });

  testWidgets('an unknown route shows an error with a way home', (
    tester,
  ) async {
    await TestApp().pump(tester);

    tester.element(find.byType(NavigationBar)).go('/does-not-exist');
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsOneWidget);

    await tester.tap(find.text('Go to Home'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Learner'), findsOneWidget);
  });

  testWidgets('shows Bangla by default', (tester) async {
    await TestApp(settings: InMemorySettingsRepository()).pump(tester);

    expect(tab('শিখুন'), findsOneWidget);
    final context = tester.element(find.byType(NavigationBar));
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'বাতিল করুন');
  });

  testWidgets('settings change language and theme, and persist', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    await openSettings(tester);

    await tester.scrollUntilVisible(
      find.text('Dark'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(app.settings.settings.theme, AppThemePreference.dark);
    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).brightness, Brightness.dark);

    await tester.scrollUntilVisible(
      find.text('বাংলা'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();
    expect(
      app.settings.settings.explanationLanguage,
      ExplanationLanguage.bangla,
    );
    expect(find.text('ব্যাখ্যার ভাষা'), findsOneWidget);
  });

  testWidgets('a failed save keeps the old value and tells the user', (
    tester,
  ) async {
    final app = TestApp();
    app.settings.failSaves = true;
    await app.pump(tester);
    await openSettings(tester);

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
    final app = TestApp()..startupFailures = 1;
    await app.pump(tester);

    expect(find.text('FluentPath could not start'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Learner'), findsOneWidget);
  });

  testWidgets('no overflow on a small screen with 2x text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await TestApp().pump(tester);
    for (final label in ['Home', 'Learn', 'Practice', 'AI Tutor', 'Profile']) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
    }
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

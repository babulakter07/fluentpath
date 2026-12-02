import 'package:fluentpath/features/online_lookup/domain/online_dictionary.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

const _found = LookupFound(
  OnlineWord(
    english: 'serendipity',
    bangla: 'দৈবযোগ',
    meanings: [
      OnlineMeaning('noun', [OnlineDefinition('A lucky find.')]),
    ],
  ),
);

void main() {
  const offlineMessage =
      '“serendipity” is not in the app. Connect to the internet for a deeper '
      'search.';

  /// Learn tab, then its Vocabulary tab. Found by position so that it works
  /// in either language.
  Future<void> openWordSearch(WidgetTester tester) async {
    await tester.tap(find.byType(NavigationDestination).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Tab).at(2));
    await tester.pumpAndSettle();
  }

  Finder searchField() =>
      find.widgetWithText(TextField, 'Search English or Bangla');

  /// Lets the typing pause pass, then settles.
  Future<void> pause(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  testWidgets('offline, an unknown word asks for a connection', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await openWordSearch(tester);

    await tester.enterText(searchField(), 'serendipity');
    await pause(tester);
    expect(find.text(offlineMessage), findsOneWidget);

    app.online.answers['serendipity'] = _found;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('• A lucky find.'), findsOneWidget);
    expect(find.text('দৈবযোগ'), findsOneWidget);
  });

  testWidgets('half-typed words are not sent', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await openWordSearch(tester);

    for (final text in ['serend', 'serendip', 'serendipity']) {
      await tester.enterText(searchField(), text);
      await tester.pump(const Duration(milliseconds: 500));
    }
    await pause(tester);

    expect(app.online.asked, ['serendipity']);
  });

  testWidgets('a word the app has is never sent', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await openWordSearch(tester);

    await tester.enterText(searchField(), 'arrive');
    await pause(tester);

    expect(app.online.asked, isEmpty);
    expect(find.textContaining('online'), findsNothing);
  });

  testWidgets('results link to Google, ChatGPT and Gemini', (tester) async {
    final app = TestApp();
    app.online.answers['serendipity'] = _found;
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
    await app.pump(tester);
    await openWordSearch(tester);
    await tester.enterText(searchField(), 'serendipity');
    await pause(tester);

    for (final label in ['Google', 'ChatGPT', 'Gemini']) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    expect(
      [for (final uri in app.openedLinks) uri.host],
      ['www.google.com', 'chatgpt.com', 'gemini.google.com'],
    );
    expect(copied.single, contains('serendipity'));
  });

  testWidgets('the tutor searches online for a word it lacks', (tester) async {
    final app = TestApp();
    app.online.answers['serendipity'] = _found;
    await app.pump(tester);
    await tester.tap(tab('AI Tutor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meaning'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'serendipity');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(app.online.asked, ['serendipity']);
    expect(find.text('Online result', skipOffstage: false), findsOneWidget);
  });

  for (final language in ExplanationLanguage.values) {
    testWidgets(
      'the result fits a small phone with 2x text, ${language.name}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final app = TestApp(
          settings: InMemorySettingsRepository(
            AppSettings(explanationLanguage: language),
          ),
        );
        app.online.answers['serendipity'] = _found;
        await app.pump(tester);
        await openWordSearch(tester);

        await tester.enterText(find.byType(TextField).first, 'serendipity');
        await pause(tester);

        expect(tester.takeException(), isNull);
      },
    );
  }
}

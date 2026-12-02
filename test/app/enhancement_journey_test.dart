import 'dart:async';

import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/progress/data/drift_progress_repository.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';
import 'package:fluentpath/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/content_fixtures.dart';
import '../helpers/test_app.dart';

void main() {
  Future<void> open(WidgetTester tester, String route) async {
    unawaited(tester.element(find.byType(NavigationBar)).push<void>(route));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    final finder = find.text(label);
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).last,
      );
    }
    await tester.ensureVisible(finder.last);
    await tester.pumpAndSettle();
    await tester.tap(finder.last);
    await tester.pumpAndSettle();
  }

  const routes = [
    '/daily-challenge',
    '/reading',
    '/listening-lab',
    '/writing',
    '/conversation',
    '/career',
    '/level-test',
    '/weekly-test',
    '/backup',
    '/about',
    '/speaking',
  ];

  for (final language in ExplanationLanguage.values) {
    testWidgets(
      'new screens fit a small phone with 2x text, ${language.name}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        await TestApp(
          settings: InMemorySettingsRepository(
            AppSettings(explanationLanguage: language),
          ),
        ).pump(tester);
        for (final route in routes) {
          await open(tester, route);
          expect(tester.takeException(), isNull, reason: route);
          tester.state<NavigatorState>(find.byType(Navigator).first).pop();
          await tester.pumpAndSettle();
        }
      },
    );
  }

  testWidgets('passing every lesson unlocks the level test, which promotes', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    final profile = await app.db.select(app.db.userProfiles).getSingle();
    final lessons = bundledPacks()
        .firstWhere((pack) => pack.levelCode == 'A1')
        .lessons
        .toList();

    await open(tester, '/level-test');
    expect(find.textContaining('Complete every lesson'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    final progress = DriftProgressRepository(app.db);
    for (final lesson in lessons) {
      await progress.completeLesson(profile.id, lesson.id, scorePercent: 90);
    }
    await open(tester, '/level-test');
    await tapText(tester, 'Start');

    final all = [
      for (final lesson in lessons) ...[
        ...lesson.practice,
        ...lesson.assessment,
      ],
    ];
    for (var number = 0; number < 20; number++) {
      final question = all.firstWhere(
        (exercise) =>
            find.text(exercise.prompt.en).evaluate().isNotEmpty &&
            (exercise.type == ExerciseType.fillBlank ||
                find
                    .text(AnswerChecker.correctAnswer(exercise))
                    .evaluate()
                    .isNotEmpty),
      );
      if (question.type == ExerciseType.fillBlank) {
        await tester.enterText(
          find.byType(TextField),
          AnswerChecker.correctAnswer(question),
        );
        await tester.pumpAndSettle();
      } else {
        await tapText(tester, AnswerChecker.correctAnswer(question));
      }
      await tapText(tester, 'Check');
    }

    expect(find.textContaining('You have moved up to A2'), findsOneWidget);
    expect(
      (await app.db.select(app.db.userProfiles).getSingle()).currentLevelCode,
      'A2',
    );
  });

  testWidgets('writing is checked and saved', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await open(tester, '/writing');
    await tapText(tester, 'Free writing');

    await tester.enterText(find.byType(TextField), 'She have a book.');
    await tester.pumpAndSettle();
    await tapText(tester, 'Check my writing');
    await tester.scrollUntilVisible(
      find.text('1 possible issue'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'Apply all suggestions');
    expect(find.text('She has a book.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Save'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'Save');
    final saved = await app.db.select(app.db.writingSubmissions).getSingle();
    expect(saved.body, 'She has a book.');
  });

  testWidgets('a scenario compares replies and is remembered', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await open(tester, '/conversation');
    await tapText(tester, 'Meeting Someone New');

    for (var turn = 0; turn < 3; turn++) {
      await tester.enterText(find.byType(TextField), 'Hello, my name is Rina.');
      await tester.pumpAndSettle();
      await tapText(tester, 'Compare with sample answers');
      await tapText(tester, 'Continue');
    }

    expect(find.text('Session complete'), findsOneWidget);
    final xp = await app.db.select(app.db.userXpHistory).get();
    expect(
      xp.map((row) => row.sourceKey),
      contains('scenario:conv-meeting-someone'),
    );
  });

  testWidgets('a reading passage looks up words and asks questions', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    await open(tester, '/reading');
    final first = bundledPacks()
        .firstWhere((pack) => pack.levelCode == 'A1')
        .lessons
        .first;
    await tapText(tester, first.reading!.titleEn);

    expect(find.textContaining('Tap a word'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Answer questions'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapText(tester, 'Answer questions');
    expect(find.text('Show the passage'), findsOneWidget);
  });

  testWidgets('the tutor chat can be cleared, after asking', (tester) async {
    await TestApp().pump(tester);
    await tester.tap(tab('AI Tutor'));
    await tester.pumpAndSettle();
    final clear = find.widgetWithIcon(IconButton, Icons.refresh);
    // Nothing to clear yet.
    expect(tester.widget<IconButton>(clear).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'i am agree.');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Clear chat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.textContaining('I agree.'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear chat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();

    expect(find.textContaining('I agree.'), findsNothing);
    expect(find.text('i am agree.'), findsNothing);
    expect(find.text('Study helper (rules, not AI)'), findsOneWidget);
    expect(tester.widget<IconButton>(clear).onPressed, isNull);
  });

  testWidgets('the tutor corrects a sentence', (tester) async {
    await TestApp().pump(tester);
    await tester.tap(tab('AI Tutor'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'i am agree.');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(find.textContaining('I agree.'), findsOneWidget);
  });
}

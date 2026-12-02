import 'dart:async';
import 'dart:io';

import 'package:fluentpath/features/content/domain/content_pack.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/onboarding/data/placement_providers.dart';
import 'package:fluentpath/features/progress/data/drift_progress_repository.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/content_fixtures.dart';
import '../helpers/test_app.dart';

void main() {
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

  PackLesson bundledLesson(String id) => bundledPacks()
      .expand((pack) => pack.lessons)
      .firstWhere((lesson) => lesson.id == id);

  Future<void> openLesson(WidgetTester tester, String id) async {
    unawaited(
      tester.element(find.byType(NavigationBar)).push<void>('/lesson/$id'),
    );
    await tester.pumpAndSettle();
  }

  /// Answers every question of [exercises], correctly or not.
  Future<void> answerAll(
    WidgetTester tester,
    List<Exercise> exercises, {
    bool correctly = true,
  }) async {
    for (final exercise in exercises) {
      expect(find.text(exercise.prompt.en), findsOneWidget);
      if (exercise.type == ExerciseType.multipleChoice) {
        final answer = correctly
            ? AnswerChecker.correctAnswer(exercise)
            : exercise.options.firstWhere((o) => !o.isCorrect).answer;
        await tapText(tester, answer);
      } else {
        await tester.enterText(
          find.byType(TextField),
          correctly ? AnswerChecker.correctAnswer(exercise) : 'zzz',
        );
        await tester.pumpAndSettle();
      }
      await tapText(tester, 'Check');
      await tapText(tester, 'Continue');
    }
  }

  testWidgets('onboarding as a beginner reaches the dashboard', (tester) async {
    final app = TestApp();
    await app.pump(tester, withProfile: false);

    await tapText(tester, 'Continue');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Study');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Continue');
    await tester.enterText(find.byType(TextFormField), 'Rina');
    await tester.pumpAndSettle();
    await tapText(tester, 'Continue');
    await tapText(tester, 'I am a complete beginner');
    expect(find.text('Your starting level: A0'), findsOneWidget);
    await tapText(tester, 'Start learning');

    expect(find.text('Hello, Rina'), findsOneWidget);
    expect(find.text('Level A0'), findsOneWidget);
    expect(find.text('Hello! Introduce Yourself'), findsOneWidget);
  });

  testWidgets('the placement test stops at the first failed band', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester, withProfile: false);
    await tapText(tester, 'Continue');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Study');
    await tapText(tester, 'Continue');
    await tapText(tester, 'Continue');
    await tester.enterText(find.byType(TextFormField), 'Karim');
    await tester.pumpAndSettle();
    await tapText(tester, 'Continue');
    await tapText(tester, 'Take the placement test');

    // Answer all four A1 questions wrongly: any choice that is not correct.
    final bands = parsePlacement(File(placementAssetPath).readAsStringSync());
    for (final question in bands.first.questions) {
      await tapText(
        tester,
        question.options.firstWhere((option) => !option.isCorrect).answer,
      );
      await tapText(tester, 'Check');
    }

    expect(find.text('Your starting level: A0'), findsOneWidget);
  });

  testWidgets('a lesson saves progress, mistakes and review words', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    final lesson = bundledLesson('a1-daily-routine');

    await openLesson(tester, 'a1-daily-routine');
    expect(find.text('What you will learn'), findsOneWidget);
    await tapText(tester, 'Start practice');
    await answerAll(tester, lesson.practice, correctly: false);
    await answerAll(tester, lesson.assessment);

    expect(find.text('Score: 100%'), findsOneWidget);
    final profileId = (await app.db.select(app.db.userProfiles).getSingle()).id;
    final progress = await DriftProgressRepository(app.db)
        .lessonProgress(profileId);
    expect(progress.single.status, LessonStatus.completed);
    expect(progress.single.bestScorePercent, 100);
    expect(
      await app.db.select(app.db.userAnswers).get(),
      hasLength(lesson.practice.length + lesson.assessment.length),
    );
    expect(
      await app.db.select(app.db.mistakeNotebook).get(),
      hasLength(lesson.practice.length),
    );
    final words = lesson.vocabularyIds.length;
    expect(
      await app.db.select(app.db.vocabularyReviewSchedule).get(),
      hasLength(words),
    );

    await tapText(tester, 'Done');
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Score: 100%'), findsNothing);

    // The words added by the lesson are due, and can be reviewed.
    await tester.tap(tab('Practice'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Vocabulary flashcards');
    for (var card = 0; card < words; card++) {
      await tapText(tester, 'Show answer');
      await tapText(tester, 'Good');
    }
    expect(find.text('Session complete'), findsOneWidget);
    expect(
      await app.db.select(app.db.vocabularyReviewHistory).get(),
      hasLength(words),
    );
  });

  testWidgets('a failed assessment does not complete the lesson', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    final lesson = bundledLesson('a1-daily-routine');

    await openLesson(tester, 'a1-daily-routine');
    await tapText(tester, 'Start practice');
    await answerAll(tester, lesson.practice);
    await answerAll(tester, lesson.assessment, correctly: false);

    expect(find.text('Score: 0%'), findsOneWidget);
    final row = await app.db.select(app.db.userLessonProgress).getSingle();
    expect(row.status, 'inProgress');
  });

  testWidgets('higher levels stay locked', (tester) async {
    await TestApp().pump(tester);

    await tester.tap(tab('Learn'));
    await tester.pumpAndSettle();

    // The learner's own level is open; lower levels open on request.
    expect(find.text('0 of 6 lessons completed'), findsWidgets);
    expect(find.text('Hello! Introduce Yourself'), findsNothing);
    await tapText(tester, 'A0 · Absolute Beginner');
    expect(find.text('Hello! Introduce Yourself'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('C1 · Advanced'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Disagreeing Diplomatically'), findsNothing);
    expect(find.text('Locked until you reach this level.'), findsWidgets);
  });

  testWidgets('speaking compares and saves what was recognized', (
    tester,
  ) async {
    final app = TestApp()..microphone.transcript = 'something else';
    await app.pump(tester);
    await tester.tap(tab('Practice'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Speaking practice');

    await tapText(tester, 'Start speaking');

    expect(find.text('Recognized: something else'), findsOneWidget);
    expect(await app.db.select(app.db.speakingAttempts).get(), hasLength(1));
  });

  testWidgets('speaking explains when recognition is unavailable', (
    tester,
  ) async {
    final app = TestApp()..microphone.available = false;
    await app.pump(tester);
    await tester.tap(tab('Practice'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Speaking practice');

    await tapText(tester, 'Start speaking');

    expect(
      find.textContaining('Speech recognition is not available'),
      findsOneWidget,
    );
    expect(await app.db.select(app.db.speakingAttempts).get(), isEmpty);
  });

  testWidgets('dictation plays audio and reports a missing voice', (
    tester,
  ) async {
    final app = TestApp();
    await app.pump(tester);
    await tester.tap(tab('Practice'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Dictation');

    await tester.tap(find.byTooltip('Listen'));
    await tester.pumpAndSettle();
    expect(app.speech.spoken, hasLength(1));
    await tester.enterText(find.byType(TextField), app.speech.spoken.single);
    await tester.pumpAndSettle();
    await tapText(tester, 'Check');
    expect(find.textContaining('words matched'), findsOneWidget);

    app.speech.available = false;
    await tester.tap(find.byTooltip('Listen').first);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('text-to-speech is not available'),
      findsOneWidget,
    );
  });

  testWidgets('deleting history needs confirmation', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await app.db.customStatement(
      'INSERT INTO user_xp_history (profile_id, points, reason, source_key, '
      "earned_at) VALUES (1, 5, 'r', 'k', '2026-01-01T00:00:00.000Z')",
    );
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();

    await tapText(tester, 'Delete learning history');
    await tapText(tester, 'Cancel');
    expect(await app.db.select(app.db.userXpHistory).get(), hasLength(1));

    await tapText(tester, 'Delete learning history');
    await tapText(tester, 'Delete');
    expect(await app.db.select(app.db.userXpHistory).get(), isEmpty);
    expect(await app.db.select(app.db.userProfiles).get(), hasLength(1));
  });

  testWidgets('deleting the profile returns to onboarding', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();

    await tapText(tester, 'Delete profile');
    await tapText(tester, 'Delete');

    expect(find.text('Welcome to FluentPath'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });
}

import 'dart:io';
import 'dart:math';

import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/onboarding/data/placement_providers.dart';
import 'package:fluentpath/features/onboarding/domain/placement_engine.dart';
import 'package:fluentpath/features/progress/domain/recommendation_engine.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/quiz/domain/answer_checker.dart';
import 'package:fluentpath/features/quiz/domain/quiz_session.dart';
import 'package:fluentpath/features/speech_practice/domain/transcript_comparison.dart';
import 'package:fluentpath/features/vocabulary/domain/review_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/content_fixtures.dart';

void main() {
  group('answers and quizzes', () {
    final blank = Exercise(
      id: 'x',
      type: ExerciseType.fillBlank,
      skill: Skill.grammar,
      prompt: text('I ___ go.'),
      explanation: text('why'),
      options: const [AnswerOption(answer: "don't", isCorrect: true)],
    );

    test('ignores case, spacing, curly apostrophes and end punctuation', () {
      for (final answer in ["don't", '  DON’T  ', "don't."]) {
        expect(AnswerChecker.isCorrect(blank, answer), isTrue, reason: answer);
      }
      for (final answer in ['dont', "doesn't", '', '.']) {
        expect(AnswerChecker.isCorrect(blank, answer), isFalse, reason: answer);
      }
    });

    test('choices are shuffled, so the first is not always correct', () {
      final positions = {
        for (var seed = 0; seed < 40; seed++)
          QuizSession([
            choice('q'),
          ], random: Random(seed)).currentChoices.indexOf('option 0'),
      };

      expect(positions, {0, 1, 2});
    });

    test('scores once per question and cannot be answered twice', () {
      final session = QuizSession([choice('a'), choice('b')]);

      session.submit('option 0');
      expect(() => session.submit('option 0'), throwsStateError);
      session.advance();
      expect(session.advance, throwsStateError);
      session.submit('option 1');
      session.advance();

      expect(session.isFinished, isTrue);
      expect(session.scorePercent, 50);
    });
  });

  group('placement', () {
    test('the bundled questions are valid, in level order', () {
      final bands = parsePlacement(File(placementAssetPath).readAsStringSync());

      expect(bands.map((band) => band.levelCode), [
        'A1',
        'A2',
        'B1',
        'B2',
        'C1',
      ]);
      final ids = <String>{};
      for (final band in bands) {
        expect(band.questions, hasLength(4));
        for (final question in band.questions) {
          expect(ids.add(question.id), isTrue);
          expect(question.options.where((o) => o.isCorrect), hasLength(1));
          expect(
            question.options.map((o) => o.answer).toSet(),
            hasLength(3),
            reason: question.id,
          );
        }
      }
    });

    test('three of four passes; two does not', () {
      expect(PlacementEngine.passes(3, 4), isTrue);
      expect(PlacementEngine.passes(2, 4), isFalse);
      expect(PlacementEngine.passes(0, 0), isFalse);
    });

    test('places at the first band not mastered, or A0', () {
      String place(String level, int correct, {bool first = false}) =>
          PlacementEngine.levelAfterFailure(
            level,
            correct,
            4,
            isFirstBand: first,
          );

      expect(place('A1', 1, first: true), 'A0');
      expect(place('A1', 2, first: true), 'A1');
      expect(place('B1', 0), 'B1');
    });
  });

  group('streaks and study time', () {
    test('grows on consecutive days and ignores repeats', () {
      var streak = const Streak();
      for (final day in ['2026-12-31', '2026-12-31', '2027-01-01']) {
        streak = streak.recordActivity(day);
      }

      expect(streak.current, 2);
      expect(streak.longest, 2);
    });

    test('restarts after a missed day but keeps the longest', () {
      final streak = const Streak(
        current: 4,
        longest: 4,
        lastActiveDate: '2026-03-01',
      ).recordActivity('2026-03-03');

      expect(streak.current, 1);
      expect(streak.longest, 4);
    });

    test('a clock moved backwards changes nothing', () {
      const streak = Streak(
        current: 2,
        longest: 2,
        lastActiveDate: '2026-05-05',
      );

      expect(streak.recordActivity('2026-05-01').current, 2);
    });

    test('shows zero once a day has been missed', () {
      const streak = Streak(
        current: 3,
        longest: 3,
        lastActiveDate: '2026-05-05',
      );

      expect(streak.visibleOn('2026-05-06'), 3);
      expect(streak.visibleOn('2026-05-07'), 0);
    });

    test('ignores glances and caps idle screens', () {
      expect(StudyTime.countable(const Duration(seconds: 4)), 0);
      expect(StudyTime.countable(const Duration(seconds: 90)), 90);
      expect(StudyTime.countable(const Duration(hours: 5)), 1800);
    });
  });

  group('level progression', () {
    test('needs every lesson passed with a high average', () {
      expect(LevelProgression.canAdvance([80, 90]), isTrue);
      expect(LevelProgression.canAdvance([70, 80]), isFalse);
      expect(LevelProgression.canAdvance([100, null]), isFalse);
      expect(LevelProgression.canAdvance([100, 60]), isFalse);
      expect(LevelProgression.canAdvance([]), isFalse);
    });

    test('unlocks the current level and below only', () {
      expect(LevelProgression.isUnlocked('A1', 'B1'), isTrue);
      expect(LevelProgression.isUnlocked('B2', 'B1'), isFalse);
      expect(LevelProgression.nextLevel('C1'), isNull);
    });
  });

  group('recommendations', () {
    const engine = LearningRecommendationEngine();

    test('a new learner is sent to the first lesson', () {
      final result = engine.recommend(
        const LearningSnapshot(
          lessons: [
            LessonState(lessonId: 'a'),
            LessonState(lessonId: 'b'),
          ],
        ),
      );

      expect(result.single.kind, RecommendationKind.nextLesson);
      expect(result.single.lessonId, 'a');
    });

    test('puts due reviews and mistakes before lessons', () {
      final result = engine.recommend(
        const LearningSnapshot(
          lessons: [LessonState(lessonId: 'a', started: true)],
          dueReviews: 4,
          openMistakes: 3,
        ),
      );

      expect(result.map((item) => item.kind), [
        RecommendationKind.reviewVocabulary,
        RecommendationKind.reviseMistakes,
        RecommendationKind.continueLesson,
      ]);
    });

    test('flags the weakest skill only with enough evidence', () {
      final result = engine.recommend(
        const LearningSnapshot(
          lessons: [],
          skills: [
            SkillAccuracy(skill: 'reading', correct: 0, total: 2),
            SkillAccuracy(skill: 'grammar', correct: 3, total: 10),
            SkillAccuracy(skill: 'vocabulary', correct: 5, total: 10),
          ],
        ),
      );

      expect(result.single.skill, 'grammar');
    });

    test('suggests retrying a weak lesson and listening after a gap', () {
      final result = engine.recommend(
        const LearningSnapshot(
          lessons: [
            LessonState(
              lessonId: 'a',
              started: true,
              completed: true,
              bestScorePercent: 70,
            ),
          ],
          daysSinceListening: 5,
        ),
      );

      expect(result.map((item) => item.kind), [
        RecommendationKind.retryLesson,
        RecommendationKind.practiseListening,
      ]);
    });
  });

  group('spaced repetition', () {
    final scheduler = ReviewScheduler(enableFuzzing: false);
    final start = DateTime.utc(2026, 1, 1);

    test('one correct answer never makes a word mastered', () {
      for (final rating in ReviewRating.values) {
        final card = scheduler.review(ReviewCard.fresh(start), rating, start);
        expect(card.isMastered, isFalse, reason: rating.name);
        expect(card.repetitions, 1);
      }
    });

    test('repeated recall lengthens intervals until mastery', () {
      var card = ReviewCard.fresh(start);
      var now = start;
      final gaps = <Duration>[];
      for (var review = 0; review < 8; review++) {
        card = scheduler.review(card, ReviewRating.good, now);
        gaps.add(card.dueAt.difference(now));
        now = card.dueAt;
      }

      expect(card.state, ReviewState.review);
      expect(gaps.last, greaterThan(gaps[2]));
      expect(card.isMastered, isTrue);
    });

    test('forgetting counts a lapse and shortens the interval', () {
      var card = ReviewCard.fresh(start);
      var now = start;
      for (var review = 0; review < 5; review++) {
        card = scheduler.review(card, ReviewRating.good, now);
        now = card.dueAt;
      }
      final stable = card.stability!;

      card = scheduler.review(card, ReviewRating.again, now);

      expect(card.lapses, 1);
      expect(card.state, ReviewState.relearning);
      expect(card.stability, lessThan(stable));
      expect(card.isMastered, isFalse);
    });
  });

  group('transcript comparison', () {
    test('ignores case and punctuation', () {
      final result = TranscriptComparison.of(
        "Hello! I'm Karim.",
        'hello i’m karim',
      );

      expect(result.isExact, isTrue);
      expect(result.matched, 3);
    });

    test('marks missing and extra words in place', () {
      final result = TranscriptComparison.of(
        'I am a student',
        'I am very student',
      );

      expect(result.matched, 3);
      expect(result.expected, 4);
      expect(
        [for (final word in result.words) (word.word, word.match)],
        [
          ('i', WordMatch.matched),
          ('am', WordMatch.matched),
          ('very', WordMatch.extra),
          ('a', WordMatch.missing),
          ('student', WordMatch.matched),
        ],
      );
    });

    test('an empty answer matches nothing', () {
      final result = TranscriptComparison.of('Good morning', '');

      expect(result.matched, 0);
      expect(result.isExact, isFalse);
    });
  });
}

import 'package:drift/native.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/content/data/content_importer.dart';
import 'package:fluentpath/features/content/data/drift_content_repository.dart';
import 'package:fluentpath/features/mistakes/data/drift_mistake_repository.dart';
import 'package:fluentpath/features/progress/data/drift_activity_repository.dart';
import 'package:fluentpath/features/progress/data/drift_progress_repository.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/progress/domain/study_service.dart';
import 'package:fluentpath/features/speech_practice/data/drift_speaking_repository.dart';
import 'package:fluentpath/features/speech_practice/domain/speaking_repository.dart';
import 'package:fluentpath/features/speech_practice/domain/transcript_comparison.dart';
import 'package:fluentpath/features/vocabulary/data/drift_study_vocabulary_repository.dart';
import 'package:fluentpath/features/vocabulary/domain/review_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/content_fixtures.dart';
import '../helpers/database_fixtures.dart';

void main() {
  late AppDatabase db;
  late int profileId;
  late DriftActivityRepository activity;
  late DriftMistakeRepository mistakes;
  late DriftStudyVocabularyRepository words;
  late StudyService study;
  var now = DateTime(2026, 6, 1, 10);
  DateTime clock() => now;

  setUp(() async {
    now = DateTime(2026, 6, 1, 10);
    db = AppDatabase(NativeDatabase.memory());
    await ContentImporter(db).importPacks([testPack()]);
    profileId = await createProfile(db);
    final progress = DriftProgressRepository(db, clock: clock);
    activity = DriftActivityRepository(db, clock: clock);
    mistakes = DriftMistakeRepository(db, progress, clock: clock);
    words = DriftStudyVocabularyRepository(
      db,
      DriftContentRepository(db),
      scheduler: ReviewScheduler(enableFuzzing: false),
      clock: clock,
    );
    study = StudyService(progress, mistakes, activity);
  });
  tearDown(() => db.close());

  Future<bool> answer({required bool correct}) {
    now = now.add(const Duration(minutes: 1));
    return mistakes.recordOutcome(
      profileId,
      lessonId: 't-lesson',
      exerciseId: 't-p1',
      answer: correct ? 'option 0' : 'option 1',
      correctAnswer: 'option 0',
      category: 'grammar',
      explanation: 'why',
      isCorrect: correct,
    );
  }

  group('mistake notebook', () {
    test('counts repeats of the same mistake', () async {
      await answer(correct: false);
      await answer(correct: false);

      expect((await mistakes.open(profileId)).single.occurrences, 2);
    });

    test('correct retries on the same day do not resolve it', () async {
      await answer(correct: false);
      await answer(correct: true);

      expect(await answer(correct: true), isFalse);
      expect(await mistakes.open(profileId), hasLength(1));
    });

    test('correct answers on two days resolve it', () async {
      await answer(correct: false);
      await answer(correct: true);
      now = now.add(const Duration(days: 1));

      expect(await answer(correct: true), isTrue);
      expect(await mistakes.open(profileId), isEmpty);
      expect(await mistakes.resolvedCount(profileId), 1);
    });

    test('a later wrong answer reopens it and restarts the count', () async {
      await answer(correct: false);
      await answer(correct: true);
      now = now.add(const Duration(days: 1));
      await answer(correct: true);
      await answer(correct: false);
      now = now.add(const Duration(days: 1));

      expect(await answer(correct: true), isFalse);
      expect(await mistakes.open(profileId), hasLength(1));
    });

    test('a correct answer alone creates nothing', () async {
      await answer(correct: true);

      expect(await mistakes.open(profileId), isEmpty);
    });
  });

  group('study activity', () {
    Future<void> log(Duration elapsed) => activity.logStudy(
      profileId,
      activity: 'lesson',
      startedAt: now,
      elapsed: elapsed,
    );

    test('adds up today and builds a streak', () async {
      await log(const Duration(minutes: 4));
      await log(const Duration(minutes: 2));
      now = now.add(const Duration(days: 1));
      await log(const Duration(minutes: 1));

      final week = await activity.recentDays(profileId);
      expect(week, hasLength(7));
      expect(week[5].seconds, 360);
      expect(week.last.seconds, 60);
      expect((await activity.streak(profileId)).current, 2);
      expect(await activity.sessionCount(profileId, 'lesson'), 3);
      expect(await activity.daysSince(profileId, 'lesson'), 0);
      expect(await activity.daysSince(profileId, 'listening'), isNull);
    });

    test('a glance records nothing, not even a streak', () async {
      await log(const Duration(seconds: 2));

      expect((await activity.streak(profileId)).current, 0);
      expect(await activity.sessionCount(profileId, 'lesson'), 0);
    });

    test('meeting the daily goal is rewarded once', () async {
      await log(const Duration(minutes: 20));
      await log(const Duration(minutes: 5));

      expect(await activity.totalXp(profileId), XpRules.dailyGoalMet);
    });

    test('repeating a lesson or challenge earns no more XP', () async {
      for (var attempt = 0; attempt < 3; attempt++) {
        await study.finishAssessment(
          profileId,
          lessonId: 't-lesson',
          scorePercent: 100,
        );
        await activity.completeChallenge(profileId, 'quiz');
      }

      expect(
        await activity.totalXp(profileId),
        XpRules.lessonCompleted + XpRules.dailyChallenge,
      );
      expect(await activity.isChallengeDone(profileId, 'quiz'), isTrue);
    });

    test('a failing score completes and rewards nothing', () async {
      final passed = await study.finishAssessment(
        profileId,
        lessonId: 't-lesson',
        scorePercent: 69,
      );

      expect(passed, isFalse);
      expect(await activity.totalXp(profileId), 0);
    });

    test('skill accuracy comes from recorded answers', () async {
      await answer(correct: true);
      await answer(correct: false);

      final skill = (await activity.skillAccuracy(profileId)).single;
      expect((skill.skill, skill.correct, skill.total), ('grammar', 1, 2));
    });

    test('badges are granted once and kept', () async {
      const totals = LearnerTotals(lessonsCompleted: 1);

      await activity.syncAchievements(profileId, totals);

      expect(
        await activity.syncAchievements(profileId, const LearnerTotals()),
        {'firstLesson'},
      );
    });

    test('clearing history keeps the profile and the content', () async {
      await answer(correct: false);
      await log(const Duration(minutes: 20));
      await words.addToReview(profileId, ['t-word']);
      await words.rate(profileId, 't-word', ReviewRating.good);
      await DriftSpeakingRepository(db).saveAttempt(
        profileId,
        mode: SpeakingMode.speaking,
        expectedText: 'a b',
        transcript: 'a',
        comparison: TranscriptComparison.of('a b', 'a'),
        duration: const Duration(seconds: 3),
      );

      await activity.clearHistory(profileId);

      for (final table in [
        'user_answers',
        'mistake_notebook',
        'learning_sessions',
        'user_vocabulary',
        'vocabulary_review_schedule',
        'vocabulary_review_history',
        'speaking_attempts',
        'pronunciation_results',
        'user_xp_history',
        'learning_streaks',
      ]) {
        final row = await db
            .customSelect('SELECT COUNT(*) AS n FROM $table')
            .getSingle();
        expect(row.read<int>('n'), 0, reason: table);
      }
      expect(await db.select(db.userProfiles).get(), hasLength(1));
      expect(await db.select(db.lessons).get(), hasLength(1));
    });
  });

  group('vocabulary review', () {
    test('a new word is due now and rating schedules it later', () async {
      await words.addToReview(profileId, ['t-word']);
      expect(await words.dueCards(profileId), hasLength(1));

      await words.rate(profileId, 't-word', ReviewRating.good);

      expect(await words.dueCards(profileId), isEmpty);
      final card = (await words.status(profileId, 't-word')).card!;
      expect(card.repetitions, 1);
      expect(card.step, isNotNull);
      now = card.dueAt.toLocal().add(const Duration(seconds: 1));
      expect(await words.dueCards(profileId), hasLength(1));
    });

    test('adding again keeps the schedule', () async {
      await words.addToReview(profileId, ['t-word']);
      await words.rate(profileId, 't-word', ReviewRating.easy);

      await words.addToReview(profileId, ['t-word']);

      expect((await words.status(profileId, 't-word')).card!.repetitions, 1);
    });

    test('stats report retention from review history', () async {
      await words.addToReview(profileId, ['t-word']);
      await words.rate(profileId, 't-word', ReviewRating.good);
      await words.rate(profileId, 't-word', ReviewRating.again);

      final stats = await words.stats(profileId);

      expect((stats.reviews, stats.remembered, stats.reviewedWords), (2, 1, 1));
      expect(stats.mastered, 0);
    });

    test('favorites and notes appear in the notebook', () async {
      await words.setFavorite(profileId, 't-word', true);
      await words.saveNote(profileId, 't-word', '  my note ');

      final entry = (await words.notebook(profileId)).single;

      expect(entry.status.note, 'my note');
      expect(entry.status.card, isNull);
      await words.setFavorite(profileId, 't-word', false);
      await words.saveNote(profileId, 't-word', '');
      expect(await words.notebook(profileId), isEmpty);
    });

    test('rating a word outside the queue fails', () {
      expect(
        words.rate(profileId, 't-word', ReviewRating.good),
        throwsStateError,
      );
    });
  });

  test('speaking attempts are saved as word matches', () async {
    final speaking = DriftSpeakingRepository(db, clock: clock);
    await speaking.saveAttempt(
      profileId,
      mode: SpeakingMode.shadowing,
      expectedText: 'good morning',
      transcript: 'good evening',
      comparison: TranscriptComparison.of('good morning', 'good evening'),
      duration: const Duration(seconds: 5),
    );

    final item = (await speaking.history(profileId)).single;

    expect((item.matched, item.expected), (1, 2));
  });
}

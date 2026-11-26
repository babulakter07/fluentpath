import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/content/data/content_importer.dart';
import 'package:fluentpath/features/profile/data/drift_profile_repository.dart';
import 'package:fluentpath/features/profile/domain/learner_profile.dart';
import 'package:fluentpath/features/progress/data/drift_progress_repository.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/content_fixtures.dart';
import '../helpers/database_fixtures.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late DriftProfileRepository profiles;
  late DriftProgressRepository progress;
  var now = DateTime.utc(2026, 6, 1, 10);

  setUp(() async {
    now = DateTime.utc(2026, 6, 1, 10);
    db = AppDatabase(NativeDatabase.memory());
    await ContentImporter(db).importPacks([testPack()]);
    profiles = DriftProfileRepository(db, clock: () => now);
    progress = DriftProgressRepository(db, clock: () => now);
  });
  tearDown(() => db.close());

  Future<int> count(String table) async {
    final row = await db
        .customSelect('SELECT COUNT(*) AS total FROM $table')
        .getSingle();
    return row.read<int>('total');
  }

  group('profiles', () {
    test('stores a trimmed name, preferences and goals', () async {
      await profiles.create(
        const NewLearnerProfile(
          displayName: '  রিনা  ',
          levelCode: 'A1',
          dailyStudyMinutes: 20,
          goals: {LearningGoal.study, LearningGoal.jobSearch},
        ),
      );

      final active = (await profiles.activeProfile())!;

      expect(active.displayName, 'রিনা');
      expect(active.dailyStudyMinutes, 20);
      expect(active.goals, {LearningGoal.study, LearningGoal.jobSearch});
      expect(active.createdAt, now);
      expect(await count('learning_streaks'), 1);
    });

    test('rejects invalid input without writing anything', () async {
      await expectLater(
        profiles.create(
          const NewLearnerProfile(
            displayName: '   ',
            levelCode: 'A1',
            dailyStudyMinutes: 1,
            goals: {},
          ),
        ),
        throwsA(
          isA<InvalidProfile>().having(
            (error) => error.problems,
            'problems',
            ProfileProblem.values.toSet(),
          ),
        ),
      );

      expect(await count('user_profiles'), 0);
    });

    test('an unknown level rolls back and keeps the active profile', () async {
      final first = await profiles.create(newLearner);

      await expectLater(
        profiles.create(
          const NewLearnerProfile(
            displayName: 'Other',
            levelCode: 'Z9',
            dailyStudyMinutes: 15,
            goals: {LearningGoal.study},
          ),
        ),
        throwsA(anything),
      );

      expect(await count('user_profiles'), 1);
      expect((await profiles.activeProfile())!.id, first.id);
    });

    test('only the newest profile is active', () async {
      await profiles.create(newLearner);
      final second = await profiles.create(newLearner);

      expect((await profiles.activeProfile())!.id, second.id);
      final active = await (db.select(
        db.userProfiles,
      )..where((profile) => profile.isActive)).get();
      expect(active, hasLength(1));
    });

    test('deleting one profile removes only its data', () async {
      final keep = (await profiles.create(newLearner)).id;
      final remove = (await profiles.create(newLearner)).id;
      for (final id in [keep, remove]) {
        await progress.startLesson(id, 't-lesson');
        await progress.saveAnswer(
          id,
          exerciseId: 't-p1',
          answer: 'x',
          isCorrect: false,
        );
      }

      await profiles.delete(remove);

      expect(await progress.recentAnswers(remove), isEmpty);
      expect(await progress.recentAnswers(keep), hasLength(1));
      expect(await progress.lessonProgress(keep), hasLength(1));
      expect(await count('user_learning_goals'), 1);
      expect(await count('learning_streaks'), 1);
      expect(await count('lessons'), 1);
    });
  });

  group('progress', () {
    late int profileId;
    setUp(() async => profileId = (await profiles.create(newLearner)).id);

    test('starting twice keeps the original start time', () async {
      final firstStart = now;
      await progress.startLesson(profileId, 't-lesson');
      now = now.add(const Duration(days: 1));
      await progress.startLesson(profileId, 't-lesson');

      final stored = (await progress.lessonProgress(profileId)).single;
      expect(stored.status, LessonStatus.inProgress);
      expect(stored.startedAt, firstStart);
    });

    test('revisiting never lowers the score or moves completion', () async {
      final firstCompletion = now;
      await progress.completeLesson(profileId, 't-lesson', scorePercent: 90);
      now = now.add(const Duration(days: 2));
      await progress.completeLesson(profileId, 't-lesson', scorePercent: 40);
      await progress.startLesson(profileId, 't-lesson');

      final stored = (await progress.lessonProgress(profileId)).single;
      expect(stored.status, LessonStatus.completed);
      expect(stored.bestScorePercent, 90);
      expect(stored.completedAt, firstCompletion);
    });

    test('rejects an impossible score', () {
      expect(
        () => progress.completeLesson(profileId, 't-lesson', scorePercent: 101),
        throwsRangeError,
      );
    });

    test('returns the newest answers first', () async {
      for (final answer in ['first', 'second']) {
        await progress.saveAnswer(
          profileId,
          exerciseId: 't-p1',
          answer: answer,
          isCorrect: false,
        );
        now = now.add(const Duration(minutes: 1));
      }

      final answers = await progress.recentAnswers(profileId);

      expect(answers.map((record) => record.answer), ['second', 'first']);
    });
  });

  group('database constraints', () {
    late int profileId;
    setUp(() async => profileId = (await profiles.create(newLearner)).id);

    Future<void> rejects(String sql) =>
        expectLater(db.customStatement(sql), throwsA(anything), reason: sql);

    test('foreign keys reject references to missing rows', () async {
      await expectLater(
        progress.saveAnswer(
          profileId,
          exerciseId: 'missing',
          answer: 'x',
          isCorrect: false,
        ),
        throwsA(anything),
      );
      await expectLater(
        progress.startLesson(999, 't-lesson'),
        throwsA(anything),
      );
    });

    test('content with learner history cannot be deleted', () async {
      await progress.startLesson(profileId, 't-lesson');

      await rejects("DELETE FROM lessons WHERE id = 't-lesson'");
    });

    test('check constraints reject impossible values', () async {
      await rejects(
        'INSERT INTO daily_learning_goals '
        '(profile_id, local_date, target_minutes) '
        "VALUES ($profileId, '1 June', 10)",
      );
      await rejects(
        'UPDATE learning_streaks SET current_days = 5, longest_days = 1',
      );
      await rejects(
        'INSERT INTO audio_assets (id, pack_id, relative_path) '
        "VALUES ('a', 'p', '../outside.mp3')",
      );
    });

    test('the same XP source cannot be rewarded twice', () async {
      Future<void> award() => db
          .into(db.userXpHistory)
          .insert(
            UserXpHistoryCompanion.insert(
              profileId: profileId,
              points: 10,
              reason: 'lessonCompleted',
              sourceKey: 'lesson:t-lesson',
              earnedAt: now,
            ),
          );

      await award();

      await expectLater(award(), throwsA(anything));
    });
  });

  test('learner data survives closing, reopening and reimporting', () async {
    final directory = Directory.systemTemp.createTempSync('fluentpath_data');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File(p.join(directory.path, 'test.sqlite'));

    var onDisk = AppDatabase(NativeDatabase(file));
    await ContentImporter(onDisk).importPacks(bundledPacks());
    final id = await createProfile(onDisk);
    await DriftProgressRepository(onDisk)
        .completeLesson(id, 'a0-introduce-yourself', scorePercent: 100);
    await onDisk.close();

    onDisk = AppDatabase(NativeDatabase(file));
    addTearDown(onDisk.close);
    expect(await ContentImporter(onDisk).importPacks(bundledPacks()), isEmpty);
    final reopened = await DriftProfileRepository(onDisk).activeProfile();
    expect(reopened!.id, id);
    final stored = await DriftProgressRepository(onDisk).lessonProgress(id);
    expect(stored.single.bestScorePercent, 100);
  });
}

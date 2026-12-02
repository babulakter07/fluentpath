import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/ai_tutor/domain/rule_based_tutor.dart';
import 'package:fluentpath/features/ai_tutor/domain/tutor_provider.dart';
import 'package:fluentpath/features/backup/data/drift_backup_repository.dart';
import 'package:fluentpath/features/backup/domain/backup_repository.dart';
import 'package:fluentpath/features/communication/domain/scenario.dart';
import 'package:fluentpath/features/content/data/content_importer.dart';
import 'package:fluentpath/features/content/data/drift_content_repository.dart';
import 'package:fluentpath/features/content/domain/content_pack.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/domain/content_validator.dart';
import 'package:fluentpath/features/progress/data/drift_activity_repository.dart';
import 'package:fluentpath/features/progress/data/drift_progress_repository.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/reading/domain/word_lookup.dart';
import 'package:fluentpath/features/reminders/domain/reminder_plan.dart';
import 'package:fluentpath/features/writing/data/drift_writing_repository.dart';
import 'package:fluentpath/features/writing/domain/writing_checker.dart';
import 'package:fluentpath/features/writing/domain/writing_prompt.dart';
import 'package:fluentpath/features/writing/domain/writing_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/content_fixtures.dart';
import '../helpers/database_fixtures.dart';

List<WritingPrompt> prompts() =>
    parseWritingPrompts(File(writingPromptsAsset).readAsStringSync());

List<Scenario> scenarios() =>
    parseScenarios(File(scenariosAsset).readAsStringSync());

String sha256Of(String text) => sha256.convert(utf8.encode(text)).toString();

void main() {
  const checker = RuleBasedWritingChecker();

  String fix(String text) =>
      RuleBasedWritingChecker.apply(text, checker.check(text));

  group('writing checker', () {
    const corrections = {
      'i am happy.': 'I am happy.',
      'She have a car.': 'She has a car.',
      "He don't know.": "He doesn't know.",
      'I ate a apple.': 'I ate an apple.',
      'It took an hour and a university.': 'It took an hour and a university.',
      'I waited a hour.': 'I waited an hour.',
      "I didn't went there.": "I didn't go there.",
      'I am agree with you.': 'I agree with you.',
      'We will discuss about it.': 'We will discuss it.',
      'The the report is ready.': 'The report is ready.',
      'I recieve emails.': 'I receive emails.',
      'Thank you for the informations.': 'Thank you for the information.',
      'Hello ,how are you?': 'Hello, how are you?',
      'I could of helped.': 'I could have helped.',
      'This is my first day at work': 'This is my first day at work.',
      'It is late. we should go.': 'It is late. We should go.',
    };
    for (final MapEntry(key: wrong, value: right) in corrections.entries) {
      test('"$wrong"', () => expect(fix(wrong), right));
    }

    const correct = [
      'Does he have a car?',
      'Let it have time to cool.',
      'I had had enough.',
      'She said that that was fine.',
      'Pay a one-off fee at a useful European office.',
      'Bring fruit, e.g. apples.',
      'The meeting is at 3.30 p.m. today.',
      'It is an honest answer.',
    ];
    for (final sentence in correct) {
      test('leaves "$sentence" alone', () => expect(fix(sentence), sentence));
    }

    // The worst failure for a learner is being told correct English is wrong.
    test('finds nothing in the correct English shipped with the app', () {
      final sentences = <String>[
        for (final prompt in prompts()) prompt.modelAnswer,
        for (final scenario in scenarios())
          for (final turn in scenario.turns) ...[turn.partner, ...turn.samples],
        for (final pack in bundledPacks()) ...[
          for (final word in pack.vocabulary)
            for (final example in word.examples) example.en,
          for (final lesson in pack.lessons) ...[
            for (final section in lesson.sections)
              if (section.kind != SectionKind.explanation) section.text.en,
            if (lesson.reading != null) lesson.reading!.bodyEn,
          ],
        ],
      ];
      final flagged = [
        for (final sentence in sentences)
          for (final issue in checker.check(sentence))
            '"${sentence.substring(issue.start, issue.end)}" -> '
                '"${issue.suggestion}" in: $sentence',
      ];
      expect(flagged, isEmpty, reason: flagged.join('\n'));
    });
  });

  test('writing prompts are complete and reach their own word targets', () {
    final all = prompts();
    expect(all.map((p) => p.id).toSet(), hasLength(all.length));
    expect(all.map((p) => p.levelCode).toSet(), containsAll(cefrLevelCodes));
    for (final prompt in all) {
      expect(
        wordCount(prompt.modelAnswer),
        greaterThanOrEqualTo(prompt.minimumWords),
        reason: prompt.id,
      );
    }
  });

  test('every scenario turn has samples that use a listed key phrase', () {
    final all = scenarios();
    expect(all.map((s) => s.id).toSet(), hasLength(all.length));
    expect(
      all.map((s) => s.category).toSet(),
      containsAll(ScenarioCategory.values),
    );
    for (final scenario in all) {
      for (final turn in scenario.turns) {
        expect(turn.samples, isNotEmpty, reason: scenario.id);
        expect(
          turn.samples.any((s) => turn.phrasesUsedIn(s).isNotEmpty),
          isTrue,
          reason: '${scenario.id}: ${turn.partner}',
        );
      }
    }
  });

  test('key phrases match whole words only', () {
    final turn = scenarios().first.turns.last;
    expect(turn.phrasesUsedIn('Goodbyes are hard'), isEmpty);
    expect(turn.phrasesUsedIn('OK, bye!'), ['bye']);
  });

  test('word lookup finds regular base forms', () {
    expect(baseForms('studies'), contains('study'));
    expect(baseForms('arrived,'), contains('arrive'));
    expect(baseForms('stopped'), contains('stop'));
    expect(baseForms('making'), contains('make'));
    expect(baseForms('123'), isEmpty);
  });

  group('reminders', () {
    const all = ReminderSettings(
      enabled: true,
      time: 21 * 60,
      categories: {...ReminderCategory.values},
    );

    test('nothing is planned while disabled', () {
      expect(planReminders(const ReminderSettings()), isEmpty);
    });

    test('quiet hours across midnight move reminders to their end', () {
      expect(all.isQuiet(23 * 60), isTrue);
      expect(all.isQuiet(3 * 60), isTrue);
      expect(all.isQuiet(7 * 60), isFalse);
      final plan = planReminders(all);
      expect(plan, hasLength(ReminderCategory.values.length));
      expect(plan.map((r) => r.time).toSet(), hasLength(plan.length));
      for (final reminder in plan) {
        expect(all.isQuiet(reminder.time), isFalse);
      }
    });
  });

  test('week keys are the Monday of the week', () {
    expect(weekKey(DateTime(2026, 11, 28, 23)), '2026-11-23');
    expect(weekKey(DateTime(2026, 11, 23)), '2026-11-23');
    expect(weekKey(DateTime(2026, 11, 29)), '2026-11-23');
  });

  group('with a database', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    Future<int> seed() async {
      await ContentImporter(db).importPacks(bundledPacks());
      final id = await createProfile(db);
      await DriftProgressRepository(db)
          .completeLesson(id, 'a1-daily-routine', scorePercent: 90);
      await DriftWritingRepository(db).save(
        id,
        kind: WritingKind.sentence,
        body: 'i like tea.',
        issues: checker.check('i like tea.'),
        source: checker.source,
      );
      await DriftActivityRepository(db).logStudy(
        id,
        activity: 'writing',
        startedAt: DateTime.now(),
        elapsed: const Duration(minutes: 3),
      );
      return id;
    }

    test('writing history, word goal and deletion', () async {
      final id = await seed();
      final repository = DriftWritingRepository(db);

      final entry = (await repository.history(id)).single;
      expect(entry.body, 'i like tea.');
      expect(entry.issueCount, 1);
      expect(await repository.wordsSince(id, DateTime(2000)), 3);
      await repository.setWeeklyWordGoal(id, 300);
      expect(await repository.weeklyWordGoal(id), 300);

      await repository.delete(id, entry.id);
      expect(await repository.history(id), isEmpty);
      expect(await db.select(db.writingCorrections).get(), isEmpty);
    });

    test('a backup restores everything that was deleted', () async {
      final id = await seed();
      final backups = DriftBackupRepository(db);
      final file = await backups.export();

      final xp = await DriftActivityRepository(db).totalXp(id);
      expect(xp, greaterThan(0));

      final summary = backups.inspect(file);
      expect(summary.profileNames, ['Learner']);
      expect(summary.lessonsCompleted, 1);

      await db.customStatement('DELETE FROM user_profiles');
      await backups.restore(file);

      expect((await db.select(db.userProfiles).getSingle()).id, id);
      expect(
        (await DriftProgressRepository(db).lessonProgress(id))
            .single
            .bestScorePercent,
        90,
      );
      expect(await DriftWritingRepository(db).history(id), hasLength(1));
      expect(await DriftActivityRepository(db).totalXp(id), xp);
      expect(await db.select(db.learningSessions).get(), hasLength(1));
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('a bad backup is refused and changes nothing', () async {
      await seed();
      final backups = DriftBackupRepository(db);
      final good = jsonDecode(await backups.export()) as Map<String, Object?>;
      final before = await db.select(db.userLessonProgress).get();

      String withData(void Function(Map<String, Object?> data) change) {
        final data =
            jsonDecode(good['data']! as String) as Map<String, Object?>;
        change(data);
        final encoded = jsonEncode(data);
        // A correct checksum, so the deeper checks are exercised.
        return jsonEncode({
          ...good,
          'data': encoded,
          'sha256': sha256Of(encoded),
        });
      }

      final cases = <String, BackupProblem>{
        'not json': BackupProblem.notABackup,
        '{"format":"other"}': BackupProblem.notABackup,
        jsonEncode({...good, 'schemaVersion': 99}): BackupProblem.tooNew,
        jsonEncode({...good, 'data': '{}'}): BackupProblem.damaged,
        // Refers to content that does not exist: fails inside the
        // transaction, after the old rows were deleted.
        withData((data) {
          final rows = data['user_lesson_progress']! as List<Object?>;
          (rows.first! as Map<String, Object?>)['lesson_id'] = 'missing';
        }): BackupProblem.unknownContent,
        // A column name that tries to be SQL.
        withData((data) {
          final rows = data['user_profiles']! as List<Object?>;
          (rows.first! as Map<String, Object?>)['id) VALUES (1); --'] = 1;
        }): BackupProblem.damaged,
      };
      for (final MapEntry(key: file, value: problem) in cases.entries) {
        await expectLater(
          backups.restore(file),
          throwsA(
            isA<BackupException>().having((e) => e.problem, 'problem', problem),
          ),
        );
        expect(await db.select(db.userLessonProgress).get(), before);
        expect(await db.select(db.userProfiles).get(), hasLength(1));
      }
    });

    test('the tutor uses lessons and admits what it cannot do', () async {
      await ContentImporter(db).importPacks(bundledPacks());
      final tutor = RuleBasedTutor(DriftContentRepository(db), checker);
      Future<TutorReply> ask(TutorTool tool, String input) => tutor.respond(
        TutorRequest(
          tool: tool,
          input: input,
          levelCode: 'A2',
          inBangla: false,
        ),
      );

      expect(tutor.requiresInternet, isFalse);
      expect(
        (await ask(TutorTool.correct, 'She have a pen.')).text,
        contains('She has a pen.'),
      );
      expect(
        (await ask(TutorTool.meaning, 'arrived')).text,
        contains('পৌঁছানো'),
      );
      expect(
        (await ask(TutorTool.meaning, 'zyzzyva')).text,
        contains('not in the app'),
      );
      final grammar = await ask(TutorTool.grammar, 'explain past simple');
      expect(grammar.text, contains('Past Simple'));
      expect(grammar.lessonId, isNotNull);
      expect((await ask(TutorTool.quiz, '')).text, contains('Answer'));
    });

    // What happens on a phone that already has the first version installed.
    test('updating the starter content keeps learner history', () async {
      final updated = bundledPacks();
      final original = updated.firstWhere((p) => p.levelCode == 'A1');
      final firstLesson = original.lessons.firstWhere(
        (l) => l.id == 'a1-daily-routine',
      );
      final installed = ContentPack(
        packId: original.packId,
        version: 1,
        levelCode: 'A1',
        grammarTopics: original.grammarTopics,
        vocabulary: original.vocabulary,
        courses: [
          PackCourse(
            id: original.courses.first.id,
            title: original.courses.first.title,
            modules: [
              for (final module in original.courses.first.modules)
                if (module.lessons.contains(firstLesson))
                  PackModule(
                    id: module.id,
                    title: module.title,
                    lessons: [firstLesson],
                  ),
            ],
          ),
        ],
      );
      final importer = ContentImporter(db);
      await importer.importPacks([installed]);
      final id = await createProfile(db);
      final progress = DriftProgressRepository(db);
      await progress.completeLesson(id, firstLesson.id, scorePercent: 80);
      final exercise = firstLesson.practice.first.id;
      await progress.saveAnswer(
        id,
        exerciseId: exercise,
        answer: 'x',
        isCorrect: false,
      );

      expect(await importer.importPacks(updated), hasLength(6));

      expect((await progress.lessonProgress(id)).single.bestScorePercent, 80);
      expect((await progress.recentAnswers(id)).single.exerciseId, exercise);
      expect(
        await DriftContentRepository(db).lessonsForLevel('A1'),
        hasLength(original.lessons.length),
      );
    });
  });
}

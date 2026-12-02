import 'package:drift/native.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/content/data/bundled_content_synchronizer.dart';
import 'package:fluentpath/features/content/data/content_importer.dart';
import 'package:fluentpath/features/content/data/drift_content_repository.dart';
import 'package:fluentpath/features/content/domain/content_validator.dart';
import 'package:fluentpath/features/progress/data/drift_progress_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/content_fixtures.dart';
import '../../helpers/database_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ContentImporter importer;
  late DriftContentRepository content;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    importer = ContentImporter(db);
    content = DriftContentRepository(db);
  });
  tearDown(() => db.close());

  test('imports the content in the app asset bundle, only once', () async {
    final synchronizer = BundledContentSynchronizer(importer, rootBundle);

    await synchronizer.synchronize();
    final firstVersions = await db.select(db.contentVersions).get();
    await synchronizer.synchronize();

    expect(firstVersions, hasLength(6));
    expect(await db.select(db.contentVersions).get(), firstVersions);
    final lessons = bundledPacks().expand((pack) => pack.lessons).toList();
    expect(await db.select(db.lessons).get(), hasLength(lessons.length));
    expect(
      await db.select(db.exercises).get(),
      hasLength(
        lessons.fold<int>(
          0,
          (total, l) => total + l.practice.length + l.assessment.length,
        ),
      ),
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('bundled content can be read back through the repository', () async {
    await importer.importPacks(bundledPacks());

    final levels = await content.levels();
    expect(levels.map((level) => level.code), cefrLevelCodes);
    for (final level in levels) {
      final authored = bundledPacks()
          .firstWhere((pack) => pack.levelCode == level.code)
          .lessons
          .toList();
      final summaries = await content.lessonsForLevel(level.code);
      // Teaching order survives the import.
      expect(summaries.map((s) => s.id), authored.map((l) => l.id));
      for (final (index, summary) in summaries.indexed) {
        final lesson = (await content.lesson(summary.id))!;
        expect(lesson.sections, isNotEmpty);
        expect(lesson.vocabulary, isNotEmpty);
        expect(lesson.practice, hasLength(authored[index].practice.length));
        expect(lesson.assessment, hasLength(authored[index].assessment.length));
        expect(lesson.readings, hasLength(1));
        for (final exercise in [...lesson.practice, ...lesson.assessment]) {
          expect(exercise.options.any((option) => option.isCorrect), isTrue);
        }
      }
    }
  });

  test('a lesson keeps its authored order and details', () async {
    final pack = bundledPacks().first;
    await importer.importPacks([pack]);
    final authored = pack.lessons.firstWhere(
      (lesson) => lesson.id == 'a0-introduce-yourself',
    );

    final lesson = (await content.lesson(authored.id))!;

    expect(
      lesson.sections.map((section) => section.text),
      authored.sections.map((section) => section.text),
    );
    expect(lesson.vocabulary.map((word) => word.id), authored.vocabularyIds);
    expect(
      lesson.practice.map((exercise) => exercise.id),
      authored.practice.map((exercise) => exercise.id),
    );
    final hello = lesson.vocabulary.first;
    expect(hello.synonyms, ['hi']);
    expect(hello.examples.single.en, 'Hello! How are you?');
  });

  test('an invalid pack changes nothing', () async {
    await expectLater(
      importer.importPacks([
        testPack(),
        testPack(practiceIds: ['t-p1', 't-p1']),
      ]),
      throwsA(isA<ContentValidationException>()),
    );

    expect(await db.select(db.lessons).get(), isEmpty);
    expect(await db.select(db.contentVersions).get(), isEmpty);
  });

  test('a database error part way through rolls everything back', () async {
    await importer.importPacks([testPack()]);
    // Passes validation but violates a database constraint during writing.
    await db.customStatement(
      'CREATE TRIGGER fail_exercise BEFORE INSERT ON exercises '
      "WHEN NEW.id = 't-new' BEGIN SELECT RAISE(ABORT, 'forced'); END",
    );

    await expectLater(
      importer.importPacks([
        testPack(version: 2, title: 'Changed', practiceIds: ['t-p1', 't-new']),
      ]),
      throwsA(anything),
    );

    final lesson = (await content.lesson('t-lesson'))!;
    expect(lesson.title.en, 'Lesson');
    expect(lesson.practice.map((exercise) => exercise.id), ['t-p1', 't-p2']);
    expect((await db.select(db.contentVersions).getSingle()).version, 1);
  });

  test('an update retires removed items and keeps learner history', () async {
    await importer.importPacks([testPack()]);
    final profileId = await createProfile(db);
    final progress = DriftProgressRepository(db);
    await progress.saveAnswer(
      profileId,
      exerciseId: 't-p2',
      answer: 'option 0',
      isCorrect: true,
    );
    await progress.completeLesson(profileId, 't-lesson', scorePercent: 80);

    final imported = await importer.importPacks([
      testPack(version: 2, title: 'Updated', practiceIds: ['t-p1']),
    ]);

    expect(imported, ['t-pack']);
    final lesson = (await content.lesson('t-lesson'))!;
    expect(lesson.title.en, 'Updated');
    expect(lesson.practice.map((exercise) => exercise.id), ['t-p1']);
    final removed = await (db.select(
      db.exercises,
    )..where((row) => row.id.equals('t-p2'))).getSingle();
    expect(removed.isRetired, isTrue);
    expect(await progress.recentAnswers(profileId), hasLength(1));
    expect(
      (await progress.lessonProgress(profileId)).single.bestScorePercent,
      80,
    );
  });

  test('an older pack never replaces a newer one', () async {
    await importer.importPacks([testPack(version: 3, title: 'Newer')]);

    final imported = await importer.importPacks([
      testPack(version: 2, title: 'Older'),
    ]);

    expect(imported, isEmpty);
    expect((await content.lesson('t-lesson'))!.title.en, 'Newer');
  });

  group('vocabulary search', () {
    setUp(
      () => importer.importPacks([
        testPack(
          vocabulary: [
            testWord('w-apple', 'apple', meaningBn: 'আপেল'),
            testWord('w-apply', 'Apply', meaningBn: 'আবেদন করা'),
            testWord('w-banana', 'banana', meaningBn: 'কলা'),
            testWord('w-percent', '100% sure', meaningBn: 'নিশ্চিত'),
          ],
        ),
      ]),
    );

    Future<List<String>> ids({
      String query = '',
      String? level,
      int limit = 30,
      int offset = 0,
    }) async {
      final results = await content.searchVocabulary(
        query: query,
        levelCode: level,
        limit: limit,
        offset: offset,
      );
      return [for (final word in results) word.id];
    }

    test('matches the start of the English word, ignoring case', () async {
      expect(
        await ids(query: ' APP '),
        unorderedEquals(['w-apple', 'w-apply']),
      );
      expect(await ids(query: 'ple'), isEmpty);
    });

    test('matches the Bangla meaning', () async {
      expect(await ids(query: 'আবেদন'), ['w-apply']);
    });

    test('treats wildcard characters literally', () async {
      expect(await ids(query: '%'), isEmpty);
      expect(await ids(query: '100%'), ['w-percent']);
      expect(await ids(query: '_'), isEmpty);
    });

    test('filters by level and pages without overlap', () async {
      expect(await ids(level: 'B2'), isEmpty);
      final first = await ids(level: 'A1', limit: 2);
      final second = await ids(level: 'A1', limit: 2, offset: 2);
      expect({...first, ...second}, hasLength(4));
    });
  });

  test('search stays fast with 20,000 words', () async {
    await importer.importPacks([testPack()]);
    await db.batch((batch) {
      batch.insertAll(db.vocabulary, [
        for (var index = 0; index < 20000; index++)
          VocabularyCompanion.insert(
            id: 'bulk-$index',
            packId: 'bulk',
            levelCode: 'A1',
            word: 'word${index.toString().padLeft(5, '0')}',
            partOfSpeech: 'noun',
            ipa: 'x',
            definitionEn: 'definition',
            meaningBn: 'অর্থ',
            category: 'bulk',
          ),
      ]);
    });

    final watch = Stopwatch()..start();
    final page = await content.searchVocabulary(
      query: 'word19',
      limit: 30,
      offset: 300,
    );
    watch.stop();

    expect(page, hasLength(30));
    // A loose ceiling that catches gross regressions, not a device benchmark.
    expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
  });
}

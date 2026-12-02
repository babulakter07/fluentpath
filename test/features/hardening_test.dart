import 'package:drift/native.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/ai_tutor/domain/rule_based_tutor.dart';
import 'package:fluentpath/features/ai_tutor/domain/tutor_provider.dart';
import 'package:fluentpath/features/content/data/content_importer.dart';
import 'package:fluentpath/features/content/data/drift_content_repository.dart';
import 'package:fluentpath/features/progress/data/drift_activity_repository.dart';
import 'package:fluentpath/features/reminders/data/reminder_service.dart';
import 'package:fluentpath/features/vocabulary/data/drift_study_vocabulary_repository.dart';
import 'package:fluentpath/features/writing/data/drift_writing_repository.dart';
import 'package:fluentpath/features/writing/domain/writing_checker.dart';
import 'package:fluentpath/features/writing/domain/writing_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../helpers/content_fixtures.dart';
import '../helpers/database_fixtures.dart';

void main() {
  group('reminder times', () {
    setUpAll(tz_data.initializeTimeZones);

    test('zones that phones report are all known', () {
      for (final zone in [
        'Asia/Dhaka',
        'Asia/Calcutta',
        'Asia/Kuala_Lumpur',
        'Asia/Kuwait',
        'Asia/Muscat',
        'Asia/Bahrain',
      ]) {
        expect(() => tz.getLocation(zone), returnsNormally, reason: zone);
      }
    });

    test('tomorrow keeps the clock time across a DST change', () {
      final newYork = tz.getLocation('America/New_York');
      // Clocks go forward in the night after 7 March 2026.
      final next = nextOccurrence(
        tz.TZDateTime(newYork, 2026, 3, 7, 20),
        19 * 60,
      );
      expect((next.day, next.hour, next.minute), (8, 19, 0));
    });

    test('a time later today stays today, across a month end too', () {
      final dhaka = tz.getLocation('Asia/Dhaka');
      final now = tz.TZDateTime(dhaka, 2026, 11, 30, 18);
      expect(nextOccurrence(now, 19 * 60).day, 30);
      final tomorrow = nextOccurrence(now, 7 * 60);
      expect((tomorrow.month, tomorrow.day), (12, 1));
    });
  });

  test('length limits count Bangla the way the database does', () {
    final formatter = CodePointLimitFormatter(4);
    TextEditingValue type(String before, String after) =>
        formatter.formatEditUpdate(
          TextEditingValue(text: before),
          TextEditingValue(text: after),
        );
    // Two visible characters, four code points.
    expect(type('', 'কিকি').text, 'কিকি');
    expect(type('কিকি', 'কিকিক').text, 'কিকি');
    expect(type('', 'কিকিকিকি').text.runes, hasLength(4));
  });

  group('with a database', () {
    late AppDatabase db;
    late int id;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await ContentImporter(db).importPacks(bundledPacks());
      id = await createProfile(db);
    });
    tearDown(() => db.close());

    test('loading lessons together matches loading them one by one', () async {
      final content = DriftContentRepository(db);
      final ids = [
        for (final summary in await content.lessonsForLevel('B1')) summary.id,
      ].reversed.toList();
      final together = await content.lessonsByIds([...ids, 'missing']);

      expect([for (final lesson in together) lesson.id], ids);
      for (final lesson in together) {
        final pack = bundledPacks()
            .expand((pack) => pack.lessons)
            .firstWhere((item) => item.id == lesson.id);
        expect(
          [for (final e in lesson.practice) e.id],
          [for (final e in pack.practice) e.id],
        );
        expect(
          [for (final e in lesson.assessment) e.id],
          [for (final e in pack.assessment) e.id],
        );
        expect(lesson.vocabulary, hasLength(pack.vocabularyIds.length));
        expect(
          lesson.practice.map((e) => e.options.length),
          pack.practice.map((e) => e.options.length),
        );
      }
    });

    test('saving writing again updates it instead of adding a copy', () async {
      const checker = RuleBasedWritingChecker();
      final writing = DriftWritingRepository(db);
      Future<int> save(String body, {int? replacing}) => writing.save(
        id,
        kind: WritingKind.paragraph,
        body: body,
        issues: checker.check(body),
        source: checker.source,
        replacing: replacing,
      );

      final first = await save('i like tea.');
      final second = await save('I like green tea.', replacing: first);

      expect(second, first);
      final entry = (await writing.history(id)).single;
      expect(entry.body, 'I like green tea.');
      expect(entry.issueCount, 0);
      expect(await writing.wordsSince(id, DateTime(2000)), 4);

      await writing.delete(id, first);
      final third = await save('A new start.', replacing: first);
      expect((await writing.history(id)).single.id, third);
    });

    test('a long Bangla note within the limit is saved', () async {
      final words = DriftStudyVocabularyRepository(
        db,
        DriftContentRepository(db),
      );
      final word = (await DriftContentRepository(db).searchVocabulary(limit: 1))
          .single;
      final note = '😀' * 500; // 500 code points, 1000 UTF-16 units.
      await words.saveNote(id, word.id, note);
      expect((await words.status(id, word.id)).note, note);
    });

    test('study pays the daily challenge part as it is logged', () async {
      final activity = DriftActivityRepository(db);
      Future<void> study(String name) => activity.logStudy(
        id,
        activity: name,
        startedAt: DateTime.now(),
        elapsed: const Duration(minutes: 2),
      );

      await study('lesson');
      expect(await activity.isChallengeDone(id, 'writing'), isFalse);
      await study('writing');
      await study('writing');
      expect(await activity.isChallengeDone(id, 'writing'), isTrue);
      expect(await activity.earnedSources(id, 'challenge:'), hasLength(1));
    });

    test('the tutor does not open lessons above the level', () async {
      final tutor = RuleBasedTutor(
        DriftContentRepository(db),
        const RuleBasedWritingChecker(),
      );
      final topic = (await DriftContentRepository(
        db,
      ).grammarTopics()).firstWhere((topic) => topic.levelCode == 'B1');
      Future<TutorReply> ask(String level) => tutor.respond(
        TutorRequest(
          tool: TutorTool.grammar,
          input: topic.title.en,
          levelCode: level,
          inBangla: false,
        ),
      );

      final locked = await ask('A0');
      expect(locked.lessonId, isNull);
      expect(locked.text, contains('unlocks at B1'));
      expect((await ask('B1')).lessonId, isNotNull);
    });
  });
}

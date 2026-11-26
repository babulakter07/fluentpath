import 'package:fluentpath/features/content/data/content_pack_parser.dart';
import 'package:fluentpath/features/content/domain/content_pack.dart';
import 'package:fluentpath/features/content/domain/content_validator.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/content_fixtures.dart';

void main() {
  const validator = ContentValidator();

  group('bundled content', () {
    test('every pack is structurally valid', () {
      expect(validator.validate(bundledPacks()), isEmpty);
    });

    test('covers every level once', () {
      expect(
        bundledPacks().map((pack) => pack.levelCode),
        unorderedEquals(cefrLevelCodes),
      );
    });

    test('every lesson is complete', () {
      for (final lesson in bundledPacks().expand((pack) => pack.lessons)) {
        expect(lesson.vocabularyIds, isNotEmpty, reason: lesson.id);
        expect(lesson.practice.length, 3, reason: lesson.id);
        expect(lesson.assessment.length, 3, reason: lesson.id);
        expect(lesson.reading, isNotNull, reason: lesson.id);
      }
    });

    test('Bangla fields contain Bangla script', () {
      final bangla = RegExp('[ঀ-৿]');
      for (final pack in bundledPacks()) {
        for (final word in pack.vocabulary) {
          expect(word.meaningBn, matches(bangla), reason: word.id);
        }
        for (final lesson in pack.lessons) {
          for (final section in lesson.sections) {
            expect(section.text.bn, matches(bangla), reason: lesson.id);
          }
        }
      }
    });
  });

  group('validator rejects', () {
    List<String> problemsFor(ContentPack pack) => validator.validate([pack]);

    test('duplicate exercise IDs', () {
      expect(
        problemsFor(testPack(practiceIds: ['t-p1', 't-p1'])),
        contains(contains('duplicate id')),
      );
    });

    test('a multiple choice question with two correct answers', () {
      final pack = testPack();
      pack.lessons.single.practice.add(choice('t-two', correct: 2));

      expect(problemsFor(pack), contains(contains('exactly one correct')));
    });

    test('an unknown level', () {
      expect(
        problemsFor(testPack(levelCode: 'Z9')),
        contains(contains('unknown level')),
      );
    });

    test('empty Bangla text', () {
      expect(
        problemsFor(
          testPack(vocabulary: [testWord('t-w', 'a', meaningBn: ' ')]),
        ),
        contains(contains('empty text')),
      );
    });

    test('IDs shared between packs', () {
      expect(
        validator.validate([testPack(), testPack()]),
        contains(contains('duplicate id')),
      );
    });
  });

  group('parser', () {
    const parser = ContentPackParser();

    Matcher failsWith(String fragment) => throwsA(
      isA<ContentValidationException>().having(
        (error) => error.problems.join(),
        'problems',
        contains(fragment),
      ),
    );

    test('rejects text that is not JSON', () {
      expect(
        () => parser.parse('{', sourceName: 'bad'),
        failsWith('not valid JSON'),
      );
    });

    test('rejects an unsupported format version', () {
      expect(
        () => parser.parse('{"formatVersion": 2}', sourceName: 'new'),
        failsWith('unsupported formatVersion'),
      );
    });

    test('names the path of a field with the wrong type', () {
      expect(
        () => parser.parse(
          '{"formatVersion":1,"packId":"p","contentVersion":"1"}',
          sourceName: 'p.json',
        ),
        failsWith('p.json.contentVersion'),
      );
    });
  });
}

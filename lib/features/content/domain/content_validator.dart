import 'package:fluentpath/features/content/domain/content_pack.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';

const List<String> cefrLevelCodes = ['A0', 'A1', 'A2', 'B1', 'B2', 'C1'];

class ContentValidationException implements Exception {
  const ContentValidationException(this.problems);

  final List<String> problems;

  @override
  String toString() => 'Invalid content:\n${problems.join('\n')}';
}

/// Structural and referential checks. It cannot judge whether English, Bangla
/// or IPA is correct; that needs human review.
class ContentValidator {
  const ContentValidator();

  static final RegExp _id = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

  /// Returns every problem found. IDs must be unique across all [packs].
  List<String> validate(List<ContentPack> packs) {
    final problems = <String>[];
    final seen = <String>{};

    void checkId(String kind, String id) {
      if (!_id.hasMatch(id)) problems.add('$kind "$id": malformed id');
      if (!seen.add('$kind:$id')) problems.add('$kind "$id": duplicate id');
    }

    void required(String where, String value) {
      if (value.trim().isEmpty) problems.add('$where: empty text');
    }

    void localized(String where, LocalizedText text) {
      required('$where (en)', text.en);
      required('$where (bn)', text.bn);
    }

    for (final pack in packs) {
      checkId('pack', pack.packId);
      if (pack.version < 1) problems.add('${pack.packId}: version below 1');
      if (!cefrLevelCodes.contains(pack.levelCode)) {
        problems.add('${pack.packId}: unknown level "${pack.levelCode}"');
      }
      if (pack.lessons.isEmpty) problems.add('${pack.packId}: no lessons');

      final topicIds = <String>{};
      for (final topic in pack.grammarTopics) {
        checkId('grammarTopic', topic.id);
        topicIds.add(topic.id);
        localized('${topic.id} title', topic.title);
        localized('${topic.id} summary', topic.summary);
      }

      final wordIds = <String>{};
      for (final entry in pack.vocabulary) {
        checkId('vocabulary', entry.id);
        wordIds.add(entry.id);
        required('${entry.id} word', entry.word);
        required('${entry.id} partOfSpeech', entry.partOfSpeech);
        required('${entry.id} ipa', entry.ipa);
        required('${entry.id} definition', entry.definitionEn);
        required('${entry.id} meaning', entry.meaningBn);
        required('${entry.id} category', entry.category);
        if (entry.examples.isEmpty) problems.add('${entry.id}: no example');
        for (final example in entry.examples) {
          localized(
            '${entry.id} example',
            LocalizedText(en: example.en, bn: example.bn),
          );
        }
        for (final (kind, terms) in [
          ('synonym', entry.synonyms),
          ('antonym', entry.antonyms),
        ]) {
          if (terms.toSet().length != terms.length) {
            problems.add('${entry.id}: repeated $kind');
          }
          for (final term in terms) {
            required('${entry.id} $kind', term);
          }
        }
      }

      for (final course in pack.courses) {
        checkId('course', course.id);
        localized('${course.id} title', course.title);
        if (course.modules.isEmpty) problems.add('${course.id}: no modules');
        for (final module in course.modules) {
          checkId('module', module.id);
          localized('${module.id} title', module.title);
          if (module.lessons.isEmpty) problems.add('${module.id}: no lessons');
        }
      }

      for (final lesson in pack.lessons) {
        checkId('lesson', lesson.id);
        final id = lesson.id;
        localized('$id title', lesson.title);
        localized('$id description', lesson.description);
        localized('$id objective', lesson.objective);
        if (lesson.estimatedMinutes < 1 || lesson.estimatedMinutes > 240) {
          problems.add('$id: estimatedMinutes out of range');
        }
        final topic = lesson.grammarTopicId;
        if (topic != null && !topicIds.contains(topic)) {
          problems.add('$id: unknown grammar topic "$topic"');
        }

        final kinds = lesson.sections.map((section) => section.kind).toSet();
        if (!kinds.contains(SectionKind.explanation)) {
          problems.add('$id: no explanation');
        }
        if (!kinds.contains(SectionKind.example)) {
          problems.add('$id: no example');
        }
        for (final section in lesson.sections) {
          localized('$id section', section.text);
          final isMistake = section.kind == SectionKind.commonMistake;
          final incorrect = section.incorrect?.trim() ?? '';
          if (isMistake != incorrect.isNotEmpty) {
            problems.add('$id: only common mistakes have an incorrect form');
          }
          if (isMistake && incorrect == section.text.en.trim()) {
            problems.add('$id: incorrect and correct sentences are identical');
          }
        }

        if (lesson.vocabularyIds.toSet().length !=
            lesson.vocabularyIds.length) {
          problems.add('$id: repeated vocabulary reference');
        }
        for (final wordId in lesson.vocabularyIds) {
          if (!wordIds.contains(wordId)) {
            problems.add('$id: unknown vocabulary "$wordId"');
          }
        }

        if (lesson.practice.isEmpty) problems.add('$id: no practice');
        if (lesson.assessment.isEmpty) problems.add('$id: no assessment');
        for (final exercise in [...lesson.practice, ...lesson.assessment]) {
          checkId('exercise', exercise.id);
          localized('${exercise.id} prompt', exercise.prompt);
          localized('${exercise.id} explanation', exercise.explanation);
          _checkOptions(exercise, problems);
        }

        final reading = lesson.reading;
        if (reading != null) {
          checkId('reading', reading.id);
          required('${reading.id} title', reading.titleEn);
          required('${reading.id} body', reading.bodyEn);
        }
      }
    }
    return problems;
  }

  void _checkOptions(Exercise exercise, List<String> problems) {
    final id = exercise.id;
    final answers = exercise.options
        .map((option) => option.answer.trim().toLowerCase())
        .toList();
    if (answers.any((answer) => answer.isEmpty)) {
      problems.add('$id: empty answer');
    }
    if (answers.toSet().length != answers.length) {
      problems.add('$id: duplicate answers');
    }
    final correct = exercise.options.where((option) => option.isCorrect).length;
    switch (exercise.type) {
      case ExerciseType.multipleChoice:
        if (exercise.options.length < 2 || correct != 1) {
          problems.add('$id: needs 2+ choices with exactly one correct');
        }
      case ExerciseType.fillBlank:
        if (exercise.options.isEmpty || correct != exercise.options.length) {
          problems.add('$id: fill-blank lists only accepted answers');
        }
        if (!exercise.prompt.en.contains('___')) {
          problems.add('$id: fill-blank prompt needs ___');
        }
    }
  }
}

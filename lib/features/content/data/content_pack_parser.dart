import 'dart:convert';

import 'package:fluentpath/features/content/domain/content_pack.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/domain/content_validator.dart';

/// Parses format version 1 of the JSON content pack. Wrong types and missing
/// fields raise [ContentValidationException] naming the JSON path.
class ContentPackParser {
  const ContentPackParser();

  static const int formatVersion = 1;

  ContentPack parse(String source, {required String sourceName}) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error) {
      throw ContentValidationException([
        '$sourceName: not valid JSON (${error.message})',
      ]);
    }
    final root = _Node(decoded, sourceName);
    final format = root.integer('formatVersion');
    if (format != formatVersion) {
      throw ContentValidationException([
        '$sourceName: unsupported formatVersion $format',
      ]);
    }
    return ContentPack(
      packId: root.string('packId'),
      version: root.integer('contentVersion'),
      levelCode: root.string('levelCode'),
      grammarTopics: [
        for (final node in root.list('grammarTopics'))
          PackGrammarTopic(
            id: node.string('id'),
            title: node.localized('title'),
            summary: node.localized('summary'),
          ),
      ],
      vocabulary: [for (final node in root.list('vocabulary')) _word(node)],
      courses: [
        for (final course in root.list('courses'))
          PackCourse(
            id: course.string('id'),
            title: course.localized('title'),
            modules: [
              for (final module in course.list('modules'))
                PackModule(
                  id: module.string('id'),
                  title: module.localized('title'),
                  lessons: [
                    for (final lesson in module.list('lessons'))
                      _lesson(lesson),
                  ],
                ),
            ],
          ),
      ],
    );
  }

  /// Parses groups of questions keyed by level, used by the placement test.
  List<(String, List<Exercise>)> parseQuestionBands(
    String source, {
    required String sourceName,
  }) {
    final root = _Node(jsonDecode(source), sourceName);
    return [
      for (final band in root.list('bands'))
        (
          band.string('levelCode'),
          [for (final item in band.list('questions')) _exercise(item)],
        ),
    ];
  }

  VocabularyEntry _word(_Node node) => VocabularyEntry(
    id: node.string('id'),
    word: node.string('word'),
    partOfSpeech: node.string('partOfSpeech'),
    ipa: node.string('ipa'),
    definitionEn: node.string('definitionEn'),
    meaningBn: node.string('meaningBn'),
    category: node.string('category'),
    synonyms: node.strings('synonyms'),
    antonyms: node.strings('antonyms'),
    examples: [
      for (final example in node.list('examples'))
        ExampleSentence(en: example.string('en'), bn: example.string('bn')),
    ],
  );

  PackLesson _lesson(_Node node) {
    final reading = node.optionalObject('reading');
    return PackLesson(
      id: node.string('id'),
      title: node.localized('title'),
      description: node.localized('description'),
      objective: node.localized('objective'),
      estimatedMinutes: node.integer('estimatedMinutes'),
      grammarTopicId: node.optionalString('grammarTopicId'),
      sections: [
        for (final section in node.list('sections'))
          LessonSection(
            kind: section.named('kind', SectionKind.values),
            text: LocalizedText(
              en: section.string('en'),
              bn: section.string('bn'),
            ),
            incorrect: section.optionalString('incorrect'),
          ),
      ],
      vocabularyIds: node.strings('vocabularyIds'),
      practice: [for (final item in node.list('practice')) _exercise(item)],
      assessment: [for (final item in node.list('assessment')) _exercise(item)],
      reading: reading == null
          ? null
          : ReadingPassage(
              id: reading.string('id'),
              titleEn: reading.string('titleEn'),
              bodyEn: reading.string('bodyEn'),
            ),
    );
  }

  Exercise _exercise(_Node node) {
    final type = node.named('type', ExerciseType.values);
    return Exercise(
      id: node.string('id'),
      type: type,
      skill: node.named('skill', Skill.values),
      prompt: node.localized('prompt'),
      explanation: node.localized('explanation'),
      options: switch (type) {
        ExerciseType.multipleChoice => [
          for (final option in node.list('options'))
            AnswerOption(
              answer: option.string('text'),
              isCorrect: option.boolean('correct'),
            ),
        ],
        ExerciseType.fillBlank => [
          for (final answer in node.strings('acceptedAnswers'))
            AnswerOption(answer: answer, isCorrect: true),
        ],
      },
    );
  }
}

/// A JSON object plus its path, for precise error messages.
class _Node {
  _Node(Object? value, this.path) : _map = _asMap(value, path);

  final String path;
  final Map<String, Object?> _map;

  static Map<String, Object?> _asMap(Object? value, String path) {
    if (value is Map<String, Object?>) return value;
    throw ContentValidationException(['$path: expected an object']);
  }

  Never _fail(String key, String expected) =>
      throw ContentValidationException(['$path.$key: expected $expected']);

  T _read<T>(String key, String expected) {
    final value = _map[key];
    return value is T ? value : _fail(key, expected);
  }

  String string(String key) => _read<String>(key, 'a string');
  int integer(String key) => _read<int>(key, 'an integer');
  bool boolean(String key) => _read<bool>(key, 'true or false');

  String? optionalString(String key) => _map[key] == null ? null : string(key);

  /// Missing means empty.
  List<String> strings(String key) {
    final value = _map[key] ?? const <Object?>[];
    if (value is! List<Object?> || value.any((item) => item is! String)) {
      _fail(key, 'a list of strings');
    }
    return value.cast<String>();
  }

  /// Missing means empty.
  List<_Node> list(String key) {
    final value = _map[key] ?? const <Object?>[];
    if (value is! List<Object?>) _fail(key, 'a list');
    return [
      for (final (index, item) in value.indexed)
        _Node(item, '$path.$key[$index]'),
    ];
  }

  _Node? optionalObject(String key) =>
      _map[key] == null ? null : _Node(_map[key], '$path.$key');

  LocalizedText localized(String key) {
    final node = _Node(_map[key], '$path.$key');
    return LocalizedText(en: node.string('en'), bn: node.string('bn'));
  }

  T named<T extends Enum>(String key, List<T> values) =>
      values.asNameMap()[string(key)] ??
      _fail(key, 'one of ${values.map((value) => value.name).join(', ')}');
}

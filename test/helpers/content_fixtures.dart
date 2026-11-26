import 'dart:io';

import 'package:fluentpath/features/content/data/content_pack_parser.dart';
import 'package:fluentpath/features/content/domain/content_pack.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';

/// The real packs shipped with the app, read from disk.
List<ContentPack> bundledPacks() => [
  for (final level in ['a0', 'a1', 'a2', 'b1', 'b2', 'c1'])
    const ContentPackParser().parse(
      File('assets/content/starter_$level.json').readAsStringSync(),
      sourceName: 'starter_$level.json',
    ),
];

LocalizedText text(String value) => LocalizedText(en: value, bn: '$value bn');

Exercise choice(String id, {int correct = 1}) => Exercise(
  id: id,
  type: ExerciseType.multipleChoice,
  skill: Skill.grammar,
  prompt: text('prompt $id'),
  explanation: text('why'),
  options: [
    for (var index = 0; index < 3; index++)
      AnswerOption(answer: 'option $index', isCorrect: index < correct),
  ],
);

/// A small valid pack whose parts can be varied between versions.
ContentPack testPack({
  int version = 1,
  String title = 'Lesson',
  List<String> practiceIds = const ['t-p1', 't-p2'],
  List<VocabularyEntry>? vocabulary,
  String levelCode = 'A1',
}) {
  final words = vocabulary ?? [testWord('t-word', 'apple')];
  return ContentPack(
    packId: 't-pack',
    version: version,
    levelCode: levelCode,
    grammarTopics: const [],
    vocabulary: words,
    courses: [
      PackCourse(
        id: 't-course',
        title: text('Course'),
        modules: [
          PackModule(
            id: 't-module',
            title: text('Module'),
            lessons: [
              PackLesson(
                id: 't-lesson',
                title: text(title),
                description: text('Description'),
                objective: text('Objective'),
                estimatedMinutes: 10,
                sections: [
                  LessonSection(
                    kind: SectionKind.explanation,
                    text: text('Explain'),
                  ),
                  LessonSection(
                    kind: SectionKind.example,
                    text: text('Example'),
                  ),
                ],
                vocabularyIds: [for (final word in words.take(5)) word.id],
                practice: [for (final id in practiceIds) choice(id)],
                assessment: [choice('t-a1')],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

VocabularyEntry testWord(String id, String word, {String meaningBn = 'অর্থ'}) =>
    VocabularyEntry(
      id: id,
      word: word,
      partOfSpeech: 'noun',
      ipa: 'x',
      definitionEn: 'definition',
      meaningBn: meaningBn,
      category: 'test',
      examples: const [ExampleSentence(en: 'An example.', bn: 'উদাহরণ।')],
      synonyms: const ['same'],
    );

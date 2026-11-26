/// Content value types shared by pack authoring and by what screens read.
library;

/// Text shown to the learner in English or in the explanation language.
class LocalizedText {
  const LocalizedText({required this.en, required this.bn});

  final String en;
  final String bn;

  @override
  bool operator ==(Object other) =>
      other is LocalizedText && other.en == en && other.bn == bn;

  @override
  int get hashCode => Object.hash(en, bn);

  @override
  String toString() => 'LocalizedText($en)';
}

enum SectionKind { explanation, example, commonMistake }

class LessonSection {
  const LessonSection({required this.kind, required this.text, this.incorrect});

  final SectionKind kind;

  /// For examples and common mistakes, `text.en` is the correct sentence.
  final LocalizedText text;

  /// Only for common mistakes.
  final String? incorrect;
}

enum ExerciseStage { practice, assessment }

enum ExerciseType { multipleChoice, fillBlank }

enum Skill { vocabulary, grammar, reading, writing, listening, speaking }

class AnswerOption {
  const AnswerOption({required this.answer, required this.isCorrect});

  final String answer;
  final bool isCorrect;
}

class Exercise {
  const Exercise({
    required this.id,
    required this.type,
    required this.skill,
    required this.prompt,
    required this.explanation,
    required this.options,
  });

  final String id;
  final ExerciseType type;
  final Skill skill;
  final LocalizedText prompt;
  final LocalizedText explanation;

  /// Choices for multiple choice; accepted answers for fill-blank.
  final List<AnswerOption> options;
}

class ExampleSentence {
  const ExampleSentence({required this.en, required this.bn});

  final String en;
  final String bn;
}

class VocabularyEntry {
  const VocabularyEntry({
    required this.id,
    required this.word,
    required this.partOfSpeech,
    required this.ipa,
    required this.definitionEn,
    required this.meaningBn,
    required this.category,
    required this.examples,
    this.synonyms = const [],
    this.antonyms = const [],
  });

  final String id;
  final String word;
  final String partOfSpeech;

  /// General American, without slashes.
  final String ipa;
  final String definitionEn;
  final String meaningBn;
  final String category;
  final List<ExampleSentence> examples;
  final List<String> synonyms;
  final List<String> antonyms;
}

class ReadingPassage {
  const ReadingPassage({
    required this.id,
    required this.titleEn,
    required this.bodyEn,
  });

  final String id;
  final String titleEn;
  final String bodyEn;
}

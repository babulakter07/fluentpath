/// Learning content. Rows are owned by content packs and keyed by stable text
/// IDs, so an updated pack never breaks a learner's history. Content that a
/// newer pack drops is marked `isRetired`; it is not deleted.
library;

import 'package:drift/drift.dart';

@DataClassName('LearningLevelRow')
class LearningLevels extends Table {
  TextColumn get code => text()();
  IntColumn get sortOrder => integer().unique()();
  TextColumn get titleEn => text()();
  TextColumn get titleBn => text()();

  @override
  Set<Column<Object>> get primaryKey => {code};

  @override
  List<String> get customConstraints => [
    "CHECK (code IN ('A0','A1','A2','B1','B2','C1'))",
  ];
}

@DataClassName('CourseRow')
@TableIndex(name: 'idx_courses_level', columns: {#levelCode, #sortOrder})
class Courses extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get levelCode => text().references(LearningLevels, #code)();
  TextColumn get titleEn => text()();
  TextColumn get titleBn => text()();
  IntColumn get sortOrder => integer()();
  BoolColumn get isRetired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ModuleRow')
@TableIndex(name: 'idx_modules_course', columns: {#courseId, #sortOrder})
class Modules extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get courseId => text().references(Courses, #id)();
  TextColumn get titleEn => text()();
  TextColumn get titleBn => text()();
  IntColumn get sortOrder => integer()();
  BoolColumn get isRetired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('GrammarTopicRow')
@TableIndex(name: 'idx_grammar_topics_level', columns: {#levelCode})
class GrammarTopics extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get levelCode => text().references(LearningLevels, #code)();
  TextColumn get titleEn => text()();
  TextColumn get titleBn => text()();
  TextColumn get summaryEn => text()();
  TextColumn get summaryBn => text()();
  BoolColumn get isRetired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LessonRow')
@TableIndex(name: 'idx_lessons_module', columns: {#moduleId, #sortOrder})
@TableIndex(name: 'idx_lessons_grammar_topic', columns: {#grammarTopicId})
class Lessons extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get moduleId => text().references(Modules, #id)();
  TextColumn get grammarTopicId =>
      text().nullable().references(GrammarTopics, #id)();
  TextColumn get titleEn => text()();
  TextColumn get titleBn => text()();
  TextColumn get descriptionEn => text()();
  TextColumn get descriptionBn => text()();
  TextColumn get objectiveEn => text()();
  TextColumn get objectiveBn => text()();
  IntColumn get estimatedMinutes => integer()();
  IntColumn get sortOrder => integer()();
  BoolColumn get isRetired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (estimated_minutes BETWEEN 1 AND 240)',
  ];
}

/// Ordered blocks that make up a lesson's teaching part.
@DataClassName('LessonContentRow')
class LessonContents extends Table {
  TextColumn get lessonId =>
      text().references(Lessons, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get kind => text()();

  /// Explanation text, or the correct English sentence for examples and
  /// common mistakes.
  TextColumn get textEn => text()();
  TextColumn get textBn => text()();

  /// Only for common mistakes.
  TextColumn get incorrectEn => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {lessonId, position};

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('explanation','example','commonMistake'))",
    "CHECK ((kind = 'commonMistake') = (incorrect_en IS NOT NULL))",
  ];
}

@DataClassName('VocabularyRow')
@TableIndex(name: 'idx_vocabulary_word', columns: {#word})
@TableIndex(
  name: 'idx_vocabulary_level_category',
  columns: {#levelCode, #category},
)
class Vocabulary extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get levelCode => text().references(LearningLevels, #code)();
  TextColumn get word => text()();
  TextColumn get partOfSpeech => text()();

  /// General American, without slashes.
  TextColumn get ipa => text()();
  TextColumn get definitionEn => text()();
  TextColumn get meaningBn => text()();
  TextColumn get category => text()();
  BoolColumn get isRetired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('VocabularyExampleRow')
class VocabularyExamples extends Table {
  TextColumn get vocabularyId =>
      text().references(Vocabulary, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get sentenceEn => text()();
  TextColumn get sentenceBn => text()();

  @override
  Set<Column<Object>> get primaryKey => {vocabularyId, position};
}

/// Synonyms and antonyms.
@DataClassName('VocabularyRelationRow')
class VocabularyRelations extends Table {
  TextColumn get vocabularyId =>
      text().references(Vocabulary, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  TextColumn get term => text()();

  @override
  Set<Column<Object>> get primaryKey => {vocabularyId, kind, term};

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('synonym','antonym'))",
  ];
}

@DataClassName('LessonVocabularyRow')
@TableIndex(name: 'idx_lesson_vocabulary_word', columns: {#vocabularyId})
class LessonVocabulary extends Table {
  TextColumn get lessonId =>
      text().references(Lessons, #id, onDelete: KeyAction.cascade)();
  TextColumn get vocabularyId => text().references(Vocabulary, #id)();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {lessonId, vocabularyId};
}

@DataClassName('ExerciseRow')
@TableIndex(
  name: 'idx_exercises_lesson',
  columns: {#lessonId, #stage, #sortOrder},
)
class Exercises extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get lessonId => text().references(Lessons, #id)();
  TextColumn get stage => text()();
  TextColumn get type => text()();
  TextColumn get skill => text()();
  TextColumn get promptEn => text()();
  TextColumn get promptBn => text()();
  TextColumn get explanationEn => text()();
  TextColumn get explanationBn => text()();
  IntColumn get sortOrder => integer()();
  BoolColumn get isRetired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (stage IN ('practice','assessment'))",
    "CHECK (type IN ('multipleChoice','fillBlank'))",
    "CHECK (skill IN ('vocabulary','grammar','reading','writing',"
        "'listening','speaking'))",
  ];
}

/// Choices for multiple choice; accepted answers (all correct) for fill-blank.
@DataClassName('ExerciseOptionRow')
class ExerciseOptions extends Table {
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get answer => text()();
  BoolColumn get isCorrect => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {exerciseId, position};
}

/// Audio files live in app-private storage or assets, never as blobs.
@DataClassName('AudioAssetRow')
class AudioAssets extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get relativePath => text().unique()();
  TextColumn get transcriptEn => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  BoolColumn get isRetired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    // No absolute paths, drive letters or parent traversal.
    "CHECK (relative_path <> '' AND relative_path NOT LIKE '/%' "
        "AND instr(relative_path, '..') = 0 "
        "AND instr(relative_path, ':') = 0)",
  ];
}

@DataClassName('ReadingPassageRow')
@TableIndex(name: 'idx_reading_passages_lesson', columns: {#lessonId})
class ReadingPassages extends Table {
  TextColumn get id => text()();
  TextColumn get packId => text()();
  TextColumn get levelCode => text().references(LearningLevels, #code)();
  TextColumn get lessonId => text().nullable().references(Lessons, #id)();
  TextColumn get titleEn => text()();
  TextColumn get bodyEn => text()();
  BoolColumn get isRetired => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

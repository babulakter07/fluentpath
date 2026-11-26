import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/content/domain/content_pack.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/content/domain/content_validator.dart';

/// Levels exist whether or not a pack has content for them.
const List<(String, LocalizedText)> _levels = [
  ('A0', LocalizedText(en: 'Absolute Beginner', bn: 'একেবারে নতুন শিক্ষার্থী')),
  ('A1', LocalizedText(en: 'Beginner', bn: 'প্রাথমিক')),
  ('A2', LocalizedText(en: 'Elementary', bn: 'প্রাথমিক-পরবর্তী')),
  ('B1', LocalizedText(en: 'Intermediate', bn: 'মধ্যম')),
  ('B2', LocalizedText(en: 'Upper Intermediate', bn: 'উচ্চ-মধ্যম')),
  ('C1', LocalizedText(en: 'Advanced', bn: 'উন্নত')),
];

class ContentImporter {
  ContentImporter(this._db, {this._clock = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Imports every pack that is newer than the installed version, all in one
  /// transaction. Invalid input changes nothing. Returns the imported IDs.
  ///
  /// Learner data is never deleted: content rows are updated in place, and
  /// rows a newer pack no longer contains are marked retired.
  Future<List<String>> importPacks(List<ContentPack> packs) async {
    final problems = const ContentValidator().validate(packs);
    if (problems.isNotEmpty) throw ContentValidationException(problems);

    return _db.transaction(() async {
      await _seedLevels();
      final installed = {
        for (final row in await _db.select(_db.contentVersions).get())
          row.packId: row.version,
      };
      final imported = <String>[];
      for (final pack in packs) {
        if ((installed[pack.packId] ?? 0) >= pack.version) continue;
        await _retire(pack.packId);
        await _writePack(pack);
        await _db
            .into(_db.contentVersions)
            .insertOnConflictUpdate(
              ContentVersionsCompanion.insert(
                packId: pack.packId,
                version: pack.version,
                importedAt: _clock().toUtc(),
              ),
            );
        imported.add(pack.packId);
      }
      return imported;
    });
  }

  Future<void> _seedLevels() async {
    for (final (order, (code, title)) in _levels.indexed) {
      await _db
          .into(_db.learningLevels)
          .insertOnConflictUpdate(
            LearningLevelsCompanion.insert(
              code: code,
              sortOrder: order,
              titleEn: title.en,
              titleBn: title.bn,
            ),
          );
    }
  }

  /// Retires everything the pack owns; rows still present are revived by the
  /// upserts that follow.
  Future<void> _retire(String packId) async {
    for (final table in <TableInfo<Table, Object?>>[
      _db.courses,
      _db.modules,
      _db.grammarTopics,
      _db.lessons,
      _db.vocabulary,
      _db.exercises,
      _db.readingPassages,
    ]) {
      await _db.customUpdate(
        'UPDATE ${table.actualTableName} SET is_retired = 1 WHERE pack_id = ?',
        variables: [Variable<String>(packId)],
        updates: {table},
        updateKind: UpdateKind.update,
      );
    }
  }

  /// Upsert, not "insert or replace": replacing would delete the old row and
  /// break the learner's references to it.
  Future<void> _upsert<T extends Table, R>(
    TableInfo<T, R> table,
    Insertable<R> row,
  ) => _db.into(table).insertOnConflictUpdate(row);

  Future<void> _writePack(ContentPack pack) async {
    for (final topic in pack.grammarTopics) {
      await _upsert(
        _db.grammarTopics,
        GrammarTopicsCompanion.insert(
          id: topic.id,
          packId: pack.packId,
          levelCode: pack.levelCode,
          titleEn: topic.title.en,
          titleBn: topic.title.bn,
          summaryEn: topic.summary.en,
          summaryBn: topic.summary.bn,
          isRetired: const Value(false),
        ),
      );
    }
    for (final word in pack.vocabulary) {
      await _writeWord(pack, word);
    }
    for (final (courseOrder, course) in pack.courses.indexed) {
      await _upsert(
        _db.courses,
        CoursesCompanion.insert(
          id: course.id,
          packId: pack.packId,
          levelCode: pack.levelCode,
          titleEn: course.title.en,
          titleBn: course.title.bn,
          sortOrder: courseOrder,
          isRetired: const Value(false),
        ),
      );
      for (final (moduleOrder, module) in course.modules.indexed) {
        await _upsert(
          _db.modules,
          ModulesCompanion.insert(
            id: module.id,
            packId: pack.packId,
            courseId: course.id,
            titleEn: module.title.en,
            titleBn: module.title.bn,
            sortOrder: moduleOrder,
            isRetired: const Value(false),
          ),
        );
        for (final (lessonOrder, lesson) in module.lessons.indexed) {
          await _writeLesson(pack, module.id, lessonOrder, lesson);
        }
      }
    }
  }

  Future<void> _writeWord(ContentPack pack, VocabularyEntry word) async {
    await _upsert(
      _db.vocabulary,
      VocabularyCompanion.insert(
        id: word.id,
        packId: pack.packId,
        levelCode: pack.levelCode,
        word: word.word,
        partOfSpeech: word.partOfSpeech,
        ipa: word.ipa,
        definitionEn: word.definitionEn,
        meaningBn: word.meaningBn,
        category: word.category,
        isRetired: const Value(false),
      ),
    );
    // Learner data never references these child rows, so replace them.
    await (_db.delete(
      _db.vocabularyExamples,
    )..where((row) => row.vocabularyId.equals(word.id))).go();
    await (_db.delete(
      _db.vocabularyRelations,
    )..where((row) => row.vocabularyId.equals(word.id))).go();
    for (final (position, example) in word.examples.indexed) {
      await _db
          .into(_db.vocabularyExamples)
          .insert(
            VocabularyExamplesCompanion.insert(
              vocabularyId: word.id,
              position: position,
              sentenceEn: example.en,
              sentenceBn: example.bn,
            ),
          );
    }
    for (final (kind, terms) in [
      ('synonym', word.synonyms),
      ('antonym', word.antonyms),
    ]) {
      for (final term in terms) {
        await _db
            .into(_db.vocabularyRelations)
            .insert(
              VocabularyRelationsCompanion.insert(
                vocabularyId: word.id,
                kind: kind,
                term: term,
              ),
            );
      }
    }
  }

  Future<void> _writeLesson(
    ContentPack pack,
    String moduleId,
    int order,
    PackLesson lesson,
  ) async {
    await _upsert(
      _db.lessons,
      LessonsCompanion.insert(
        id: lesson.id,
        packId: pack.packId,
        moduleId: moduleId,
        grammarTopicId: Value(lesson.grammarTopicId),
        titleEn: lesson.title.en,
        titleBn: lesson.title.bn,
        descriptionEn: lesson.description.en,
        descriptionBn: lesson.description.bn,
        objectiveEn: lesson.objective.en,
        objectiveBn: lesson.objective.bn,
        estimatedMinutes: lesson.estimatedMinutes,
        sortOrder: order,
        isRetired: const Value(false),
      ),
    );

    await (_db.delete(
      _db.lessonContents,
    )..where((row) => row.lessonId.equals(lesson.id))).go();
    for (final (position, section) in lesson.sections.indexed) {
      await _db
          .into(_db.lessonContents)
          .insert(
            LessonContentsCompanion.insert(
              lessonId: lesson.id,
              position: position,
              kind: section.kind.name,
              textEn: section.text.en,
              textBn: section.text.bn,
              incorrectEn: Value(section.incorrect),
            ),
          );
    }

    await (_db.delete(
      _db.lessonVocabulary,
    )..where((row) => row.lessonId.equals(lesson.id))).go();
    for (final (position, wordId) in lesson.vocabularyIds.indexed) {
      await _db
          .into(_db.lessonVocabulary)
          .insert(
            LessonVocabularyCompanion.insert(
              lessonId: lesson.id,
              vocabularyId: wordId,
              position: position,
            ),
          );
    }

    for (final (stage, exercises) in [
      (ExerciseStage.practice, lesson.practice),
      (ExerciseStage.assessment, lesson.assessment),
    ]) {
      for (final (position, exercise) in exercises.indexed) {
        await _writeExercise(pack, lesson.id, stage, position, exercise);
      }
    }

    final reading = lesson.reading;
    if (reading != null) {
      await _upsert(
        _db.readingPassages,
        ReadingPassagesCompanion.insert(
          id: reading.id,
          packId: pack.packId,
          levelCode: pack.levelCode,
          lessonId: Value(lesson.id),
          titleEn: reading.titleEn,
          bodyEn: reading.bodyEn,
          isRetired: const Value(false),
        ),
      );
    }
  }

  Future<void> _writeExercise(
    ContentPack pack,
    String lessonId,
    ExerciseStage stage,
    int order,
    Exercise exercise,
  ) async {
    await _upsert(
      _db.exercises,
      ExercisesCompanion.insert(
        id: exercise.id,
        packId: pack.packId,
        lessonId: lessonId,
        stage: stage.name,
        type: exercise.type.name,
        skill: exercise.skill.name,
        promptEn: exercise.prompt.en,
        promptBn: exercise.prompt.bn,
        explanationEn: exercise.explanation.en,
        explanationBn: exercise.explanation.bn,
        sortOrder: order,
        isRetired: const Value(false),
      ),
    );
    await (_db.delete(
      _db.exerciseOptions,
    )..where((row) => row.exerciseId.equals(exercise.id))).go();
    for (final (position, option) in exercise.options.indexed) {
      await _db
          .into(_db.exerciseOptions)
          .insert(
            ExerciseOptionsCompanion.insert(
              exerciseId: exercise.id,
              position: position,
              answer: option.answer,
              isCorrect: option.isCorrect,
            ),
          );
    }
  }
}

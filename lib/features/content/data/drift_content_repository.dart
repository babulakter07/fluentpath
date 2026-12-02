import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';

class DriftContentRepository implements ContentRepository {
  DriftContentRepository(this._db);

  static const int maxPageSize = 100;

  final AppDatabase _db;

  @override
  Future<List<LearningLevel>> levels() async {
    final query = _db.select(_db.learningLevels)
      ..orderBy([(level) => OrderingTerm.asc(level.sortOrder)]);
    return [
      for (final row in await query.get())
        LearningLevel(
          code: row.code,
          title: LocalizedText(en: row.titleEn, bn: row.titleBn),
        ),
    ];
  }

  @override
  Future<List<LessonSummary>> lessonsForLevel(String levelCode) async {
    final query =
        _db.select(_db.lessons).join([
            innerJoin(
              _db.modules,
              _db.modules.id.equalsExp(_db.lessons.moduleId),
            ),
            innerJoin(
              _db.courses,
              _db.courses.id.equalsExp(_db.modules.courseId),
            ),
          ])
          ..where(
            _db.courses.levelCode.equals(levelCode) &
                _db.courses.isRetired.not() &
                _db.modules.isRetired.not() &
                _db.lessons.isRetired.not(),
          )
          ..orderBy([
            OrderingTerm.asc(_db.courses.sortOrder),
            OrderingTerm.asc(_db.courses.id),
            OrderingTerm.asc(_db.modules.sortOrder),
            OrderingTerm.asc(_db.lessons.sortOrder),
          ]);
    return [
      for (final result in await query.get())
        _summary(
          result.readTable(_db.lessons),
          result.readTable(_db.modules).courseId,
        ),
    ];
  }

  LessonSummary _summary(LessonRow row, String courseId) => LessonSummary(
    id: row.id,
    courseId: courseId,
    moduleId: row.moduleId,
    title: LocalizedText(en: row.titleEn, bn: row.titleBn),
    description: LocalizedText(en: row.descriptionEn, bn: row.descriptionBn),
    estimatedMinutes: row.estimatedMinutes,
  );

  @override
  Future<LessonDetail?> lesson(String lessonId) async =>
      (await lessonsByIds([lessonId])).firstOrNull;

  @override
  Future<List<LessonDetail>> lessonsByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    // One transaction so a concurrent content import cannot mix versions.
    return _db.transaction(() async {
      final rows = await (_db.select(
        _db.lessons,
      )..where((lesson) => lesson.id.isIn(ids) & lesson.isRetired.not())).get();
      if (rows.isEmpty) return const <LessonDetail>[];

      final sections =
          await (_db.select(_db.lessonContents)
                ..where((section) => section.lessonId.isIn(ids))
                ..orderBy([(section) => OrderingTerm.asc(section.position)]))
              .get();

      final wordQuery =
          _db.select(_db.lessonVocabulary).join([
              innerJoin(
                _db.vocabulary,
                _db.vocabulary.id.equalsExp(_db.lessonVocabulary.vocabularyId),
              ),
            ])
            ..where(
              _db.lessonVocabulary.lessonId.isIn(ids) &
                  _db.vocabulary.isRetired.not(),
            )
            ..orderBy([OrderingTerm.asc(_db.lessonVocabulary.position)]);
      final links = await wordQuery.get();
      // A word can belong to several lessons but is mapped once.
      final wordRows = <String, VocabularyRow>{
        for (final result in links)
          result.readTable(_db.vocabulary).id: result.readTable(_db.vocabulary),
      };
      final entries = {
        for (final entry in await _entries(wordRows.values.toList()))
          entry.id: entry,
      };

      final exercises =
          await (_db.select(_db.exercises)
                ..where(
                  (exercise) =>
                      exercise.lessonId.isIn(ids) & exercise.isRetired.not(),
                )
                ..orderBy([(exercise) => OrderingTerm.asc(exercise.sortOrder)]))
              .get();
      final options = await _options([for (final e in exercises) e.id]);

      final readings =
          await (_db.select(_db.readingPassages)..where(
                (passage) =>
                    passage.lessonId.isIn(ids) & passage.isRetired.not(),
              ))
              .get();

      final byId = {for (final row in rows) row.id: row};
      return [
        for (final id in ids)
          if (byId[id] case final row?)
            LessonDetail(
              id: row.id,
              title: LocalizedText(en: row.titleEn, bn: row.titleBn),
              description: LocalizedText(
                en: row.descriptionEn,
                bn: row.descriptionBn,
              ),
              objective: LocalizedText(
                en: row.objectiveEn,
                bn: row.objectiveBn,
              ),
              estimatedMinutes: row.estimatedMinutes,
              sections: [
                for (final section in sections)
                  if (section.lessonId == id)
                    LessonSection(
                      kind: SectionKind.values.byName(section.kind),
                      text: LocalizedText(
                        en: section.textEn,
                        bn: section.textBn,
                      ),
                      incorrect: section.incorrectEn,
                    ),
              ],
              vocabulary: [
                for (final link in links)
                  if (link.readTable(_db.lessonVocabulary).lessonId == id)
                    entries[link.readTable(_db.vocabulary).id]!,
              ],
              practice: [
                for (final exercise in exercises)
                  if (exercise.lessonId == id &&
                      exercise.stage == ExerciseStage.practice.name)
                    _exercise(exercise, options[exercise.id]),
              ],
              assessment: [
                for (final exercise in exercises)
                  if (exercise.lessonId == id &&
                      exercise.stage == ExerciseStage.assessment.name)
                    _exercise(exercise, options[exercise.id]),
              ],
              readings: [
                for (final passage in readings)
                  if (passage.lessonId == id)
                    ReadingPassage(
                      id: passage.id,
                      titleEn: passage.titleEn,
                      bodyEn: passage.bodyEn,
                    ),
              ],
            ),
      ];
    });
  }

  /// Options of the given exercises, in order, grouped by exercise.
  Future<Map<String, List<ExerciseOptionRow>>> _options(
    List<String> exerciseIds,
  ) async {
    final rows =
        await (_db.select(_db.exerciseOptions)
              ..where((row) => row.exerciseId.isIn(exerciseIds))
              ..orderBy([(row) => OrderingTerm.asc(row.position)]))
            .get();
    final result = <String, List<ExerciseOptionRow>>{};
    for (final row in rows) {
      (result[row.exerciseId] ??= []).add(row);
    }
    return result;
  }

  Exercise _exercise(ExerciseRow row, List<ExerciseOptionRow>? options) =>
      Exercise(
        id: row.id,
        type: ExerciseType.values.byName(row.type),
        skill: Skill.values.byName(row.skill),
        prompt: LocalizedText(en: row.promptEn, bn: row.promptBn),
        explanation: LocalizedText(
          en: row.explanationEn,
          bn: row.explanationBn,
        ),
        options: [
          for (final option in options ?? const <ExerciseOptionRow>[])
            AnswerOption(answer: option.answer, isCorrect: option.isCorrect),
        ],
      );

  @override
  Future<Map<String, ExerciseRef>> exercisesByIds(List<String> ids) async {
    if (ids.isEmpty) return const {};
    final rows = await (_db.select(
      _db.exercises,
    )..where((row) => row.id.isIn(ids) & row.isRetired.not())).get();
    final options = await _options(ids);
    return {
      for (final row in rows)
        row.id: ExerciseRef(
          lessonId: row.lessonId,
          exercise: _exercise(row, options[row.id]),
        ),
    };
  }

  @override
  Future<List<VocabularyEntry>> vocabularyByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final query = _db.select(_db.vocabulary)
      ..where((row) => row.id.isIn(ids) & row.isRetired.not());
    return _entries(await query.get());
  }

  @override
  Future<List<GrammarTopic>> grammarTopics() async {
    final topics =
        await (_db.select(_db.grammarTopics)
              ..where((row) => row.isRetired.not())
              ..orderBy([
                (row) => OrderingTerm.asc(row.levelCode),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .get();
    final lessons =
        await (_db.select(_db.lessons)..where(
              (row) => row.isRetired.not() & row.grammarTopicId.isNotNull(),
            ))
            .get();
    return [
      for (final topic in topics)
        GrammarTopic(
          id: topic.id,
          levelCode: topic.levelCode,
          title: LocalizedText(en: topic.titleEn, bn: topic.titleBn),
          summary: LocalizedText(en: topic.summaryEn, bn: topic.summaryBn),
          lessonIds: [
            for (final lesson in lessons)
              if (lesson.grammarTopicId == topic.id) lesson.id,
          ],
        ),
    ];
  }

  @override
  Future<List<VocabularyEntry>> searchVocabulary({
    String query = '',
    String? levelCode,
    int limit = 30,
    int offset = 0,
  }) async {
    final term = query.trim().toLowerCase();
    final select = _db.select(_db.vocabulary)
      ..where((word) {
        var condition = word.isRetired.not();
        if (levelCode != null) {
          condition = condition & word.levelCode.equals(levelCode);
        }
        if (term.isNotEmpty) {
          // instr() treats the term literally, so % and _ are not wildcards.
          final input = Variable<String>(term);
          condition =
              condition &
              (FunctionCallExpression<int>('instr', [
                    word.word.lower(),
                    input,
                  ]).equals(1) |
                  FunctionCallExpression<int>('instr', [
                    word.meaningBn,
                    input,
                  ]).isBiggerThanValue(0));
        }
        return condition;
      })
      ..orderBy([
        (word) => OrderingTerm.asc(word.word),
        (word) => OrderingTerm.asc(word.id),
      ])
      ..limit(limit.clamp(1, maxPageSize), offset: offset < 0 ? 0 : offset);
    return _entries(await select.get());
  }

  /// Loads examples and relations for a page of words in two queries.
  Future<List<VocabularyEntry>> _entries(List<VocabularyRow> words) async {
    if (words.isEmpty) return const [];
    final ids = words.map((word) => word.id).toList();
    final examples =
        await (_db.select(_db.vocabularyExamples)
              ..where((example) => example.vocabularyId.isIn(ids))
              ..orderBy([(example) => OrderingTerm.asc(example.position)]))
            .get();
    final relations =
        await (_db.select(_db.vocabularyRelations)
              ..where((relation) => relation.vocabularyId.isIn(ids))
              ..orderBy([(relation) => OrderingTerm.asc(relation.term)]))
            .get();

    List<String> terms(String wordId, String kind) => [
      for (final relation in relations)
        if (relation.vocabularyId == wordId && relation.kind == kind)
          relation.term,
    ];

    return [
      for (final word in words)
        VocabularyEntry(
          id: word.id,
          word: word.word,
          partOfSpeech: word.partOfSpeech,
          ipa: word.ipa,
          definitionEn: word.definitionEn,
          meaningBn: word.meaningBn,
          category: word.category,
          examples: [
            for (final example in examples)
              if (example.vocabularyId == word.id)
                ExampleSentence(en: example.sentenceEn, bn: example.sentenceBn),
          ],
          synonyms: terms(word.id, 'synonym'),
          antonyms: terms(word.id, 'antonym'),
        ),
    ];
  }
}

import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/vocabulary/domain/review_scheduler.dart';
import 'package:fluentpath/features/vocabulary/domain/study_vocabulary_repository.dart';

class DriftStudyVocabularyRepository implements StudyVocabularyRepository {
  DriftStudyVocabularyRepository(
    this._db,
    this._content, {
    ReviewScheduler? scheduler,
    this._clock = DateTime.now,
  }) : _scheduler = scheduler ?? ReviewScheduler();

  final AppDatabase _db;
  final ContentRepository _content;
  final ReviewScheduler _scheduler;
  final DateTime Function() _clock;

  static const Map<ReviewState, String> _stateNames = {
    ReviewState.fresh: 'new',
    ReviewState.learning: 'learning',
    ReviewState.review: 'review',
    ReviewState.relearning: 'relearning',
  };

  ReviewCard _card(VocabularyReviewScheduleRow row) => ReviewCard(
    state: _stateNames.entries
        .firstWhere((entry) => entry.value == row.state)
        .key,
    dueAt: row.dueAt.toUtc(),
    step: row.step,
    stability: row.stability,
    difficulty: row.difficulty,
    repetitions: row.repetitions,
    lapses: row.lapses,
    lastReviewedAt: row.lastReviewedAt?.toUtc(),
  );

  Future<UserVocabularyRow?> _find(int profileId, String vocabularyId) {
    return (_db.select(_db.userVocabulary)..where(
          (row) =>
              row.profileId.equals(profileId) &
              row.vocabularyId.equals(vocabularyId),
        ))
        .getSingleOrNull();
  }

  Future<int> _ensure(int profileId, String vocabularyId) async {
    final existing = await _find(profileId, vocabularyId);
    if (existing != null) return existing.id;
    return _db
        .into(_db.userVocabulary)
        .insert(
          UserVocabularyCompanion.insert(
            profileId: profileId,
            vocabularyId: vocabularyId,
            addedAt: _clock().toUtc(),
          ),
        );
  }

  Future<VocabularyReviewScheduleRow?> _schedule(int userVocabularyId) {
    return (_db.select(_db.vocabularyReviewSchedule)
          ..where((row) => row.userVocabularyId.equals(userVocabularyId)))
        .getSingleOrNull();
  }

  @override
  Future<WordStatus> status(int profileId, String vocabularyId) async {
    final row = await _find(profileId, vocabularyId);
    if (row == null) return const WordStatus();
    final schedule = await _schedule(row.id);
    return WordStatus(
      isFavorite: row.isFavorite,
      note: row.note,
      card: schedule == null ? null : _card(schedule),
    );
  }

  Future<void> _write(
    int profileId,
    String vocabularyId,
    UserVocabularyCompanion changes,
  ) {
    return _db.transaction(() async {
      final id = await _ensure(profileId, vocabularyId);
      await (_db.update(
        _db.userVocabulary,
      )..where((row) => row.id.equals(id))).write(changes);
    });
  }

  @override
  Future<void> setFavorite(int profileId, String vocabularyId, bool value) =>
      _write(
        profileId,
        vocabularyId,
        UserVocabularyCompanion(isFavorite: Value(value)),
      );

  @override
  Future<void> saveNote(int profileId, String vocabularyId, String note) {
    final trimmed = note.trim();
    if (trimmed.runes.length > StudyVocabularyRepository.maxNoteLength) {
      throw ArgumentError.value(trimmed.length, 'note', 'is too long');
    }
    return _write(
      profileId,
      vocabularyId,
      UserVocabularyCompanion(note: Value(trimmed.isEmpty ? null : trimmed)),
    );
  }

  @override
  Future<void> addToReview(int profileId, Iterable<String> vocabularyIds) {
    return _db.transaction(() async {
      for (final vocabularyId in vocabularyIds) {
        final id = await _ensure(profileId, vocabularyId);
        await _db
            .into(_db.vocabularyReviewSchedule)
            .insert(
              VocabularyReviewScheduleCompanion.insert(
                userVocabularyId: Value(id),
                state: _stateNames[ReviewState.fresh]!,
                dueAt: _clock().toUtc(),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
  }

  @override
  Future<List<StudyWord>> dueCards(int profileId, {int limit = 20}) async {
    final query =
        _db.select(_db.vocabularyReviewSchedule).join([
            innerJoin(
              _db.userVocabulary,
              _db.userVocabulary.id.equalsExp(
                _db.vocabularyReviewSchedule.userVocabularyId,
              ),
            ),
          ])
          ..where(
            _db.userVocabulary.profileId.equals(profileId) &
                _db.vocabularyReviewSchedule.dueAt.isSmallerOrEqualValue(
                  _clock().toUtc(),
                ),
          )
          ..orderBy([OrderingTerm.asc(_db.vocabularyReviewSchedule.dueAt)])
          ..limit(limit);
    final rows = await query.get();
    return _studyWords([
      for (final row in rows)
        (
          row.readTable(_db.userVocabulary),
          row.readTable(_db.vocabularyReviewSchedule),
        ),
    ]);
  }

  Future<List<StudyWord>> _studyWords(
    List<(UserVocabularyRow, VocabularyReviewScheduleRow?)> rows,
  ) async {
    final entries = {
      for (final entry in await _content.vocabularyByIds([
        for (final (word, _) in rows) word.vocabularyId,
      ]))
        entry.id: entry,
    };
    return [
      for (final (word, schedule) in rows)
        if (entries[word.vocabularyId] case final entry?)
          StudyWord(
            entry: entry,
            status: WordStatus(
              isFavorite: word.isFavorite,
              note: word.note,
              card: schedule == null ? null : _card(schedule),
            ),
          ),
    ];
  }

  @override
  Future<void> rate(int profileId, String vocabularyId, ReviewRating rating) {
    return _db.transaction(() async {
      final word = await _find(profileId, vocabularyId);
      final schedule = word == null ? null : await _schedule(word.id);
      if (schedule == null) {
        throw StateError('$vocabularyId is not in the review queue');
      }
      final now = _clock().toUtc();
      final next = _scheduler.review(_card(schedule), rating, now);
      await (_db.update(
        _db.vocabularyReviewSchedule,
      )..where((row) => row.userVocabularyId.equals(word!.id))).write(
        VocabularyReviewScheduleCompanion(
          state: Value(_stateNames[next.state]!),
          step: Value(next.step),
          stability: Value(next.stability),
          difficulty: Value(next.difficulty),
          repetitions: Value(next.repetitions),
          lapses: Value(next.lapses),
          lastReviewedAt: Value(now),
          dueAt: Value(next.dueAt),
        ),
      );
      await _db
          .into(_db.vocabularyReviewHistory)
          .insert(
            VocabularyReviewHistoryCompanion.insert(
              userVocabularyId: word!.id,
              rating: rating.index + 1,
              reviewedAt: now,
              stabilityAfter: next.stability!,
              difficultyAfter: next.difficulty!,
              dueAtAfter: next.dueAt,
            ),
          );
    });
  }

  @override
  Future<List<StudyWord>> notebook(int profileId) async {
    final words =
        await (_db.select(_db.userVocabulary)
              ..where(
                (row) =>
                    row.profileId.equals(profileId) &
                    (row.isFavorite | row.note.isNotNull()),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.addedAt)]))
            .get();
    return _studyWords([
      for (final word in words) (word, await _schedule(word.id)),
    ]);
  }

  @override
  Future<VocabularyStats> stats(int profileId) async {
    final schedules = await (_db.select(_db.vocabularyReviewSchedule).join([
      innerJoin(
        _db.userVocabulary,
        _db.userVocabulary.id.equalsExp(
          _db.vocabularyReviewSchedule.userVocabularyId,
        ),
      ),
    ])..where(_db.userVocabulary.profileId.equals(profileId))).get();
    final cards = [
      for (final row in schedules)
        _card(row.readTable(_db.vocabularyReviewSchedule)),
    ];
    final history = await _db
        .customSelect(
          'SELECT COUNT(*) AS reviews, '
          'COALESCE(SUM(h.rating > 1), 0) AS remembered, '
          'COUNT(DISTINCT h.user_vocabulary_id) AS words '
          'FROM vocabulary_review_history h '
          'JOIN user_vocabulary u ON u.id = h.user_vocabulary_id '
          'WHERE u.profile_id = ?',
          variables: [Variable<int>(profileId)],
        )
        .getSingle();
    final now = _clock().toUtc();
    return VocabularyStats(
      inReview: cards.length,
      mastered: cards.where((card) => card.isMastered).length,
      due: cards.where((card) => !card.dueAt.isAfter(now)).length,
      reviews: history.read<int>('reviews'),
      remembered: history.read<int>('remembered'),
      reviewedWords: history.read<int>('words'),
    );
  }
}

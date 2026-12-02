import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/writing/domain/writing_checker.dart';
import 'package:fluentpath/features/writing/domain/writing_repository.dart';

class DriftWritingRepository implements WritingRepository {
  DriftWritingRepository(this._db, {this._clock = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<int> save(
    int profileId, {
    required WritingKind kind,
    required String body,
    required List<WritingIssue> issues,
    required String source,
    int? replacing,
  }) {
    final text = body.trimRight();
    if (text.trim().isEmpty ||
        text.runes.length > WritingRepository.maxLength) {
      throw ArgumentError.value(body.length, 'body', 'empty or too long');
    }
    final now = _clock().toUtc();
    return _db.transaction(() async {
      var existing = false;
      if (replacing != null) {
        existing =
            await (_db.update(_db.writingSubmissions)..where(
                  (row) =>
                      row.id.equals(replacing) &
                      row.profileId.equals(profileId),
                ))
                .write(
                  WritingSubmissionsCompanion(
                    kind: Value(kind.name),
                    body: Value(text),
                    updatedAt: Value(now),
                  ),
                ) >
            0;
      }
      // Also saved as new if the earlier copy was deleted meanwhile.
      final id = existing
          ? replacing!
          : await _db
                .into(_db.writingSubmissions)
                .insert(
                  WritingSubmissionsCompanion.insert(
                    profileId: profileId,
                    kind: kind.name,
                    body: text,
                    createdAt: now,
                    updatedAt: now,
                  ),
                );
      if (existing) {
        await (_db.delete(
          _db.writingCorrections,
        )..where((row) => row.submissionId.equals(id))).go();
      }
      for (final issue in issues) {
        await _db
            .into(_db.writingCorrections)
            .insert(
              WritingCorrectionsCompanion.insert(
                submissionId: id,
                startOffset: issue.start,
                endOffset: issue.end,
                suggestion: issue.suggestion,
                explanation: issue.explanation.en,
                source: source,
              ),
            );
      }
      return id;
    });
  }

  @override
  Future<List<WritingEntry>> history(int profileId, {int limit = 30}) async {
    final submissions =
        await (_db.select(_db.writingSubmissions)
              ..where((row) => row.profileId.equals(profileId))
              ..orderBy([(row) => OrderingTerm.desc(row.id)])
              ..limit(limit))
            .get();
    final corrections =
        await (_db.select(_db.writingCorrections)..where(
              (row) =>
                  row.submissionId.isIn([for (final s in submissions) s.id]),
            ))
            .get();
    return [
      for (final row in submissions)
        WritingEntry(
          id: row.id,
          kind: WritingKind.values.byName(row.kind),
          body: row.body,
          updatedAt: row.updatedAt.toUtc(),
          issueCount: corrections.where((c) => c.submissionId == row.id).length,
        ),
    ];
  }

  @override
  Future<void> delete(int profileId, int submissionId) async {
    await (_db.delete(_db.writingSubmissions)..where(
          (row) =>
              row.id.equals(submissionId) & row.profileId.equals(profileId),
        ))
        .go();
  }

  @override
  Future<int> wordsSince(int profileId, DateTime from) async {
    final rows = await (_db.select(
      _db.writingSubmissions,
    )..where((row) => row.profileId.equals(profileId))).get();
    return rows
        .where((row) => !row.createdAt.isBefore(from.toUtc()))
        .fold<int>(0, (total, row) => total + wordCount(row.body));
  }

  String _goalKey(int profileId) => 'writingGoal:$profileId';

  @override
  Future<int> weeklyWordGoal(int profileId) async {
    final row = await (_db.select(
      _db.appSettingEntries,
    )..where((row) => row.key.equals(_goalKey(profileId)))).getSingleOrNull();
    return int.tryParse(row?.value ?? '') ??
        WritingRepository.defaultWeeklyWordGoal;
  }

  @override
  Future<void> setWeeklyWordGoal(int profileId, int words) async {
    if (words < 20 || words > 5000) {
      throw RangeError.range(words, 20, 5000, 'words');
    }
    await _db
        .into(_db.appSettingEntries)
        .insertOnConflictUpdate(
          AppSettingEntriesCompanion.insert(
            key: _goalKey(profileId),
            value: '$words',
            updatedAt: _clock().toUtc(),
          ),
        );
  }
}

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/backup/domain/backup_repository.dart';

/// A versioned JSON file of every learner-owned row.
class DriftBackupRepository implements BackupRepository {
  DriftBackupRepository(this._db, {this._clock = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _clock;

  static const String format = 'fluentpath-backup';
  static const int formatVersion = 1;
  static const int maxLength = 50 * 1024 * 1024;

  /// Learner tables, parents before children. Content tables are excluded.
  static const List<String> tables = [
    'user_profiles',
    'user_learning_preferences',
    'user_learning_goals',
    'learning_sessions',
    'user_lesson_progress',
    'user_answers',
    'daily_learning_goals',
    'daily_challenges',
    'user_vocabulary',
    'vocabulary_review_schedule',
    'vocabulary_review_history',
    'speaking_sessions',
    'speaking_attempts',
    'pronunciation_results',
    'writing_submissions',
    'writing_corrections',
    'mistake_notebook',
    'user_skill_scores',
    'user_weak_topics',
    'learning_recommendations',
    'learning_streaks',
    'user_achievements',
    'user_xp_history',
    'app_settings',
  ];

  @override
  Future<String> export() async {
    // One transaction, so the tables are read at the same moment.
    final data = await _db.transaction(() async {
      final result = <String, Object?>{};
      for (final table in tables) {
        final rows = await _db.customSelect('SELECT * FROM $table').get();
        result[table] = [for (final row in rows) row.data];
      }
      return result;
    });
    final encoded = jsonEncode(data);
    return jsonEncode({
      'format': format,
      'formatVersion': formatVersion,
      'schemaVersion': _db.schemaVersion,
      'createdAt': _clock().toUtc().toIso8601String(),
      'sha256': _checksum(encoded),
      'data': encoded,
    });
  }

  static String _checksum(String data) =>
      sha256.convert(utf8.encode(data)).toString();

  @override
  BackupSummary inspect(String source) => _read(source).summary;

  _Backup _read(String source) {
    if (source.length > maxLength) {
      throw const BackupException(BackupProblem.notABackup, 'too large');
    }
    final Object? file;
    try {
      file = jsonDecode(source);
    } on FormatException {
      throw const BackupException(BackupProblem.notABackup);
    }
    if (file is! Map<String, Object?> || file['format'] != format) {
      throw const BackupException(BackupProblem.notABackup);
    }
    final version = file['formatVersion'];
    final schema = file['schemaVersion'];
    if (version is! int || schema is! int) {
      throw const BackupException(BackupProblem.damaged, 'missing versions');
    }
    if (version > formatVersion || schema > _db.schemaVersion) {
      throw const BackupException(BackupProblem.tooNew);
    }
    final encoded = file['data'];
    final createdAt = DateTime.tryParse('${file['createdAt']}');
    if (encoded is! String ||
        createdAt == null ||
        _checksum(encoded) != file['sha256']) {
      throw const BackupException(BackupProblem.damaged, 'checksum');
    }

    final Object? data;
    try {
      data = jsonDecode(encoded);
    } on FormatException {
      throw const BackupException(BackupProblem.damaged, 'data');
    }
    if (data is! Map<String, Object?>) {
      throw const BackupException(BackupProblem.damaged, 'data');
    }
    final rows = <String, List<Map<String, Object?>>>{};
    for (final table in tables) {
      final list = data[table] ?? const <Object?>[];
      if (list is! List<Object?> ||
          list.any((row) => row is! Map<String, Object?>)) {
        throw BackupException(BackupProblem.damaged, table);
      }
      rows[table] = list.cast<Map<String, Object?>>();
    }

    final profiles = rows['user_profiles']!;
    if (profiles.isEmpty) {
      throw const BackupException(BackupProblem.damaged, 'no profile');
    }
    return _Backup(
      rows,
      BackupSummary(
        createdAt: createdAt.toUtc(),
        profileNames: [for (final row in profiles) '${row['display_name']}'],
        lessonsCompleted: rows['user_lesson_progress']!
            .where((row) => row['status'] == 'completed')
            .length,
        wordsInReview: rows['vocabulary_review_schedule']!.length,
      ),
    );
  }

  @override
  Future<void> restore(String source) async {
    final backup = _read(source);
    try {
      await _db.transaction(() async {
        for (final table in tables.reversed) {
          await _db.customStatement('DELETE FROM $table');
        }
        for (final table in tables) {
          await _insert(table, backup.rows[table]!);
        }
      });
    } on BackupException {
      rethrow;
    } catch (error) {
      // A constraint or foreign key failed; the transaction rolled back. The
      // checksum already matched, so a missing reference means other content.
      throw BackupException(
        '$error'.contains('FOREIGN KEY')
            ? BackupProblem.unknownContent
            : BackupProblem.damaged,
        '$error',
      );
    }
    _db.markTablesUpdated(_db.allTables);
  }

  Future<void> _insert(String table, List<Map<String, Object?>> rows) async {
    if (rows.isEmpty) return;
    // Column names come from the file, so they are checked against the real
    // schema before they are put into SQL. Values are always bound.
    final columns = {
      for (final row
          in await _db.customSelect('PRAGMA table_info($table)').get())
        row.read<String>('name'),
    };
    for (final row in rows) {
      final names = row.keys.toList();
      if (names.isEmpty || !columns.containsAll(names)) {
        throw BackupException(BackupProblem.damaged, '$table columns');
      }
      final values = [
        for (final name in names)
          // Recordings are not part of a backup.
          name == 'recording_path' ? null : row[name],
      ];
      if (values.any((v) => v != null && v is! num && v is! String)) {
        throw BackupException(BackupProblem.damaged, '$table values');
      }
      await _db.customStatement(
        'INSERT INTO $table (${names.join(', ')}) '
        'VALUES (${List.filled(names.length, '?').join(', ')})',
        values,
      );
    }
  }
}

class _Backup {
  const _Backup(this.rows, this.summary);

  final Map<String, List<Map<String, Object?>>> rows;
  final BackupSummary summary;
}

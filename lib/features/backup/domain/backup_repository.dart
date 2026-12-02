/// Why a backup file was refused. The current data is untouched in every case.
enum BackupProblem {
  /// Not a FluentPath backup, or not readable.
  notABackup,

  /// Made by a newer version of the app.
  tooNew,

  /// Damaged or edited: the checksum or the data does not match.
  damaged,

  /// Intact, but refers to lessons or words this version does not have.
  unknownContent,
}

class BackupException implements Exception {
  const BackupException(this.problem, [this.detail = '']);

  final BackupProblem problem;
  final String detail;

  @override
  String toString() => 'BackupException(${problem.name}) $detail';
}

/// What a validated backup contains, shown before the learner confirms.
class BackupSummary {
  const BackupSummary({
    required this.createdAt,
    required this.profileNames,
    required this.lessonsCompleted,
    required this.wordsInReview,
  });

  /// UTC.
  final DateTime createdAt;
  final List<String> profileNames;
  final int lessonsCompleted;
  final int wordsInReview;
}

/// Backs up learner data only. Lessons ship with the app, and voice recordings
/// are never kept, so neither is included.
abstract interface class BackupRepository {
  Future<String> export();

  /// Checks the file without changing anything. Throws [BackupException].
  BackupSummary inspect(String source);

  /// Replaces all learner data with the backup in one transaction. On any
  /// failure nothing changes and a [BackupException] is thrown.
  Future<void> restore(String source);
}

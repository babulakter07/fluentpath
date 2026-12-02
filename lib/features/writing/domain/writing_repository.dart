import 'package:fluentpath/features/writing/domain/writing_checker.dart';

/// Matches the database constraint on `writing_submissions.kind`.
enum WritingKind { sentence, paragraph, story, email, professional }

class WritingEntry {
  const WritingEntry({
    required this.id,
    required this.kind,
    required this.body,
    required this.updatedAt,
    required this.issueCount,
  });

  final int id;
  final WritingKind kind;
  final String body;

  /// UTC.
  final DateTime updatedAt;
  final int issueCount;
}

abstract interface class WritingRepository {
  static const int maxLength = 5000;
  static const int defaultWeeklyWordGoal = 150;

  /// Saves a piece of writing with the corrections found in it. Returns its ID.
  /// Give that ID as [replacing] to update a piece saved earlier, so that it is
  /// not listed or counted twice.
  Future<int> save(
    int profileId, {
    required WritingKind kind,
    required String body,
    required List<WritingIssue> issues,
    required String source,
    int? replacing,
  });

  /// Newest first.
  Future<List<WritingEntry>> history(int profileId, {int limit = 30});

  Future<void> delete(int profileId, int submissionId);

  /// Words saved since [from].
  Future<int> wordsSince(int profileId, DateTime from);

  Future<int> weeklyWordGoal(int profileId);

  Future<void> setWeeklyWordGoal(int profileId, int words);
}

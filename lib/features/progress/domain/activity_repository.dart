import 'package:fluentpath/features/progress/domain/recommendation_engine.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';

class DayStudy {
  const DayStudy(this.localDate, this.seconds);

  final String localDate;
  final int seconds;
}

abstract interface class ActivityRepository {
  /// Records a piece of real study: time, today's goal and the streak. Call it
  /// only after the learner actually did something, not for opening a screen.
  /// Too-short visits are ignored.
  Future<void> logStudy(
    int profileId, {
    required String activity,
    required DateTime startedAt,
    required Duration elapsed,
  });

  Future<Streak> streak(int profileId);

  /// The last [days] calendar days ending today, oldest first, with zeros.
  Future<List<DayStudy>> recentDays(int profileId, {int days = 7});

  /// Based on the latest answers for each skill.
  Future<List<SkillAccuracy>> skillAccuracy(int profileId);

  /// Calendar days since the last session of [activity]; null if never.
  Future<int?> daysSince(int profileId, String activity);

  Future<int> sessionCount(int profileId, String activity);

  /// Awards XP once per [sourceKey]. Returns true if newly awarded.
  Future<bool> awardXp(
    int profileId, {
    required int points,
    required String reason,
    required String sourceKey,
  });

  Future<int> totalXp(int profileId);

  /// Source keys starting with [prefix] that have already earned XP. This is
  /// how finished scenarios, passages and assessments are remembered.
  Future<Set<String>> earnedSources(int profileId, String prefix);

  /// Activities with logged study today, such as `writing` or `listening`.
  Future<Set<String>> activitiesToday(int profileId);

  /// Grants any newly earned badges and returns all earned codes.
  Future<Set<String>> syncAchievements(int profileId, LearnerTotals totals);

  Future<bool> isChallengeDone(int profileId, String kind);

  Future<void> completeChallenge(int profileId, String kind);

  /// Deletes answers, sessions, progress, mistakes, review state, streaks,
  /// XP, badges, writing and speaking history. The profile itself remains.
  Future<void> clearHistory(int profileId);
}

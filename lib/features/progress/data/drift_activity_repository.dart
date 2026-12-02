import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/progress/domain/activity_repository.dart';
import 'package:fluentpath/features/progress/domain/daily_challenges.dart';
import 'package:fluentpath/features/progress/domain/recommendation_engine.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';

class DriftActivityRepository implements ActivityRepository {
  DriftActivityRepository(this._db, {this._clock = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _clock;

  static const int _skillWindow = 50;

  String get _today => localDateKey(_clock());

  @override
  Future<void> logStudy(
    int profileId, {
    required String activity,
    required DateTime startedAt,
    required Duration elapsed,
  }) async {
    final seconds = StudyTime.countable(elapsed);
    if (seconds == 0) return;
    final date = localDateKey(startedAt);
    await _db.transaction(() async {
      await _db
          .into(_db.learningSessions)
          .insert(
            LearningSessionsCompanion.insert(
              profileId: profileId,
              activity: activity,
              startedAt: startedAt.toUtc(),
              endedAt: Value(_clock().toUtc()),
              activeSeconds: Value(seconds),
              localDate: date,
            ),
          );

      final preferences = await (_db.select(
        _db.userLearningPreferences,
      )..where((row) => row.profileId.equals(profileId))).getSingle();
      await _db
          .into(_db.dailyLearningGoals)
          .insert(
            DailyLearningGoalsCompanion.insert(
              profileId: profileId,
              localDate: date,
              targetMinutes: preferences.dailyStudyMinutes,
            ),
            mode: InsertMode.insertOrIgnore,
          );
      await _db.customUpdate(
        'UPDATE daily_learning_goals SET achieved_seconds = '
        'achieved_seconds + ? WHERE profile_id = ? AND local_date = ?',
        variables: [
          Variable<int>(seconds),
          Variable<int>(profileId),
          Variable<String>(date),
        ],
        updates: {_db.dailyLearningGoals},
      );
      final goal =
          await (_db.select(_db.dailyLearningGoals)..where(
                (row) =>
                    row.profileId.equals(profileId) &
                    row.localDate.equals(date),
              ))
              .getSingle();
      if (goal.achievedSeconds >= goal.targetMinutes * 60) {
        await awardXp(
          profileId,
          points: XpRules.dailyGoalMet,
          reason: 'dailyGoal',
          sourceKey: 'goal:$date',
        );
      }

      if (date == _today &&
          ChallengeKind.values.any((kind) => kind.activity == activity)) {
        // Pays once per part per day.
        await completeChallenge(profileId, activity);
      }

      final updated = (await streak(profileId)).recordActivity(date);
      await _db
          .into(_db.learningStreaks)
          .insertOnConflictUpdate(
            LearningStreaksCompanion.insert(
              profileId: Value(profileId),
              currentDays: Value(updated.current),
              longestDays: Value(updated.longest),
              lastActiveLocalDate: Value(updated.lastActiveDate),
            ),
          );
    });
  }

  @override
  Future<Streak> streak(int profileId) async {
    final row = await (_db.select(
      _db.learningStreaks,
    )..where((row) => row.profileId.equals(profileId))).getSingleOrNull();
    return row == null
        ? const Streak()
        : Streak(
            current: row.currentDays,
            longest: row.longestDays,
            lastActiveDate: row.lastActiveLocalDate,
          );
  }

  @override
  Future<List<DayStudy>> recentDays(int profileId, {int days = 7}) async {
    final now = _clock().toLocal();
    final keys = [
      for (var back = days - 1; back >= 0; back--)
        localDateKey(DateTime(now.year, now.month, now.day - back, 12)),
    ];
    final rows =
        await (_db.select(_db.dailyLearningGoals)..where(
              (row) =>
                  row.profileId.equals(profileId) & row.localDate.isIn(keys),
            ))
            .get();
    final byDate = {for (final row in rows) row.localDate: row.achievedSeconds};
    return [for (final key in keys) DayStudy(key, byDate[key] ?? 0)];
  }

  @override
  Future<List<SkillAccuracy>> skillAccuracy(int profileId) async {
    final rows = await _db
        .customSelect(
          'SELECT skill, SUM(is_correct) AS correct, COUNT(*) AS total FROM ('
          'SELECT e.skill AS skill, a.is_correct AS is_correct, '
          'ROW_NUMBER() OVER (PARTITION BY e.skill ORDER BY a.id DESC) AS n '
          'FROM user_answers a JOIN exercises e ON e.id = a.exercise_id '
          'WHERE a.profile_id = ?) WHERE n <= $_skillWindow '
          'GROUP BY skill ORDER BY skill',
          variables: [Variable<int>(profileId)],
        )
        .get();
    return [
      for (final row in rows)
        SkillAccuracy(
          skill: row.read<String>('skill'),
          correct: row.read<int>('correct'),
          total: row.read<int>('total'),
        ),
    ];
  }

  @override
  Future<int?> daysSince(int profileId, String activity) async {
    final row =
        await (_db.select(_db.learningSessions)
              ..where(
                (row) =>
                    row.profileId.equals(profileId) &
                    row.activity.equals(activity),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.localDate)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : daysBetween(row.localDate, _today);
  }

  @override
  Future<int> sessionCount(int profileId, String activity) async {
    final rows =
        await (_db.select(_db.learningSessions)..where(
              (row) =>
                  row.profileId.equals(profileId) &
                  row.activity.equals(activity),
            ))
            .get();
    return rows.length;
  }

  @override
  Future<bool> awardXp(
    int profileId, {
    required int points,
    required String reason,
    required String sourceKey,
  }) {
    return _db.transaction(() async {
      final existing =
          await (_db.select(_db.userXpHistory)..where(
                (row) =>
                    row.profileId.equals(profileId) &
                    row.sourceKey.equals(sourceKey),
              ))
              .getSingleOrNull();
      if (existing != null) return false;
      await _db
          .into(_db.userXpHistory)
          .insert(
            UserXpHistoryCompanion.insert(
              profileId: profileId,
              points: points,
              reason: reason,
              sourceKey: sourceKey,
              earnedAt: _clock().toUtc(),
            ),
          );
      return true;
    });
  }

  @override
  Future<Set<String>> earnedSources(int profileId, String prefix) async {
    final rows = await (_db.select(
      _db.userXpHistory,
    )..where((row) => row.profileId.equals(profileId))).get();
    return {
      for (final row in rows)
        if (row.sourceKey.startsWith(prefix)) row.sourceKey,
    };
  }

  @override
  Future<Set<String>> activitiesToday(int profileId) async {
    final rows =
        await (_db.select(_db.learningSessions)..where(
              (row) =>
                  row.profileId.equals(profileId) &
                  row.localDate.equals(_today),
            ))
            .get();
    return {for (final row in rows) row.activity};
  }

  @override
  Future<int> totalXp(int profileId) async {
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM(points), 0) AS total FROM user_xp_history '
          'WHERE profile_id = ?',
          variables: [Variable<int>(profileId)],
        )
        .getSingle();
    return row.read<int>('total');
  }

  @override
  Future<Set<String>> syncAchievements(int profileId, LearnerTotals totals) {
    return _db.transaction(() async {
      for (final achievement in achievements) {
        if (!achievement.isEarned(totals)) continue;
        await _db
            .into(_db.userAchievements)
            .insert(
              UserAchievementsCompanion.insert(
                profileId: profileId,
                achievementCode: achievement.code,
                earnedAt: _clock().toUtc(),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      final rows = await (_db.select(
        _db.userAchievements,
      )..where((row) => row.profileId.equals(profileId))).get();
      return {for (final row in rows) row.achievementCode};
    });
  }

  @override
  Future<bool> isChallengeDone(int profileId, String kind) async {
    final row =
        await (_db.select(_db.dailyChallenges)..where(
              (row) =>
                  row.profileId.equals(profileId) &
                  row.localDate.equals(_today) &
                  row.kind.equals(kind),
            ))
            .getSingleOrNull();
    return row?.completedAt != null;
  }

  @override
  Future<void> completeChallenge(int profileId, String kind) {
    return _db.transaction(() async {
      final date = _today;
      await _db
          .into(_db.dailyChallenges)
          .insert(
            DailyChallengesCompanion.insert(
              profileId: profileId,
              localDate: date,
              kind: kind,
              completedAt: Value(_clock().toUtc()),
            ),
            mode: InsertMode.insertOrIgnore,
          );
      await awardXp(
        profileId,
        points: XpRules.dailyChallenge,
        reason: 'dailyChallenge',
        sourceKey: 'challenge:$kind:$date',
      );
    });
  }

  @override
  Future<void> clearHistory(int profileId) {
    // Children of these tables are removed by cascades.
    const tables = [
      'user_answers',
      'learning_sessions',
      'user_lesson_progress',
      'daily_learning_goals',
      'daily_challenges',
      'user_vocabulary',
      'speaking_sessions',
      'writing_submissions',
      'mistake_notebook',
      'user_skill_scores',
      'user_weak_topics',
      'learning_recommendations',
      'learning_streaks',
      'user_achievements',
      'user_xp_history',
    ];
    return _db.transaction(() async {
      for (final name in tables) {
        await _db.customUpdate(
          'DELETE FROM $name WHERE profile_id = ?',
          variables: [Variable<int>(profileId)],
          updates: {
            for (final table in _db.allTables)
              if (table.actualTableName == name) table,
          },
        );
      }
    });
  }
}

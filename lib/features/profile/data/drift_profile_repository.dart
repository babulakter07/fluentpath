import 'package:drift/drift.dart';
import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/profile/domain/learner_profile.dart';
import 'package:fluentpath/features/profile/domain/profile_repository.dart';

class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository(this._db, {this._clock = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<LearnerProfile> create(NewLearnerProfile profile) {
    final problems = profile.validate();
    if (problems.isNotEmpty) return Future.error(InvalidProfile(problems));
    final now = _clock().toUtc();

    return _db.transaction(() async {
      await _db
          .update(_db.userProfiles)
          .write(const UserProfilesCompanion(isActive: Value(false)));
      final id = await _db
          .into(_db.userProfiles)
          .insert(
            UserProfilesCompanion.insert(
              displayName: profile.displayName.trim(),
              currentLevelCode: profile.levelCode,
              isActive: const Value(true),
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _db
          .into(_db.userLearningPreferences)
          .insert(
            UserLearningPreferencesCompanion.insert(
              profileId: Value(id),
              dailyStudyMinutes: profile.dailyStudyMinutes,
              updatedAt: now,
            ),
          );
      for (final goal in profile.goals) {
        await _db
            .into(_db.userLearningGoals)
            .insert(
              UserLearningGoalsCompanion.insert(
                profileId: id,
                goal: goal.name,
                createdAt: now,
              ),
            );
      }
      await _db
          .into(_db.learningStreaks)
          .insert(LearningStreaksCompanion.insert(profileId: Value(id)));
      return (await activeProfile())!;
    });
  }

  @override
  Future<LearnerProfile?> activeProfile() async {
    final row =
        await (_db.select(_db.userProfiles)
              ..where((profile) => profile.isActive)
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return null;
    final preferences = await (_db.select(
      _db.userLearningPreferences,
    )..where((preference) => preference.profileId.equals(row.id))).getSingle();
    final goals = await (_db.select(
      _db.userLearningGoals,
    )..where((goal) => goal.profileId.equals(row.id))).get();
    final knownGoals = LearningGoal.values.asNameMap();
    return LearnerProfile(
      id: row.id,
      displayName: row.displayName,
      levelCode: row.currentLevelCode,
      dailyStudyMinutes: preferences.dailyStudyMinutes,
      goals: {for (final goal in goals) ?knownGoals[goal.goal]},
      isActive: row.isActive,
      createdAt: row.createdAt.toUtc(),
    );
  }

  @override
  Future<void> setLevel(int profileId, String levelCode) async {
    await (_db.update(
      _db.userProfiles,
    )..where((row) => row.id.equals(profileId))).write(
      UserProfilesCompanion(
        currentLevelCode: Value(levelCode),
        updatedAt: Value(_clock().toUtc()),
      ),
    );
  }

  @override
  Future<void> updatePreferences(
    int profileId, {
    required int dailyStudyMinutes,
    required Set<LearningGoal> goals,
  }) {
    final problems = NewLearnerProfile(
      displayName: 'valid',
      levelCode: 'A0',
      dailyStudyMinutes: dailyStudyMinutes,
      goals: goals,
    ).validate();
    if (problems.isNotEmpty) return Future.error(InvalidProfile(problems));
    final now = _clock().toUtc();
    return _db.transaction(() async {
      await (_db.update(
        _db.userLearningPreferences,
      )..where((row) => row.profileId.equals(profileId))).write(
        UserLearningPreferencesCompanion(
          dailyStudyMinutes: Value(dailyStudyMinutes),
          updatedAt: Value(now),
        ),
      );
      await (_db.delete(
        _db.userLearningGoals,
      )..where((row) => row.profileId.equals(profileId))).go();
      for (final goal in goals) {
        await _db
            .into(_db.userLearningGoals)
            .insert(
              UserLearningGoalsCompanion.insert(
                profileId: profileId,
                goal: goal.name,
                createdAt: now,
              ),
            );
      }
    });
  }

  @override
  Future<void> delete(int profileId) async {
    await (_db.delete(
      _db.userProfiles,
    )..where((profile) => profile.id.equals(profileId))).go();
  }
}

import 'package:fluentpath/core/database/app_database.dart';
import 'package:fluentpath/features/profile/data/drift_profile_repository.dart';
import 'package:fluentpath/features/profile/domain/learner_profile.dart';

const newLearner = NewLearnerProfile(
  displayName: 'Learner',
  levelCode: 'A1',
  dailyStudyMinutes: 15,
  goals: {LearningGoal.study},
);

/// Requires content (and so the levels) to be imported first.
Future<int> createProfile(AppDatabase db) async =>
    (await DriftProfileRepository(db).create(newLearner)).id;

import 'package:fluentpath/features/profile/domain/learner_profile.dart';

abstract interface class ProfileRepository {
  /// Creates a profile and makes it active. Throws [InvalidProfile] for bad
  /// input. The level must already exist in the database.
  Future<LearnerProfile> create(NewLearnerProfile profile);

  Future<LearnerProfile?> activeProfile();

  /// Permanently deletes the profile and all of its learning history. Callers
  /// must obtain explicit confirmation first.
  Future<void> delete(int profileId);
}

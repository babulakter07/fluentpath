import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/profile/data/profile_providers.dart';
import 'package:fluentpath/features/profile/domain/learner_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Null until onboarding creates a profile.
final activeProfileProvider = FutureProvider<LearnerProfile?>((ref) {
  ref.watch(learnerDataRevisionProvider);
  return ref.watch(profileRepositoryProvider).activeProfile();
});

/// For screens that can only be reached once a profile exists.
final currentProfileProvider = FutureProvider<LearnerProfile>((ref) async {
  final profile = await ref.watch(activeProfileProvider.future);
  if (profile == null) throw StateError('No learner profile');
  return profile;
});

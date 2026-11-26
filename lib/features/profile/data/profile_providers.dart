import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/features/profile/data/drift_profile_repository.dart';
import 'package:fluentpath/features/profile/domain/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => DriftProfileRepository(ref.watch(appDatabaseProvider)),
);

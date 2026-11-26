import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/features/progress/data/drift_progress_repository.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => DriftProgressRepository(ref.watch(appDatabaseProvider)),
);

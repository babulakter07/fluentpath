import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/mistakes/data/drift_mistake_repository.dart';
import 'package:fluentpath/features/mistakes/domain/mistake_repository.dart';
import 'package:fluentpath/features/progress/data/drift_activity_repository.dart';
import 'package:fluentpath/features/progress/data/progress_providers.dart';
import 'package:fluentpath/features/progress/domain/activity_repository.dart';
import 'package:fluentpath/features/progress/domain/study_service.dart';
import 'package:fluentpath/features/vocabulary/data/drift_study_vocabulary_repository.dart';
import 'package:fluentpath/features/vocabulary/domain/study_vocabulary_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => DriftActivityRepository(ref.watch(appDatabaseProvider)),
);

final mistakeRepositoryProvider = Provider<MistakeRepository>(
  (ref) => DriftMistakeRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(progressRepositoryProvider),
  ),
);

final studyVocabularyRepositoryProvider = Provider<StudyVocabularyRepository>(
  (ref) => DriftStudyVocabularyRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(contentRepositoryProvider),
  ),
);

final studyServiceProvider = Provider<StudyService>(
  (ref) => StudyService(
    ref.watch(progressRepositoryProvider),
    ref.watch(mistakeRepositoryProvider),
    ref.watch(activityRepositoryProvider),
  ),
);

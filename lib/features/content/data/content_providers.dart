import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/features/content/data/bundled_content_synchronizer.dart';
import 'package:fluentpath/features/content/data/content_importer.dart';
import 'package:fluentpath/features/content/data/drift_content_repository.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/content/domain/content_synchronizer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => DriftContentRepository(ref.watch(appDatabaseProvider)),
);

final contentSynchronizerProvider = Provider<ContentSynchronizer>(
  (ref) => BundledContentSynchronizer(
    ContentImporter(ref.watch(appDatabaseProvider)),
    rootBundle,
  ),
);

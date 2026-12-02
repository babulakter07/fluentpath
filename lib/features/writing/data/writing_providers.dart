import 'package:fluentpath/core/database/database_providers.dart';
import 'package:fluentpath/features/writing/data/drift_writing_repository.dart';
import 'package:fluentpath/features/writing/domain/writing_checker.dart';
import 'package:fluentpath/features/writing/domain/writing_prompt.dart';
import 'package:fluentpath/features/writing/domain/writing_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final writingRepositoryProvider = Provider<WritingRepository>(
  (ref) => DriftWritingRepository(ref.watch(appDatabaseProvider)),
);

final writingCorrectorProvider = Provider<WritingCorrector>(
  (ref) => const RuleBasedWritingChecker(),
);

final writingPromptsProvider = FutureProvider<List<WritingPrompt>>(
  (ref) async =>
      parseWritingPrompts(await rootBundle.loadString(writingPromptsAsset)),
);

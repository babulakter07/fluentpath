import 'package:fluentpath/features/ai_tutor/domain/rule_based_tutor.dart';
import 'package:fluentpath/features/ai_tutor/domain/tutor_provider.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/writing/data/writing_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final aiTutorProvider = Provider<AiTutorProvider>(
  (ref) => RuleBasedTutor(
    ref.watch(contentRepositoryProvider),
    ref.watch(writingCorrectorProvider),
  ),
);

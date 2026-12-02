import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A lesson's passage with the questions that are about it.
class Passage {
  const Passage({
    required this.lessonId,
    required this.levelCode,
    required this.text,
    required this.questions,
  });

  final String lessonId;
  final String levelCode;
  final ReadingPassage text;
  final List<Exercise> questions;
}

/// Reading and listening reuse the same passages, but are completed
/// separately.
enum PassageMode {
  reading('reading'),
  listening('listening');

  const PassageMode(this.activity);

  /// The study activity name.
  final String activity;

  String sourceKey(String passageId) => '$name:$passageId';
}

class PassageCatalog {
  const PassageCatalog(this.passages, this.completed);

  /// The learner's own level first, then lower levels.
  final List<Passage> passages;

  /// Source keys of completed passages.
  final Set<String> completed;
}

final passageCatalogProvider = FutureProvider.autoDispose
    .family<PassageCatalog, PassageMode>((ref, mode) async {
      ref.watch(learnerDataRevisionProvider);
      final profile = await ref.watch(currentProfileProvider.future);
      final content = ref.watch(contentRepositoryProvider);
      final passages = <Passage>[];
      for (final level in LevelProgression.levels.reversed) {
        if (!LevelProgression.isUnlocked(level, profile.levelCode)) continue;
        final summaries = await content.lessonsForLevel(level);
        for (final lesson in await content.lessonsByIds([
          for (final summary in summaries) summary.id,
        ])) {
          final questions = [
            for (final exercise in [...lesson.practice, ...lesson.assessment])
              if (exercise.skill == Skill.reading) exercise,
          ];
          for (final text in lesson.readings) {
            passages.add(
              Passage(
                lessonId: lesson.id,
                levelCode: level,
                text: text,
                questions: questions,
              ),
            );
          }
        }
      }
      return PassageCatalog(
        passages,
        await ref
            .watch(activityRepositoryProvider)
            .earnedSources(profile.id, '${mode.name}:'),
      );
    });

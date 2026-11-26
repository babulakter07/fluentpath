/// Material for practice sessions, drawn from the learner's unlocked lessons.
library;

import 'dart:math';

import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/content/data/content_providers.dart';
import 'package:fluentpath/features/content/domain/content_repository.dart';
import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/data/progress_providers.dart';
import 'package:fluentpath/features/progress/data/study_providers.dart';
import 'package:fluentpath/features/progress/domain/progress_repository.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const int practiceSetSize = 5;

Future<List<LessonDetail>> _lessonsAt(
  ContentRepository content,
  String levelCode,
) async {
  final result = <LessonDetail>[];
  for (final summary in await content.lessonsForLevel(levelCode)) {
    final detail = await content.lesson(summary.id);
    if (detail != null) result.add(detail);
  }
  return result;
}

/// Example sentences for listening and speaking, from the learner's level,
/// topped up from lower levels. A new random set each time it is read.
final practiceSentencesProvider =
    FutureProvider.autoDispose<List<ExampleSentence>>((ref) async {
      final profile = await ref.watch(currentProfileProvider.future);
      final content = ref.watch(contentRepositoryProvider);
      final random = Random();
      final sentences = <ExampleSentence>[];
      final top = LevelProgression.levels.indexOf(profile.levelCode);
      for (var index = top; index >= 0; index--) {
        final atLevel = [
          for (final lesson in await _lessonsAt(
            content,
            LevelProgression.levels[index],
          )) ...[
            for (final section in lesson.sections)
              if (section.kind == SectionKind.example)
                ExampleSentence(en: section.text.en, bn: section.text.bn),
            for (final word in lesson.vocabulary) ...word.examples,
          ],
        ]..shuffle(random);
        sentences.addAll(atLevel.take(practiceSetSize - sentences.length));
        if (sentences.length >= practiceSetSize) break;
      }
      return sentences;
    });

/// Up to ten questions from lessons the learner has completed.
final revisionQuizProvider = FutureProvider.autoDispose<List<ExerciseRef>>((
  ref,
) async {
  final profile = await ref.watch(currentProfileProvider.future);
  final content = ref.watch(contentRepositoryProvider);
  final progress = await ref
      .watch(progressRepositoryProvider)
      .lessonProgress(profile.id);
  final refs = <ExerciseRef>[];
  for (final item in progress) {
    if (item.status != LessonStatus.completed) continue;
    final lesson = await content.lesson(item.lessonId);
    if (lesson == null) continue;
    for (final exercise in [...lesson.practice, ...lesson.assessment]) {
      // Reading questions need their passage, which this quiz does not show.
      if (exercise.skill != Skill.reading) {
        refs.add(ExerciseRef(lessonId: lesson.id, exercise: exercise));
      }
    }
  }
  refs.shuffle();
  return refs.take(10).toList();
});

/// The exercises behind open mistakes, most repeated first.
final mistakeExercisesProvider = FutureProvider.autoDispose<List<ExerciseRef>>((
  ref,
) async {
  ref.watch(learnerDataRevisionProvider);
  final profile = await ref.watch(currentProfileProvider.future);
  final mistakes = await ref.watch(mistakeRepositoryProvider).open(profile.id);
  final byId = await ref.watch(contentRepositoryProvider).exercisesByIds([
    for (final mistake in mistakes) ?mistake.exerciseId,
  ]);
  return [for (final mistake in mistakes) ?byId[mistake.exerciseId]]
      .take(10)
      .toList();
});

/// The authoring model of a content pack, independent of storage and format.
library;

import 'package:fluentpath/features/content/domain/content_types.dart';

class ContentPack {
  const ContentPack({
    required this.packId,
    required this.version,
    required this.levelCode,
    required this.grammarTopics,
    required this.vocabulary,
    required this.courses,
  });

  final String packId;
  final int version;
  final String levelCode;
  final List<PackGrammarTopic> grammarTopics;
  final List<VocabularyEntry> vocabulary;
  final List<PackCourse> courses;

  Iterable<PackLesson> get lessons => [
    for (final course in courses)
      for (final module in course.modules) ...module.lessons,
  ];
}

class PackGrammarTopic {
  const PackGrammarTopic({
    required this.id,
    required this.title,
    required this.summary,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText summary;
}

class PackCourse {
  const PackCourse({
    required this.id,
    required this.title,
    required this.modules,
  });

  final String id;
  final LocalizedText title;
  final List<PackModule> modules;
}

class PackModule {
  const PackModule({
    required this.id,
    required this.title,
    required this.lessons,
  });

  final String id;
  final LocalizedText title;
  final List<PackLesson> lessons;
}

class PackLesson {
  const PackLesson({
    required this.id,
    required this.title,
    required this.description,
    required this.objective,
    required this.estimatedMinutes,
    required this.sections,
    required this.vocabularyIds,
    required this.practice,
    required this.assessment,
    this.grammarTopicId,
    this.reading,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final LocalizedText objective;
  final int estimatedMinutes;
  final String? grammarTopicId;
  final List<LessonSection> sections;
  final List<String> vocabularyIds;
  final List<Exercise> practice;
  final List<Exercise> assessment;
  final ReadingPassage? reading;
}

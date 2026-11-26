import 'package:fluentpath/features/content/domain/content_types.dart';

class LearningLevel {
  const LearningLevel({required this.code, required this.title});

  final String code;
  final LocalizedText title;
}

class LessonSummary {
  const LessonSummary({
    required this.id,
    required this.courseId,
    required this.moduleId,
    required this.title,
    required this.description,
    required this.estimatedMinutes,
  });

  final String id;
  final String courseId;
  final String moduleId;
  final LocalizedText title;
  final LocalizedText description;
  final int estimatedMinutes;
}

class LessonDetail {
  const LessonDetail({
    required this.id,
    required this.title,
    required this.description,
    required this.objective,
    required this.estimatedMinutes,
    required this.sections,
    required this.vocabulary,
    required this.practice,
    required this.assessment,
    required this.readings,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final LocalizedText objective;
  final int estimatedMinutes;
  final List<LessonSection> sections;
  final List<VocabularyEntry> vocabulary;
  final List<Exercise> practice;
  final List<Exercise> assessment;
  final List<ReadingPassage> readings;
}

/// Read access to current (non-retired) content.
abstract interface class ContentRepository {
  Future<List<LearningLevel>> levels();

  /// In course, module and lesson order.
  Future<List<LessonSummary>> lessonsForLevel(String levelCode);

  /// Null when the lesson does not exist or is retired.
  Future<LessonDetail?> lesson(String lessonId);

  /// Matches [query] at the start of the English word or anywhere in the Bangla
  /// meaning. Results are paged and alphabetical.
  Future<List<VocabularyEntry>> searchVocabulary({
    String query = '',
    String? levelCode,
    int limit = 30,
    int offset = 0,
  });
}

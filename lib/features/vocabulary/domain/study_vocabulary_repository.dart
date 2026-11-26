import 'package:fluentpath/features/content/domain/content_types.dart';
import 'package:fluentpath/features/vocabulary/domain/review_scheduler.dart';

/// A learner's own state for a word.
class WordStatus {
  const WordStatus({this.isFavorite = false, this.note, this.card});

  final bool isFavorite;
  final String? note;

  /// Null until the word is added to review.
  final ReviewCard? card;
}

class StudyWord {
  const StudyWord({required this.entry, required this.status});

  final VocabularyEntry entry;
  final WordStatus status;
}

class VocabularyStats {
  const VocabularyStats({
    this.inReview = 0,
    this.mastered = 0,
    this.due = 0,
    this.reviews = 0,
    this.remembered = 0,
    this.reviewedWords = 0,
  });

  final int inReview;
  final int mastered;
  final int due;

  /// All reviews ever made, and how many were not rated "again".
  final int reviews;
  final int remembered;
  final int reviewedWords;
}

abstract interface class StudyVocabularyRepository {
  static const int maxNoteLength = 500;

  Future<WordStatus> status(int profileId, String vocabularyId);

  Future<void> setFavorite(int profileId, String vocabularyId, bool value);

  Future<void> saveNote(int profileId, String vocabularyId, String note);

  /// Adds words to the review queue; words already there keep their schedule.
  Future<void> addToReview(int profileId, Iterable<String> vocabularyIds);

  /// Cards due now, oldest first.
  Future<List<StudyWord>> dueCards(int profileId, {int limit = 20});

  Future<void> rate(int profileId, String vocabularyId, ReviewRating rating);

  /// Words the learner marked as favorites or annotated.
  Future<List<StudyWord>> notebook(int profileId);

  Future<VocabularyStats> stats(int profileId);
}

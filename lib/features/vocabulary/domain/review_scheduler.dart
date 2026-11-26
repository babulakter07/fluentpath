import 'package:fsrs/fsrs.dart' as fsrs;

enum ReviewRating { again, hard, good, easy }

enum ReviewState { fresh, learning, review, relearning }

class ReviewCard {
  const ReviewCard({
    required this.state,
    required this.dueAt,
    this.step,
    this.stability,
    this.difficulty,
    this.repetitions = 0,
    this.lapses = 0,
    this.lastReviewedAt,
  });

  const ReviewCard.fresh(DateTime now)
    : this(state: ReviewState.fresh, dueAt: now);

  final ReviewState state;
  final DateTime dueAt;
  final int? step;
  final double? stability;
  final double? difficulty;
  final int repetitions;
  final int lapses;
  final DateTime? lastReviewedAt;

  /// A word counts as mastered only when FSRS expects it to be remembered for
  /// at least three weeks after several successful reviews. One correct answer
  /// can never do that.
  bool get isMastered =>
      state == ReviewState.review &&
      (stability ?? 0) >= masteryStabilityDays &&
      repetitions >= masteryRepetitions;

  static const double masteryStabilityDays = 21;
  static const int masteryRepetitions = 3;
}

/// FSRS scheduling, delegated to the open-spaced-repetition `fsrs` package.
class ReviewScheduler {
  ReviewScheduler({bool enableFuzzing = true})
    : _scheduler = fsrs.Scheduler(enableFuzzing: enableFuzzing);

  final fsrs.Scheduler _scheduler;

  ReviewCard review(ReviewCard card, ReviewRating rating, DateTime now) {
    final time = now.toUtc();
    final result = _scheduler.reviewCard(_toFsrs(card, time), switch (rating) {
      ReviewRating.again => fsrs.Rating.again,
      ReviewRating.hard => fsrs.Rating.hard,
      ReviewRating.good => fsrs.Rating.good,
      ReviewRating.easy => fsrs.Rating.easy,
    }, reviewDateTime: time);
    final next = result.card;
    final lapsed =
        card.state == ReviewState.review && rating == ReviewRating.again;
    return ReviewCard(
      state: switch (next.state) {
        fsrs.State.learning => ReviewState.learning,
        fsrs.State.review => ReviewState.review,
        fsrs.State.relearning => ReviewState.relearning,
      },
      dueAt: next.due.toUtc(),
      step: next.step,
      stability: next.stability,
      difficulty: next.difficulty,
      repetitions: card.repetitions + 1,
      lapses: card.lapses + (lapsed ? 1 : 0),
      lastReviewedAt: time,
    );
  }

  fsrs.Card _toFsrs(ReviewCard card, DateTime now) {
    if (card.state == ReviewState.fresh) {
      return fsrs.Card(cardId: 1, due: now);
    }
    return fsrs.Card(
      cardId: 1,
      state: switch (card.state) {
        ReviewState.review => fsrs.State.review,
        ReviewState.relearning => fsrs.State.relearning,
        ReviewState.fresh || ReviewState.learning => fsrs.State.learning,
      },
      step: card.step,
      stability: card.stability,
      difficulty: card.difficulty,
      due: card.dueAt.toUtc(),
      lastReview: card.lastReviewedAt?.toUtc(),
    );
  }
}

/// The five parts of the daily challenge. A part is done when the learner has
/// really practised it today.
library;

enum ChallengeKind {
  vocabulary('vocabulary'),
  grammar('quiz'),
  listening('listening'),
  speaking('speaking'),
  writing('writing');

  const ChallengeKind(this.activity);

  /// The study activity that completes this part.
  final String activity;
}

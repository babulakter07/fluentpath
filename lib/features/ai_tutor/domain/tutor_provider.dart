/// The tutor seam. The built-in tutor is a set of rules. An external AI
/// service could implement [AiTutorProvider] later; it would need its own
/// consent screen, and no API key may ship inside the app.
library;

enum TutorTool { correct, meaning, grammar, examples, quiz }

class TutorRequest {
  const TutorRequest({
    required this.tool,
    required this.input,
    required this.levelCode,
    required this.inBangla,
  });

  final TutorTool tool;
  final String input;
  final String levelCode;
  final bool inBangla;
}

class TutorReply {
  const TutorReply(this.text, {this.lessonId, this.speak, this.onlineTerm});

  /// A word the lessons do not have, which the screen may search online.
  final String? onlineTerm;

  final String text;

  /// A lesson the learner can open to learn more.
  final String? lessonId;

  /// English worth hearing aloud.
  final String? speak;
}

abstract interface class AiTutorProvider {
  /// False for providers that work fully offline.
  bool get requiresInternet;

  Future<TutorReply> respond(TutorRequest request);
}

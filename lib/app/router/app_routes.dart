abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String learn = '/learn';
  static const String practice = '/practice';
  static const String aiTutor = '/ai-tutor';
  static const String profile = '/profile';

  /// Child segment of [profile].
  static const String settingsSegment = 'settings';
  static const String settings = '$profile/$settingsSegment';

  // Full-screen study flows, shown above the tab bar.
  static const String lessonPattern = '/lesson/:id';
  static String lesson(String id) => '/lesson/$id';
  static const String flashcards = '/flashcards';
  static const String quiz = '/quiz';
  static const String mistakes = '/mistakes';
  static const String dailyChallenge = '/daily-challenge';
  static const String listening = '/listening';
  static const String speaking = '/speaking';
  static const String shadowing = '/shadowing';
}

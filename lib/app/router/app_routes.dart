abstract final class AppRoutes {
  static const String home = '/home';
  static const String learn = '/learn';
  static const String practice = '/practice';
  static const String aiTutor = '/ai-tutor';
  static const String profile = '/profile';

  /// Child segment of [profile].
  static const String settingsSegment = 'settings';
  static const String settings = '$profile/$settingsSegment';
}

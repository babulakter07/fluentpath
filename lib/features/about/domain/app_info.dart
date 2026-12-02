/// The app's version and who made it.
abstract final class AppInfo {
  /// Keep both in step with `version:` in pubspec.yaml. A test checks them.
  static const String version = '1.3.4';
  static const int buildNumber = 11;
}

abstract final class DeveloperInfo {
  static const String name = 'Md. Babul Akter';
  static const String initials = 'BA';
  static const String email = 'babul.170126@s.pust.ac.bd';
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tagline => 'Your Journey to English Fluency.';

  @override
  String get navHome => 'Home';

  @override
  String get navLearn => 'Learn';

  @override
  String get navPractice => 'Practice';

  @override
  String get navAiTutor => 'AI Tutor';

  @override
  String get navProfile => 'Profile';

  @override
  String get homeWelcomeTitle => 'Welcome to FluentPath';

  @override
  String get homeEmptyTitle => 'No learning activity yet';

  @override
  String get homeEmptyMessage =>
      'Your daily progress and recommended lessons are still being built. They are not available in this version.';

  @override
  String get learnEmptyTitle => 'Lessons are not available yet';

  @override
  String get learnEmptyMessage =>
      'Courses, vocabulary, grammar and reading are still being built.';

  @override
  String get practiceEmptyTitle => 'Practice is not available yet';

  @override
  String get practiceEmptyMessage =>
      'Flashcards, quizzes, listening, speaking and writing exercises are still being built.';

  @override
  String get aiTutorEmptyTitle => 'The tutor is not available yet';

  @override
  String get aiTutorEmptyMessage =>
      'No tutor or AI service is connected in this version.';

  @override
  String get profileEmptyTitle => 'No learner profile yet';

  @override
  String get profileEmptyMessage =>
      'Learning statistics and achievements are still being built.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'Use system setting';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsExplanationLanguage => 'Explanation language';

  @override
  String get settingsExplanationLanguageHint =>
      'Used for explanations and app guidance. You are always learning English.';

  @override
  String get settingsSaveError =>
      'Your setting could not be saved. Please try again.';

  @override
  String get startupLoading => 'Preparing your learning space';

  @override
  String get startupErrorTitle => 'FluentPath could not start';

  @override
  String get startupErrorMessage =>
      'The local learning data could not be prepared. Your data has not been deleted.';

  @override
  String get pageNotFoundTitle => 'Page not found';

  @override
  String get pageNotFoundMessage => 'This screen does not exist.';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionGoHome => 'Go to Home';

  @override
  String get actionCancel => 'Cancel';
}

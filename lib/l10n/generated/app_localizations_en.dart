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
  String get aiTutorEmptyTitle => 'The tutor is not available yet';

  @override
  String get aiTutorEmptyMessage =>
      'No tutor or AI service is connected in this version.';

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

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionCheck => 'Check';

  @override
  String get actionDone => 'Done';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get loadErrorTitle => 'Something went wrong';

  @override
  String get loadErrorMessage => 'This could not be loaded. Please try again.';

  @override
  String get progressSaveError => 'Your progress could not be saved.';

  @override
  String get speak => 'Listen';

  @override
  String get speakSlowly => 'Listen slowly';

  @override
  String get speechUnavailable =>
      'English text-to-speech is not available. Check your phone\'s text-to-speech settings and install an English voice.';

  @override
  String get quizProgress => 'Quiz progress';

  @override
  String questionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get answerCorrect => 'Correct!';

  @override
  String answerIncorrect(String answer) {
    return 'Not quite. Answer: $answer';
  }

  @override
  String get onboardingIntro =>
      'Short lessons, practice and review that work offline. Let us set up your learning plan.';

  @override
  String get onboardingGoals => 'Why are you learning English?';

  @override
  String get onboardingTime => 'How long will you study each day?';

  @override
  String get onboardingName => 'What should we call you?';

  @override
  String get yourName => 'Your name';

  @override
  String get onboardingLevel => 'Find your starting level';

  @override
  String get placementIntro =>
      'Answer a few grammar and vocabulary questions. The test stops when the questions become too hard.';

  @override
  String get placementStart => 'Take the placement test';

  @override
  String get placementSkip => 'I am a complete beginner';

  @override
  String get placementHint =>
      'Do not guess if you can avoid it. Answers are not shown.';

  @override
  String placementResult(String level) {
    return 'Your starting level: $level';
  }

  @override
  String get placementDisclaimer =>
      'This is a short estimate of your grammar and vocabulary. It is not an official CEFR result.';

  @override
  String get startLearning => 'Start learning';

  @override
  String get goalEveryday => 'Everyday conversation';

  @override
  String get goalStudy => 'Study';

  @override
  String get goalJob => 'Finding a job';

  @override
  String get goalTech => 'Software and IT career';

  @override
  String get goalWork => 'Workplace communication';

  @override
  String get goalSpeaking => 'Speaking confidence';

  @override
  String minutesValue(int count) {
    return '$count min';
  }

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String currentLevel(String level) {
    return 'Level $level';
  }

  @override
  String get todayGoal => 'Today\'s goal';

  @override
  String goalProgress(int done, int target) {
    return '$done of $target minutes';
  }

  @override
  String streakDays(int count) {
    return '$count-day streak';
  }

  @override
  String levelReady(String level) {
    return 'You have shown strong results in every $level lesson.';
  }

  @override
  String levelUp(String level) {
    return 'Move to $level';
  }

  @override
  String get continueLearning => 'Continue learning';

  @override
  String get recommended => 'Recommended for you';

  @override
  String get wordOfTheDay => 'Word of the day';

  @override
  String recReview(int count) {
    return 'Review $count words that are due';
  }

  @override
  String recMistakes(int count) {
    return 'Practise your $count open mistakes';
  }

  @override
  String recRetry(String lesson) {
    return 'Try again to raise your score: $lesson';
  }

  @override
  String recWeakSkill(String skill) {
    return 'Practise $skill: your recent answers show it needs work';
  }

  @override
  String get recListening => 'Practise listening';

  @override
  String get skillVocabulary => 'Vocabulary';

  @override
  String get skillGrammar => 'Grammar';

  @override
  String get skillReading => 'Reading';

  @override
  String get skillWriting => 'Writing';

  @override
  String get skillListening => 'Listening';

  @override
  String get skillSpeaking => 'Speaking';

  @override
  String get tabLessons => 'Lessons';

  @override
  String get levelLocked => 'Locked until you reach this level.';

  @override
  String get openLesson => 'Open lesson';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusNotStarted => 'Not started';

  @override
  String get objective => 'What you will learn';

  @override
  String get commonMistake => 'Common mistake';

  @override
  String get startPractice => 'Start practice';

  @override
  String get practiceHeading => 'Practice';

  @override
  String assessmentHeading(int percent) {
    return 'Assessment: score $percent% to complete the lesson';
  }

  @override
  String scoreResult(int percent) {
    return 'Score: $percent%';
  }

  @override
  String get lessonPassed =>
      'Lesson completed. Its words are in your review cards.';

  @override
  String lessonNotPassed(int percent) {
    return 'You need $percent% to complete this lesson. Review it and try again.';
  }

  @override
  String get dailyChallenge => 'Daily challenge';

  @override
  String get flashcardsTitle => 'Vocabulary flashcards';

  @override
  String get practiceQuiz => 'Revision quiz';

  @override
  String get mistakesTitle => 'Mistake notebook';

  @override
  String get quizEmptyTitle => 'Nothing to practise yet';

  @override
  String get quizEmptyMessage =>
      'Complete a lesson first. Mistakes appear here when you answer a question wrongly.';

  @override
  String get quizDone => 'Well done for practising.';

  @override
  String get sessionDone => 'Session complete';

  @override
  String get listeningTitle => 'Listening: dictation';

  @override
  String get listeningHint => 'Play the sentence, then type what you hear.';

  @override
  String get typeWhatYouHear => 'Type what you hear';

  @override
  String wordsMatched(int matched, int expected) {
    return '$matched of $expected words matched';
  }

  @override
  String get wordMissing => 'missing';

  @override
  String get wordExtra => 'extra';

  @override
  String get comparisonLegend =>
      'Underlined words are missing. Crossed-out words are extra.';

  @override
  String get speakingTitle => 'Speaking practice';

  @override
  String get shadowingTitle => 'Shadowing';

  @override
  String get speakingHint => 'Read the sentence aloud.';

  @override
  String get shadowingHint =>
      'Listen, play it again if you like, then repeat it.';

  @override
  String get startSpeaking => 'Start speaking';

  @override
  String get stopListening => 'Stop';

  @override
  String youSaid(String text) {
    return 'Recognized: $text';
  }

  @override
  String get nextSentence => 'Next sentence';

  @override
  String get recognitionUnavailable =>
      'Speech recognition is not available. Allow microphone access and check that your phone has a speech recognition service.';

  @override
  String get recognitionNotice =>
      'Your phone\'s speech service turns speech into text and may use the internet. This compares words only. It does not score pronunciation. The app does not save audio.';

  @override
  String get noCardsTitle => 'No cards are due';

  @override
  String get noCardsMessage =>
      'Start a lesson or add words from Vocabulary. Come back when they are due.';

  @override
  String get recallHint => 'Try to remember the meaning first.';

  @override
  String get showAnswer => 'Show answer';

  @override
  String get rateAgain => 'Forgot';

  @override
  String get rateHard => 'Hard';

  @override
  String get rateGood => 'Good';

  @override
  String get rateEasy => 'Easy';

  @override
  String get searchWords => 'Search English or Bangla';

  @override
  String get notebook => 'My notebook';

  @override
  String get notebookEmpty =>
      'Mark a word as a favorite or add a note to see it here.';

  @override
  String get noWordsFound => 'No words found.';

  @override
  String get loadMore => 'Load more';

  @override
  String get favorite => 'Favorite';

  @override
  String synonyms(String words) {
    return 'Synonyms: $words';
  }

  @override
  String antonyms(String words) {
    return 'Antonyms: $words';
  }

  @override
  String get wordMastered => 'Mastered';

  @override
  String get wordInReview => 'In your review cards';

  @override
  String get addToReview => 'Add to review';

  @override
  String get myNote => 'My note';

  @override
  String get saveNote => 'Save note';

  @override
  String weekStudy(int minutes) {
    return 'Last 7 days: $minutes minutes';
  }

  @override
  String get statistics => 'Statistics';

  @override
  String statLessons(int done, int total) {
    return 'Lessons completed at this level: $done of $total';
  }

  @override
  String statWords(int inReview, int mastered) {
    return 'Words in review: $inReview, mastered: $mastered';
  }

  @override
  String get statNoReviews => 'No vocabulary reviews yet.';

  @override
  String statRetention(int percent, int reviews) {
    return 'Remembered in $percent% of $reviews reviews';
  }

  @override
  String statMistakes(int count) {
    return 'Open mistakes: $count';
  }

  @override
  String statSkill(String skill, int percent, int total) {
    return '$skill: $percent% correct ($total recent answers)';
  }

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String get badgeFirstLesson => 'First lesson completed';

  @override
  String get badgeFiveLessons => 'Five lessons completed';

  @override
  String get badgeStreak3 => 'Studied 3 days in a row';

  @override
  String get badgeStreak7 => 'Studied 7 days in a row';

  @override
  String get badgeWords10 => 'Reviewed 10 different words';

  @override
  String get badgeMistakes5 => 'Resolved 5 mistakes';

  @override
  String get goalsTitle => 'Learning goals';

  @override
  String get editGoals => 'Edit goals';

  @override
  String get privacyTitle => 'Privacy and data';

  @override
  String get privacyText =>
      'Your learning data is stored on this phone. FluentPath has no account or server. Android\'s device backup may copy app data to your Google account. Your phone\'s speech services follow their own privacy terms.';

  @override
  String get deleteHistory => 'Delete learning history';

  @override
  String get deleteHistoryMessage =>
      'Progress, answers, mistakes, review cards, speaking history, streaks and XP will be permanently deleted. Your profile is kept.';

  @override
  String get deleteProfile => 'Delete profile';

  @override
  String get deleteProfileMessage =>
      'Your profile and all learning data will be permanently deleted.';
}

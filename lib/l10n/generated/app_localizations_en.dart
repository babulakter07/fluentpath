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
  String get continueLearning => 'Continue learning';

  @override
  String get recommended => 'Recommended for you';

  @override
  String get wordOfTheDay => 'Word of the day';

  @override
  String recReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review $count words that are due',
      one: 'Review 1 word that is due',
    );
    return '$_temp0';
  }

  @override
  String recMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Practise your $count open mistakes',
      one: 'Practise your 1 open mistake',
    );
    return '$_temp0';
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
  String get addToReview => 'Add to my flashcards';

  @override
  String get myNote => 'My note';

  @override
  String get saveNote => 'Save note';

  @override
  String weekStudy(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'Last 7 days: $_temp0';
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
    String _temp0 = intl.Intl.pluralLogic(
      reviews,
      locale: localeName,
      other: '$reviews reviews',
      one: '1 review',
    );
    return 'Remembered in $percent% of $_temp0';
  }

  @override
  String statMistakes(int count) {
    return 'Open mistakes: $count';
  }

  @override
  String statSkill(String skill, int percent, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total recent answers',
      one: '1 recent answer',
    );
    return '$skill: $percent% correct ($_temp0)';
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
  String get statusDone => 'Completed';

  @override
  String get statusNotDone => 'Not completed';

  @override
  String get restoreFromBackup => 'Restore a backup';

  @override
  String get backupUnknownContent =>
      'This backup uses lessons that this version of the app does not have. Update the app, then try again. Nothing was changed.';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutTagline =>
      'Offline English lessons with Bangla explanations. Your learning data stays on your phone.';

  @override
  String get aboutDeveloper => 'Developer';

  @override
  String get aboutRole => 'Software Engineer';

  @override
  String get aboutContact => 'Feedback and support';

  @override
  String get aboutFeedback =>
      'Are you facing a problem, or do you have an idea to improve the app? Please feel free to email me. Your feedback is always welcome.';

  @override
  String get aboutEmail => 'Email';

  @override
  String get aboutTapToCopy => 'Tap the email address to copy it';

  @override
  String aboutVersion(String version, int build) {
    return 'Version $version (build $build)';
  }

  @override
  String aboutCopied(String label) {
    return '$label copied';
  }

  @override
  String searchOnline(String term) {
    return 'Search “$term” online';
  }

  @override
  String searchingOnline(String term) {
    return 'Searching online for “$term”…';
  }

  @override
  String get onlineResultTitle => 'Online result';

  @override
  String lookupOffline(String term) {
    return '“$term” is not in the app. Connect to the internet for a deeper search.';
  }

  @override
  String lookupNotFound(String term) {
    return 'No meaning was found online for “$term”. Check the spelling, or search more.';
  }

  @override
  String get lookupUnavailable =>
      'The online dictionary is not answering, or today\'s free limit is used up.';

  @override
  String get lookupTranslationOnly =>
      'Only a translation was found, with no dictionary entry. Check the spelling.';

  @override
  String get lookupSources =>
      'English: Free Dictionary API (Wiktionary, CC BY-SA). Translation: MyMemory, a machine translation that can be wrong.';

  @override
  String get searchMore => 'Search more on:';

  @override
  String get geminiCopied => 'Question copied. Paste it into Gemini.';

  @override
  String get linkFailed => 'Could not open the browser.';

  @override
  String get foundInOtherLevel =>
      'This word is in another level. Tap the selected level to clear the filter.';

  @override
  String get lookupPartial =>
      'Part of the search failed, so this result is incomplete.';

  @override
  String get clearChat => 'Clear chat';

  @override
  String get clearChatTitle => 'Clear this chat?';

  @override
  String get clearChatMessage =>
      'All messages on this screen will be removed. Your lessons and progress are not affected.';

  @override
  String get clearChatAction => 'Clear';

  @override
  String get videosTitle => 'Video lessons';

  @override
  String get videosEmptyTitle => 'No videos yet';

  @override
  String get videosEmptyMessage =>
      'No lessons have been added to the app yet. You can search YouTube for English lessons at your level. These results are chosen by YouTube and are not checked by this app.';

  @override
  String get videosNotice =>
      'Videos play from YouTube and need the internet. YouTube may show ads.';

  @override
  String get videoHelp =>
      'If the video does not appear, check your internet connection and reload. Some videos can only be watched on YouTube.';

  @override
  String get videoReload => 'Reload video';

  @override
  String get openInYouTube => 'Open in YouTube';

  @override
  String get openYouTube => 'Open YouTube';

  @override
  String get privacyTitle => 'Privacy and data';

  @override
  String get privacyText =>
      'Your learning data is stored on this phone. FluentPath has no account or server. When you search for a word that is not in the app, that word is sent to the Free Dictionary API and MyMemory translation services. If you open YouTube, Google, ChatGPT or Gemini, your search goes to that service. Your learning data is not sent. Android\'s automatic backup is turned off. A backup file that you save yourself is not encrypted, so keep it somewhere safe. A voice recording is temporary and is deleted when you leave the screen. Your phone\'s speech services may use the internet and follow their own privacy terms. A video lesson plays in YouTube\'s player. When you open one, YouTube receives information about your device and viewing, may use cookies and may show ads, under Google\'s privacy policy.';

  @override
  String get discardWritingTitle => 'Leave without saving?';

  @override
  String get discardWritingMessage =>
      'Your writing has not been saved. It will be lost.';

  @override
  String get discardWritingAction => 'Leave';

  @override
  String get keepWritingAction => 'Keep writing';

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

  @override
  String get readingTitle => 'Reading';

  @override
  String get readingIntro =>
      'Read the passage, tap any word to look it up, then answer the questions.';

  @override
  String get tapWordHint =>
      'Tap a word for its meaning. A word that is not in the app is searched online.';

  @override
  String get wordNotInDictionary =>
      'This word is not in the app\'s vocabulary.';

  @override
  String get answerQuestions => 'Answer questions';

  @override
  String get markAsRead => 'Mark as finished';

  @override
  String get showPassage => 'Show the passage';

  @override
  String get passageCompleted => 'You understood this passage.';

  @override
  String passageTryAgain(int percent) {
    return 'Score $percent% or more to complete it.';
  }

  @override
  String get transcript => 'Transcript';

  @override
  String get stopAudio => 'Stop audio';

  @override
  String get listeningLabTitle => 'Listening Lab';

  @override
  String get listeningLabIntro =>
      'Listen first without reading. Audio uses your phone\'s English voice.';

  @override
  String get listenFirst => 'Play the audio as many times as you need.';

  @override
  String recordingNumber(String level, int number) {
    return '$level · Recording $number';
  }

  @override
  String questionCount(int count) {
    return '$count questions';
  }

  @override
  String get dictationTitle => 'Dictation';

  @override
  String get writingTitle => 'Writing Studio';

  @override
  String get writingGoalTitle => 'Weekly writing goal';

  @override
  String writingGoalProgress(int words, int goal) {
    return '$words of $goal words this week. Tap to change.';
  }

  @override
  String wordsPerWeek(int count) {
    return '$count words a week';
  }

  @override
  String get freeWriting => 'Free writing';

  @override
  String get writingPromptsTitle => 'Writing tasks';

  @override
  String get writingHistoryTitle => 'My writing';

  @override
  String get deleteWritingTitle => 'Delete this writing?';

  @override
  String get deleteWritingMessage => 'This cannot be undone.';

  @override
  String minimumWords(int count) {
    return 'at least $count words';
  }

  @override
  String get kindSentence => 'Sentences';

  @override
  String get kindParagraph => 'Paragraph';

  @override
  String get kindStory => 'Story';

  @override
  String get kindEmail => 'Email';

  @override
  String get kindProfessional => 'Professional';

  @override
  String get yourWriting => 'Write in English';

  @override
  String wordsWritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String wordsOfMinimum(int count, int minimum) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0 (aim for $minimum)';
  }

  @override
  String get checkWriting => 'Check my writing';

  @override
  String get writingSaved => 'Your writing was saved.';

  @override
  String get selfCheck => 'Check it yourself';

  @override
  String get modelAnswer => 'Sample answer';

  @override
  String modelAnswerLocked(int count) {
    return 'Write at least $count words to see a sample answer.';
  }

  @override
  String get noIssuesFound => 'No common mistakes found';

  @override
  String issuesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count possible issues',
      one: '1 possible issue',
    );
    return '$_temp0';
  }

  @override
  String get checkerLimits =>
      'This basic offline check knows only some common mistakes. It can miss errors and can be wrong.';

  @override
  String suggestionLine(String original, String suggestion) {
    return '“$original” → “$suggestion”';
  }

  @override
  String get applySuggestions => 'Apply all suggestions';

  @override
  String get conversationTitle => 'Conversation Practice';

  @override
  String get careerTitle => 'Career English';

  @override
  String get scenarioIntro =>
      'These are scripted role-plays. The app does not judge what you mean: compare your reply with the sample answers.';

  @override
  String get aboveYourLevel => 'above your level';

  @override
  String get categoryDaily => 'Everyday';

  @override
  String get categorySelfIntroduction => 'Self-introduction';

  @override
  String get categoryHrInterview => 'Interview';

  @override
  String get categoryOffice => 'Office';

  @override
  String get categoryMeeting => 'Team meeting';

  @override
  String get categoryProject => 'Project explanation';

  @override
  String get categoryPresentation => 'Presentation';

  @override
  String get categoryClient => 'Client communication';

  @override
  String get yourReply => 'Your reply in English';

  @override
  String get speakYourReply => 'Speak your reply';

  @override
  String get compareReply => 'Compare with sample answers';

  @override
  String get sampleAnswers => 'Sample answers';

  @override
  String tryPhrases(String phrases) {
    return 'Useful phrases to try: $phrases';
  }

  @override
  String phrasesUsed(String phrases) {
    return 'You used useful phrases: $phrases';
  }

  @override
  String get scenarioDone =>
      'Practise it again until your replies come easily.';

  @override
  String get tutorBadge => 'Study helper (rules, not AI)';

  @override
  String get tutorExplanation =>
      'It checks common mistakes, looks up words, explains lesson grammar and asks practice questions. A word that is not in the lessons is searched online. It cannot chat freely or translate sentences.';

  @override
  String get toolCorrect => 'Correct';

  @override
  String get toolMeaning => 'Meaning';

  @override
  String get toolExamples => 'Examples';

  @override
  String get toolQuiz => 'Quiz me';

  @override
  String get hintCorrect => 'Type an English sentence';

  @override
  String get hintMeaning => 'One word, English or Bangla';

  @override
  String get hintGrammar => 'A topic, e.g. past simple';

  @override
  String get hintExamples => 'An English word';

  @override
  String get hintQuiz => 'Press send for a question';

  @override
  String get send => 'Send';

  @override
  String get recordYourself => 'Record yourself';

  @override
  String get stopRecording => 'Stop recording';

  @override
  String get playRecording => 'Play my recording';

  @override
  String get deleteRecording => 'Delete recording';

  @override
  String get recordingUnavailable =>
      'Recording is not available. Check the microphone permission.';

  @override
  String get levelTestTitle => 'Level test';

  @override
  String takeLevelTest(String level) {
    return 'Take the test to reach $level';
  }

  @override
  String levelTestIntro(int count, int percent) {
    return '$count questions from your whole level. Score $percent% to move up. Answers are not shown during the test.';
  }

  @override
  String get levelTestLocked =>
      'Complete every lesson in your level with a high average first.';

  @override
  String levelTestPassed(String level) {
    return 'Well done. You have moved up to $level.';
  }

  @override
  String levelTestFailed(int percent) {
    return 'You need $percent%. Review your mistakes and try again.';
  }

  @override
  String get weeklyTitle => 'Weekly assessment';

  @override
  String weeklyIntro(int count) {
    return '$count mixed questions from lessons you have completed.';
  }

  @override
  String get weeklyDone => 'Your missed questions are in the mistake notebook.';

  @override
  String weeklyGoalDays(int days, int goal) {
    return '$days of $goal study days this week';
  }

  @override
  String get startAssessment => 'Start';

  @override
  String challengesDone(int done, int total) {
    return '$done of $total parts done today';
  }

  @override
  String get challengeVocabulary => 'Vocabulary: review flashcards';

  @override
  String get challengeGrammar => 'Grammar and quiz: answer questions';

  @override
  String get challengeListening => 'Listening: dictation';

  @override
  String get challengeSpeaking => 'Speaking: say sentences aloud';

  @override
  String get challengeWriting => 'Writing: save a piece of writing';

  @override
  String get sectionReview => 'Review and test';

  @override
  String get sectionInput => 'Read and listen';

  @override
  String get sectionOutput => 'Speak and write';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersEnable => 'Daily study reminders';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderCategories => 'What to remind me about';

  @override
  String get reminderLesson => 'Daily lesson';

  @override
  String get reminderVocabulary => 'Vocabulary revision';

  @override
  String get reminderGoal => 'Learning goal';

  @override
  String get reminderStreak => 'Keep your streak';

  @override
  String get reminderLessonBody => 'A short lesson today keeps you moving.';

  @override
  String get reminderVocabularyBody =>
      'Review your words before you forget them.';

  @override
  String get reminderGoalBody => 'Have you reached today\'s study goal?';

  @override
  String get reminderChallengeBody => 'Today\'s challenge is waiting.';

  @override
  String get reminderStreakBody => 'Study today to keep your streak.';

  @override
  String get quietHours => 'Quiet hours';

  @override
  String get quietHoursEnable => 'No reminders during quiet hours';

  @override
  String get quietFrom => 'From';

  @override
  String get quietTo => 'Until';

  @override
  String get remindersNote =>
      'To save battery, Android may deliver reminders a little late. Each chosen reminder repeats daily, whether or not you have studied.';

  @override
  String get notificationsDenied =>
      'Notifications are not allowed. Turn them on in your phone\'s settings.';

  @override
  String get backupTitle => 'Backup and restore';

  @override
  String get backupExplanation =>
      'Save your profile and learning history to a file, and bring it back later or on another phone.';

  @override
  String get backupExport => 'Save a backup';

  @override
  String get backupImport => 'Restore from a backup';

  @override
  String get backupPrivacy =>
      'The backup file is not encrypted. It includes your name, answers and writing, so keep it somewhere safe. Voice recordings, reminders and display settings are not included.';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get backupFailed =>
      'The backup could not be completed. Your data has not changed.';

  @override
  String get backupNotABackup =>
      'This is not a FluentPath backup file. Your data has not changed.';

  @override
  String get backupTooNew =>
      'This backup was made by a newer version of the app. Update the app first.';

  @override
  String get backupDamaged =>
      'This backup is damaged and was not restored. Your data has not changed.';

  @override
  String get restoreConfirmTitle => 'Replace your current data?';

  @override
  String restoreConfirmMessage(
    String names,
    String date,
    int lessons,
    int words,
  ) {
    return 'Backup of $names from $date. Completed lessons: $lessons. Words in review: $words. All data now in the app will be replaced. This cannot be undone.';
  }

  @override
  String get restoreAction => 'Replace and restore';

  @override
  String get restoreDone => 'Your backup was restored.';

  @override
  String lessonsCompletedOf(int done, int total) {
    return '$done of $total lessons completed';
  }

  @override
  String get newsTitle => 'News reading';

  @override
  String get newsIntro =>
      'Read real news in English. Tap any word to see its Bangla meaning and how to use it in a sentence.';

  @override
  String get newsNotice =>
      'News is loaded from each publisher\'s own website and needs the internet. The articles belong to their publishers.';

  @override
  String get newsBangladesh => 'Bangladesh';

  @override
  String get newsInternational => 'International';

  @override
  String get newsOffline => 'No internet connection. Connect and try again.';

  @override
  String newsLoadFailed(String source) {
    return '$source did not answer. Try again, or choose another source.';
  }

  @override
  String get newsRefresh => 'Refresh';

  @override
  String get newsOpenOriginal => 'Open the original article';

  @override
  String get newsShortText =>
      'Only the short text from the news feed could be loaded. Open the original for the whole story.';

  @override
  String get newsTapHint => 'Tap a word to see its Bangla meaning.';

  @override
  String newsFrom(String source) {
    return 'From $source';
  }

  @override
  String get usageTitle => 'How to use it in a sentence';

  @override
  String get usageSourceNote => 'Example sentences: Tatoeba (CC BY 2.0 FR).';

  @override
  String get sentenceInArticle => 'The sentence in this article';

  @override
  String get translateSentence => 'Show Bangla translation';

  @override
  String get sentenceTranslationNote =>
      'Machine translation, so it can be wrong.';

  @override
  String get sentenceTranslationFailed =>
      'The translation is not available now. Try again later.';

  @override
  String get moreOnline => 'More meanings and examples online';

  @override
  String get actionClose => 'Close';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your Journey to English Fluency.'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get navPractice;

  /// No description provided for @navAiTutor.
  ///
  /// In en, this message translates to:
  /// **'AI Tutor'**
  String get navAiTutor;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to FluentPath'**
  String get homeWelcomeTitle;

  /// No description provided for @aiTutorEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The tutor is not available yet'**
  String get aiTutorEmptyTitle;

  /// No description provided for @aiTutorEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No tutor or AI service is connected in this version.'**
  String get aiTutorEmptyMessage;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Use system setting'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsExplanationLanguage.
  ///
  /// In en, this message translates to:
  /// **'Explanation language'**
  String get settingsExplanationLanguage;

  /// No description provided for @settingsExplanationLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Used for explanations and app guidance. You are always learning English.'**
  String get settingsExplanationLanguageHint;

  /// No description provided for @settingsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Your setting could not be saved. Please try again.'**
  String get settingsSaveError;

  /// No description provided for @startupLoading.
  ///
  /// In en, this message translates to:
  /// **'Preparing your learning space'**
  String get startupLoading;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'FluentPath could not start'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'The local learning data could not be prepared. Your data has not been deleted.'**
  String get startupErrorMessage;

  /// No description provided for @pageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFoundTitle;

  /// No description provided for @pageNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This screen does not exist.'**
  String get pageNotFoundMessage;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get actionGoHome;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get actionCheck;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @loadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'This could not be loaded. Please try again.'**
  String get loadErrorMessage;

  /// No description provided for @progressSaveError.
  ///
  /// In en, this message translates to:
  /// **'Your progress could not be saved.'**
  String get progressSaveError;

  /// No description provided for @speak.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get speak;

  /// No description provided for @speakSlowly.
  ///
  /// In en, this message translates to:
  /// **'Listen slowly'**
  String get speakSlowly;

  /// No description provided for @speechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'English text-to-speech is not available. Check your phone\'s text-to-speech settings and install an English voice.'**
  String get speechUnavailable;

  /// No description provided for @quizProgress.
  ///
  /// In en, this message translates to:
  /// **'Quiz progress'**
  String get quizProgress;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionOf(int current, int total);

  /// No description provided for @yourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get yourAnswer;

  /// No description provided for @answerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get answerCorrect;

  /// No description provided for @answerIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Answer: {answer}'**
  String answerIncorrect(String answer);

  /// No description provided for @onboardingIntro.
  ///
  /// In en, this message translates to:
  /// **'Short lessons, practice and review that work offline. Let us set up your learning plan.'**
  String get onboardingIntro;

  /// No description provided for @onboardingGoals.
  ///
  /// In en, this message translates to:
  /// **'Why are you learning English?'**
  String get onboardingGoals;

  /// No description provided for @onboardingTime.
  ///
  /// In en, this message translates to:
  /// **'How long will you study each day?'**
  String get onboardingTime;

  /// No description provided for @onboardingName.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get onboardingName;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @onboardingLevel.
  ///
  /// In en, this message translates to:
  /// **'Find your starting level'**
  String get onboardingLevel;

  /// No description provided for @placementIntro.
  ///
  /// In en, this message translates to:
  /// **'Answer a few grammar and vocabulary questions. The test stops when the questions become too hard.'**
  String get placementIntro;

  /// No description provided for @placementStart.
  ///
  /// In en, this message translates to:
  /// **'Take the placement test'**
  String get placementStart;

  /// No description provided for @placementSkip.
  ///
  /// In en, this message translates to:
  /// **'I am a complete beginner'**
  String get placementSkip;

  /// No description provided for @placementHint.
  ///
  /// In en, this message translates to:
  /// **'Do not guess if you can avoid it. Answers are not shown.'**
  String get placementHint;

  /// No description provided for @placementResult.
  ///
  /// In en, this message translates to:
  /// **'Your starting level: {level}'**
  String placementResult(String level);

  /// No description provided for @placementDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is a short estimate of your grammar and vocabulary. It is not an official CEFR result.'**
  String get placementDisclaimer;

  /// No description provided for @startLearning.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get startLearning;

  /// No description provided for @goalEveryday.
  ///
  /// In en, this message translates to:
  /// **'Everyday conversation'**
  String get goalEveryday;

  /// No description provided for @goalStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get goalStudy;

  /// No description provided for @goalJob.
  ///
  /// In en, this message translates to:
  /// **'Finding a job'**
  String get goalJob;

  /// No description provided for @goalTech.
  ///
  /// In en, this message translates to:
  /// **'Software and IT career'**
  String get goalTech;

  /// No description provided for @goalWork.
  ///
  /// In en, this message translates to:
  /// **'Workplace communication'**
  String get goalWork;

  /// No description provided for @goalSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking confidence'**
  String get goalSpeaking;

  /// No description provided for @minutesValue.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesValue(int count);

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// No description provided for @currentLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String currentLevel(String level);

  /// No description provided for @todayGoal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal'**
  String get todayGoal;

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {target} minutes'**
  String goalProgress(int done, int target);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String streakDays(int count);

  /// No description provided for @levelReady.
  ///
  /// In en, this message translates to:
  /// **'You have shown strong results in every {level} lesson.'**
  String levelReady(String level);

  /// No description provided for @levelUp.
  ///
  /// In en, this message translates to:
  /// **'Move to {level}'**
  String levelUp(String level);

  /// No description provided for @continueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get continueLearning;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get recommended;

  /// No description provided for @wordOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Word of the day'**
  String get wordOfTheDay;

  /// No description provided for @recReview.
  ///
  /// In en, this message translates to:
  /// **'Review {count} words that are due'**
  String recReview(int count);

  /// No description provided for @recMistakes.
  ///
  /// In en, this message translates to:
  /// **'Practise your {count} open mistakes'**
  String recMistakes(int count);

  /// No description provided for @recRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again to raise your score: {lesson}'**
  String recRetry(String lesson);

  /// No description provided for @recWeakSkill.
  ///
  /// In en, this message translates to:
  /// **'Practise {skill}: your recent answers show it needs work'**
  String recWeakSkill(String skill);

  /// No description provided for @recListening.
  ///
  /// In en, this message translates to:
  /// **'Practise listening'**
  String get recListening;

  /// No description provided for @skillVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get skillVocabulary;

  /// No description provided for @skillGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar'**
  String get skillGrammar;

  /// No description provided for @skillReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get skillReading;

  /// No description provided for @skillWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing'**
  String get skillWriting;

  /// No description provided for @skillListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get skillListening;

  /// No description provided for @skillSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking'**
  String get skillSpeaking;

  /// No description provided for @tabLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get tabLessons;

  /// No description provided for @levelLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked until you reach this level.'**
  String get levelLocked;

  /// No description provided for @openLesson.
  ///
  /// In en, this message translates to:
  /// **'Open lesson'**
  String get openLesson;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get statusNotStarted;

  /// No description provided for @objective.
  ///
  /// In en, this message translates to:
  /// **'What you will learn'**
  String get objective;

  /// No description provided for @commonMistake.
  ///
  /// In en, this message translates to:
  /// **'Common mistake'**
  String get commonMistake;

  /// No description provided for @startPractice.
  ///
  /// In en, this message translates to:
  /// **'Start practice'**
  String get startPractice;

  /// No description provided for @practiceHeading.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceHeading;

  /// No description provided for @assessmentHeading.
  ///
  /// In en, this message translates to:
  /// **'Assessment: score {percent}% to complete the lesson'**
  String assessmentHeading(int percent);

  /// No description provided for @scoreResult.
  ///
  /// In en, this message translates to:
  /// **'Score: {percent}%'**
  String scoreResult(int percent);

  /// No description provided for @lessonPassed.
  ///
  /// In en, this message translates to:
  /// **'Lesson completed. Its words are in your review cards.'**
  String get lessonPassed;

  /// No description provided for @lessonNotPassed.
  ///
  /// In en, this message translates to:
  /// **'You need {percent}% to complete this lesson. Review it and try again.'**
  String lessonNotPassed(int percent);

  /// No description provided for @dailyChallenge.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge'**
  String get dailyChallenge;

  /// No description provided for @flashcardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary flashcards'**
  String get flashcardsTitle;

  /// No description provided for @practiceQuiz.
  ///
  /// In en, this message translates to:
  /// **'Revision quiz'**
  String get practiceQuiz;

  /// No description provided for @mistakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Mistake notebook'**
  String get mistakesTitle;

  /// No description provided for @quizEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to practise yet'**
  String get quizEmptyTitle;

  /// No description provided for @quizEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete a lesson first. Mistakes appear here when you answer a question wrongly.'**
  String get quizEmptyMessage;

  /// No description provided for @quizDone.
  ///
  /// In en, this message translates to:
  /// **'Well done for practising.'**
  String get quizDone;

  /// No description provided for @sessionDone.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get sessionDone;

  /// No description provided for @listeningTitle.
  ///
  /// In en, this message translates to:
  /// **'Listening: dictation'**
  String get listeningTitle;

  /// No description provided for @listeningHint.
  ///
  /// In en, this message translates to:
  /// **'Play the sentence, then type what you hear.'**
  String get listeningHint;

  /// No description provided for @typeWhatYouHear.
  ///
  /// In en, this message translates to:
  /// **'Type what you hear'**
  String get typeWhatYouHear;

  /// No description provided for @wordsMatched.
  ///
  /// In en, this message translates to:
  /// **'{matched} of {expected} words matched'**
  String wordsMatched(int matched, int expected);

  /// No description provided for @wordMissing.
  ///
  /// In en, this message translates to:
  /// **'missing'**
  String get wordMissing;

  /// No description provided for @wordExtra.
  ///
  /// In en, this message translates to:
  /// **'extra'**
  String get wordExtra;

  /// No description provided for @comparisonLegend.
  ///
  /// In en, this message translates to:
  /// **'Underlined words are missing. Crossed-out words are extra.'**
  String get comparisonLegend;

  /// No description provided for @speakingTitle.
  ///
  /// In en, this message translates to:
  /// **'Speaking practice'**
  String get speakingTitle;

  /// No description provided for @shadowingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shadowing'**
  String get shadowingTitle;

  /// No description provided for @speakingHint.
  ///
  /// In en, this message translates to:
  /// **'Read the sentence aloud.'**
  String get speakingHint;

  /// No description provided for @shadowingHint.
  ///
  /// In en, this message translates to:
  /// **'Listen, play it again if you like, then repeat it.'**
  String get shadowingHint;

  /// No description provided for @startSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Start speaking'**
  String get startSpeaking;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopListening;

  /// No description provided for @youSaid.
  ///
  /// In en, this message translates to:
  /// **'Recognized: {text}'**
  String youSaid(String text);

  /// No description provided for @nextSentence.
  ///
  /// In en, this message translates to:
  /// **'Next sentence'**
  String get nextSentence;

  /// No description provided for @recognitionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is not available. Allow microphone access and check that your phone has a speech recognition service.'**
  String get recognitionUnavailable;

  /// No description provided for @recognitionNotice.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s speech service turns speech into text and may use the internet. This compares words only. It does not score pronunciation. The app does not save audio.'**
  String get recognitionNotice;

  /// No description provided for @noCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'No cards are due'**
  String get noCardsTitle;

  /// No description provided for @noCardsMessage.
  ///
  /// In en, this message translates to:
  /// **'Start a lesson or add words from Vocabulary. Come back when they are due.'**
  String get noCardsMessage;

  /// No description provided for @recallHint.
  ///
  /// In en, this message translates to:
  /// **'Try to remember the meaning first.'**
  String get recallHint;

  /// No description provided for @showAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get showAnswer;

  /// No description provided for @rateAgain.
  ///
  /// In en, this message translates to:
  /// **'Forgot'**
  String get rateAgain;

  /// No description provided for @rateHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get rateHard;

  /// No description provided for @rateGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get rateGood;

  /// No description provided for @rateEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get rateEasy;

  /// No description provided for @searchWords.
  ///
  /// In en, this message translates to:
  /// **'Search English or Bangla'**
  String get searchWords;

  /// No description provided for @notebook.
  ///
  /// In en, this message translates to:
  /// **'My notebook'**
  String get notebook;

  /// No description provided for @notebookEmpty.
  ///
  /// In en, this message translates to:
  /// **'Mark a word as a favorite or add a note to see it here.'**
  String get notebookEmpty;

  /// No description provided for @noWordsFound.
  ///
  /// In en, this message translates to:
  /// **'No words found.'**
  String get noWordsFound;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @synonyms.
  ///
  /// In en, this message translates to:
  /// **'Synonyms: {words}'**
  String synonyms(String words);

  /// No description provided for @antonyms.
  ///
  /// In en, this message translates to:
  /// **'Antonyms: {words}'**
  String antonyms(String words);

  /// No description provided for @wordMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get wordMastered;

  /// No description provided for @wordInReview.
  ///
  /// In en, this message translates to:
  /// **'In your review cards'**
  String get wordInReview;

  /// No description provided for @addToReview.
  ///
  /// In en, this message translates to:
  /// **'Add to review'**
  String get addToReview;

  /// No description provided for @myNote.
  ///
  /// In en, this message translates to:
  /// **'My note'**
  String get myNote;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveNote;

  /// No description provided for @weekStudy.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days: {minutes} minutes'**
  String weekStudy(int minutes);

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @statLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons completed at this level: {done} of {total}'**
  String statLessons(int done, int total);

  /// No description provided for @statWords.
  ///
  /// In en, this message translates to:
  /// **'Words in review: {inReview}, mastered: {mastered}'**
  String statWords(int inReview, int mastered);

  /// No description provided for @statNoReviews.
  ///
  /// In en, this message translates to:
  /// **'No vocabulary reviews yet.'**
  String get statNoReviews;

  /// No description provided for @statRetention.
  ///
  /// In en, this message translates to:
  /// **'Remembered in {percent}% of {reviews} reviews'**
  String statRetention(int percent, int reviews);

  /// No description provided for @statMistakes.
  ///
  /// In en, this message translates to:
  /// **'Open mistakes: {count}'**
  String statMistakes(int count);

  /// No description provided for @statSkill.
  ///
  /// In en, this message translates to:
  /// **'{skill}: {percent}% correct ({total} recent answers)'**
  String statSkill(String skill, int percent, int total);

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @badgeFirstLesson.
  ///
  /// In en, this message translates to:
  /// **'First lesson completed'**
  String get badgeFirstLesson;

  /// No description provided for @badgeFiveLessons.
  ///
  /// In en, this message translates to:
  /// **'Five lessons completed'**
  String get badgeFiveLessons;

  /// No description provided for @badgeStreak3.
  ///
  /// In en, this message translates to:
  /// **'Studied 3 days in a row'**
  String get badgeStreak3;

  /// No description provided for @badgeStreak7.
  ///
  /// In en, this message translates to:
  /// **'Studied 7 days in a row'**
  String get badgeStreak7;

  /// No description provided for @badgeWords10.
  ///
  /// In en, this message translates to:
  /// **'Reviewed 10 different words'**
  String get badgeWords10;

  /// No description provided for @badgeMistakes5.
  ///
  /// In en, this message translates to:
  /// **'Resolved 5 mistakes'**
  String get badgeMistakes5;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning goals'**
  String get goalsTitle;

  /// No description provided for @editGoals.
  ///
  /// In en, this message translates to:
  /// **'Edit goals'**
  String get editGoals;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get privacyTitle;

  /// No description provided for @privacyText.
  ///
  /// In en, this message translates to:
  /// **'Your learning data is stored on this phone. FluentPath has no account or server. Android\'s device backup may copy app data to your Google account. Your phone\'s speech services follow their own privacy terms.'**
  String get privacyText;

  /// No description provided for @deleteHistory.
  ///
  /// In en, this message translates to:
  /// **'Delete learning history'**
  String get deleteHistory;

  /// No description provided for @deleteHistoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Progress, answers, mistakes, review cards, speaking history, streaks and XP will be permanently deleted. Your profile is kept.'**
  String get deleteHistoryMessage;

  /// No description provided for @deleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get deleteProfile;

  /// No description provided for @deleteProfileMessage.
  ///
  /// In en, this message translates to:
  /// **'Your profile and all learning data will be permanently deleted.'**
  String get deleteProfileMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

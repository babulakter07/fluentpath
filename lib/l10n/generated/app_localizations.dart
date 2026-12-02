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
  /// **'{count, plural, =1{Review 1 word that is due} other{Review {count} words that are due}}'**
  String recReview(int count);

  /// No description provided for @recMistakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Practise your 1 open mistake} other{Practise your {count} open mistakes}}'**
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
  /// **'Add to my flashcards'**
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
  /// **'Last 7 days: {minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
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
  /// **'Remembered in {percent}% of {reviews, plural, =1{1 review} other{{reviews} reviews}}'**
  String statRetention(int percent, int reviews);

  /// No description provided for @statMistakes.
  ///
  /// In en, this message translates to:
  /// **'Open mistakes: {count}'**
  String statMistakes(int count);

  /// No description provided for @statSkill.
  ///
  /// In en, this message translates to:
  /// **'{skill}: {percent}% correct ({total, plural, =1{1 recent answer} other{{total} recent answers}})'**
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

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusDone;

  /// No description provided for @statusNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get statusNotDone;

  /// No description provided for @restoreFromBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get restoreFromBackup;

  /// No description provided for @backupUnknownContent.
  ///
  /// In en, this message translates to:
  /// **'This backup uses lessons that this version of the app does not have. Update the app, then try again. Nothing was changed.'**
  String get backupUnknownContent;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Offline English lessons with Bangla explanations. Your learning data stays on your phone.'**
  String get aboutTagline;

  /// No description provided for @aboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get aboutDeveloper;

  /// No description provided for @aboutRole.
  ///
  /// In en, this message translates to:
  /// **'Software Engineer'**
  String get aboutRole;

  /// No description provided for @aboutContact.
  ///
  /// In en, this message translates to:
  /// **'Feedback and support'**
  String get aboutContact;

  /// No description provided for @aboutFeedback.
  ///
  /// In en, this message translates to:
  /// **'Are you facing a problem, or do you have an idea to improve the app? Please feel free to email me. Your feedback is always welcome.'**
  String get aboutFeedback;

  /// No description provided for @aboutEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get aboutEmail;

  /// No description provided for @aboutTapToCopy.
  ///
  /// In en, this message translates to:
  /// **'Tap the email address to copy it'**
  String get aboutTapToCopy;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} (build {build})'**
  String aboutVersion(String version, int build);

  /// No description provided for @aboutCopied.
  ///
  /// In en, this message translates to:
  /// **'{label} copied'**
  String aboutCopied(String label);

  /// No description provided for @searchOnline.
  ///
  /// In en, this message translates to:
  /// **'Search “{term}” online'**
  String searchOnline(String term);

  /// No description provided for @searchingOnline.
  ///
  /// In en, this message translates to:
  /// **'Searching online for “{term}”…'**
  String searchingOnline(String term);

  /// No description provided for @onlineResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Online result'**
  String get onlineResultTitle;

  /// No description provided for @lookupOffline.
  ///
  /// In en, this message translates to:
  /// **'“{term}” is not in the app. Connect to the internet for a deeper search.'**
  String lookupOffline(String term);

  /// No description provided for @lookupNotFound.
  ///
  /// In en, this message translates to:
  /// **'No meaning was found online for “{term}”. Check the spelling, or search more.'**
  String lookupNotFound(String term);

  /// No description provided for @lookupUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The online dictionary is not answering, or today\'s free limit is used up.'**
  String get lookupUnavailable;

  /// No description provided for @lookupTranslationOnly.
  ///
  /// In en, this message translates to:
  /// **'Only a translation was found, with no dictionary entry. Check the spelling.'**
  String get lookupTranslationOnly;

  /// No description provided for @lookupSources.
  ///
  /// In en, this message translates to:
  /// **'English: Free Dictionary API (Wiktionary, CC BY-SA). Translation: MyMemory, a machine translation that can be wrong.'**
  String get lookupSources;

  /// No description provided for @searchMore.
  ///
  /// In en, this message translates to:
  /// **'Search more on:'**
  String get searchMore;

  /// No description provided for @geminiCopied.
  ///
  /// In en, this message translates to:
  /// **'Question copied. Paste it into Gemini.'**
  String get geminiCopied;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the browser.'**
  String get linkFailed;

  /// No description provided for @foundInOtherLevel.
  ///
  /// In en, this message translates to:
  /// **'This word is in another level. Tap the selected level to clear the filter.'**
  String get foundInOtherLevel;

  /// No description provided for @lookupPartial.
  ///
  /// In en, this message translates to:
  /// **'Part of the search failed, so this result is incomplete.'**
  String get lookupPartial;

  /// No description provided for @clearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get clearChat;

  /// No description provided for @clearChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear this chat?'**
  String get clearChatTitle;

  /// No description provided for @clearChatMessage.
  ///
  /// In en, this message translates to:
  /// **'All messages on this screen will be removed. Your lessons and progress are not affected.'**
  String get clearChatMessage;

  /// No description provided for @clearChatAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearChatAction;

  /// No description provided for @videosTitle.
  ///
  /// In en, this message translates to:
  /// **'Video lessons'**
  String get videosTitle;

  /// No description provided for @videosEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No videos yet'**
  String get videosEmptyTitle;

  /// No description provided for @videosEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No lessons have been added to the app yet. You can search YouTube for English lessons at your level. These results are chosen by YouTube and are not checked by this app.'**
  String get videosEmptyMessage;

  /// No description provided for @videosNotice.
  ///
  /// In en, this message translates to:
  /// **'Videos play from YouTube and need the internet. YouTube may show ads.'**
  String get videosNotice;

  /// No description provided for @videoHelp.
  ///
  /// In en, this message translates to:
  /// **'If the video does not appear, check your internet connection and reload. Some videos can only be watched on YouTube.'**
  String get videoHelp;

  /// No description provided for @videoReload.
  ///
  /// In en, this message translates to:
  /// **'Reload video'**
  String get videoReload;

  /// No description provided for @openInYouTube.
  ///
  /// In en, this message translates to:
  /// **'Open in YouTube'**
  String get openInYouTube;

  /// No description provided for @openYouTube.
  ///
  /// In en, this message translates to:
  /// **'Open YouTube'**
  String get openYouTube;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get privacyTitle;

  /// No description provided for @privacyText.
  ///
  /// In en, this message translates to:
  /// **'Your learning data is stored on this phone. FluentPath has no account or server. When you search for a word that is not in the app, that word is sent to the Free Dictionary API and MyMemory translation services. If you open YouTube, Google, ChatGPT or Gemini, your search goes to that service. Your learning data is not sent. Android\'s automatic backup is turned off. A backup file that you save yourself is not encrypted, so keep it somewhere safe. A voice recording is temporary and is deleted when you leave the screen. Your phone\'s speech services may use the internet and follow their own privacy terms. A video lesson plays in YouTube\'s player. When you open one, YouTube receives information about your device and viewing, may use cookies and may show ads, under Google\'s privacy policy.'**
  String get privacyText;

  /// No description provided for @discardWritingTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get discardWritingTitle;

  /// No description provided for @discardWritingMessage.
  ///
  /// In en, this message translates to:
  /// **'Your writing has not been saved. It will be lost.'**
  String get discardWritingMessage;

  /// No description provided for @discardWritingAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get discardWritingAction;

  /// No description provided for @keepWritingAction.
  ///
  /// In en, this message translates to:
  /// **'Keep writing'**
  String get keepWritingAction;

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

  /// No description provided for @readingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get readingTitle;

  /// No description provided for @readingIntro.
  ///
  /// In en, this message translates to:
  /// **'Read the passage, tap any word to look it up, then answer the questions.'**
  String get readingIntro;

  /// No description provided for @tapWordHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a word for its meaning. A word that is not in the app is searched online.'**
  String get tapWordHint;

  /// No description provided for @wordNotInDictionary.
  ///
  /// In en, this message translates to:
  /// **'This word is not in the app\'s vocabulary.'**
  String get wordNotInDictionary;

  /// No description provided for @answerQuestions.
  ///
  /// In en, this message translates to:
  /// **'Answer questions'**
  String get answerQuestions;

  /// No description provided for @markAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as finished'**
  String get markAsRead;

  /// No description provided for @showPassage.
  ///
  /// In en, this message translates to:
  /// **'Show the passage'**
  String get showPassage;

  /// No description provided for @passageCompleted.
  ///
  /// In en, this message translates to:
  /// **'You understood this passage.'**
  String get passageCompleted;

  /// No description provided for @passageTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Score {percent}% or more to complete it.'**
  String passageTryAgain(int percent);

  /// No description provided for @transcript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get transcript;

  /// No description provided for @stopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop audio'**
  String get stopAudio;

  /// No description provided for @listeningLabTitle.
  ///
  /// In en, this message translates to:
  /// **'Listening Lab'**
  String get listeningLabTitle;

  /// No description provided for @listeningLabIntro.
  ///
  /// In en, this message translates to:
  /// **'Listen first without reading. Audio uses your phone\'s English voice.'**
  String get listeningLabIntro;

  /// No description provided for @listenFirst.
  ///
  /// In en, this message translates to:
  /// **'Play the audio as many times as you need.'**
  String get listenFirst;

  /// No description provided for @recordingNumber.
  ///
  /// In en, this message translates to:
  /// **'{level} · Recording {number}'**
  String recordingNumber(String level, int number);

  /// No description provided for @questionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String questionCount(int count);

  /// No description provided for @dictationTitle.
  ///
  /// In en, this message translates to:
  /// **'Dictation'**
  String get dictationTitle;

  /// No description provided for @writingTitle.
  ///
  /// In en, this message translates to:
  /// **'Writing Studio'**
  String get writingTitle;

  /// No description provided for @writingGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly writing goal'**
  String get writingGoalTitle;

  /// No description provided for @writingGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{words} of {goal} words this week. Tap to change.'**
  String writingGoalProgress(int words, int goal);

  /// No description provided for @wordsPerWeek.
  ///
  /// In en, this message translates to:
  /// **'{count} words a week'**
  String wordsPerWeek(int count);

  /// No description provided for @freeWriting.
  ///
  /// In en, this message translates to:
  /// **'Free writing'**
  String get freeWriting;

  /// No description provided for @writingPromptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Writing tasks'**
  String get writingPromptsTitle;

  /// No description provided for @writingHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'My writing'**
  String get writingHistoryTitle;

  /// No description provided for @deleteWritingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this writing?'**
  String get deleteWritingTitle;

  /// No description provided for @deleteWritingMessage.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteWritingMessage;

  /// No description provided for @minimumWords.
  ///
  /// In en, this message translates to:
  /// **'at least {count} words'**
  String minimumWords(int count);

  /// No description provided for @kindSentence.
  ///
  /// In en, this message translates to:
  /// **'Sentences'**
  String get kindSentence;

  /// No description provided for @kindParagraph.
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get kindParagraph;

  /// No description provided for @kindStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get kindStory;

  /// No description provided for @kindEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get kindEmail;

  /// No description provided for @kindProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get kindProfessional;

  /// No description provided for @yourWriting.
  ///
  /// In en, this message translates to:
  /// **'Write in English'**
  String get yourWriting;

  /// No description provided for @wordsWritten.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String wordsWritten(int count);

  /// No description provided for @wordsOfMinimum.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}} (aim for {minimum})'**
  String wordsOfMinimum(int count, int minimum);

  /// No description provided for @checkWriting.
  ///
  /// In en, this message translates to:
  /// **'Check my writing'**
  String get checkWriting;

  /// No description provided for @writingSaved.
  ///
  /// In en, this message translates to:
  /// **'Your writing was saved.'**
  String get writingSaved;

  /// No description provided for @selfCheck.
  ///
  /// In en, this message translates to:
  /// **'Check it yourself'**
  String get selfCheck;

  /// No description provided for @modelAnswer.
  ///
  /// In en, this message translates to:
  /// **'Sample answer'**
  String get modelAnswer;

  /// No description provided for @modelAnswerLocked.
  ///
  /// In en, this message translates to:
  /// **'Write at least {count} words to see a sample answer.'**
  String modelAnswerLocked(int count);

  /// No description provided for @noIssuesFound.
  ///
  /// In en, this message translates to:
  /// **'No common mistakes found'**
  String get noIssuesFound;

  /// No description provided for @issuesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 possible issue} other{{count} possible issues}}'**
  String issuesFound(int count);

  /// No description provided for @checkerLimits.
  ///
  /// In en, this message translates to:
  /// **'This basic offline check knows only some common mistakes. It can miss errors and can be wrong.'**
  String get checkerLimits;

  /// No description provided for @suggestionLine.
  ///
  /// In en, this message translates to:
  /// **'“{original}” → “{suggestion}”'**
  String suggestionLine(String original, String suggestion);

  /// No description provided for @applySuggestions.
  ///
  /// In en, this message translates to:
  /// **'Apply all suggestions'**
  String get applySuggestions;

  /// No description provided for @conversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation Practice'**
  String get conversationTitle;

  /// No description provided for @careerTitle.
  ///
  /// In en, this message translates to:
  /// **'Career English'**
  String get careerTitle;

  /// No description provided for @scenarioIntro.
  ///
  /// In en, this message translates to:
  /// **'These are scripted role-plays. The app does not judge what you mean: compare your reply with the sample answers.'**
  String get scenarioIntro;

  /// No description provided for @aboveYourLevel.
  ///
  /// In en, this message translates to:
  /// **'above your level'**
  String get aboveYourLevel;

  /// No description provided for @categoryDaily.
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get categoryDaily;

  /// No description provided for @categorySelfIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Self-introduction'**
  String get categorySelfIntroduction;

  /// No description provided for @categoryHrInterview.
  ///
  /// In en, this message translates to:
  /// **'Interview'**
  String get categoryHrInterview;

  /// No description provided for @categoryOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get categoryOffice;

  /// No description provided for @categoryMeeting.
  ///
  /// In en, this message translates to:
  /// **'Team meeting'**
  String get categoryMeeting;

  /// No description provided for @categoryProject.
  ///
  /// In en, this message translates to:
  /// **'Project explanation'**
  String get categoryProject;

  /// No description provided for @categoryPresentation.
  ///
  /// In en, this message translates to:
  /// **'Presentation'**
  String get categoryPresentation;

  /// No description provided for @categoryClient.
  ///
  /// In en, this message translates to:
  /// **'Client communication'**
  String get categoryClient;

  /// No description provided for @yourReply.
  ///
  /// In en, this message translates to:
  /// **'Your reply in English'**
  String get yourReply;

  /// No description provided for @speakYourReply.
  ///
  /// In en, this message translates to:
  /// **'Speak your reply'**
  String get speakYourReply;

  /// No description provided for @compareReply.
  ///
  /// In en, this message translates to:
  /// **'Compare with sample answers'**
  String get compareReply;

  /// No description provided for @sampleAnswers.
  ///
  /// In en, this message translates to:
  /// **'Sample answers'**
  String get sampleAnswers;

  /// No description provided for @tryPhrases.
  ///
  /// In en, this message translates to:
  /// **'Useful phrases to try: {phrases}'**
  String tryPhrases(String phrases);

  /// No description provided for @phrasesUsed.
  ///
  /// In en, this message translates to:
  /// **'You used useful phrases: {phrases}'**
  String phrasesUsed(String phrases);

  /// No description provided for @scenarioDone.
  ///
  /// In en, this message translates to:
  /// **'Practise it again until your replies come easily.'**
  String get scenarioDone;

  /// No description provided for @tutorBadge.
  ///
  /// In en, this message translates to:
  /// **'Study helper (rules, not AI)'**
  String get tutorBadge;

  /// No description provided for @tutorExplanation.
  ///
  /// In en, this message translates to:
  /// **'It checks common mistakes, looks up words, explains lesson grammar and asks practice questions. A word that is not in the lessons is searched online. It cannot chat freely or translate sentences.'**
  String get tutorExplanation;

  /// No description provided for @toolCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get toolCorrect;

  /// No description provided for @toolMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get toolMeaning;

  /// No description provided for @toolExamples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get toolExamples;

  /// No description provided for @toolQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz me'**
  String get toolQuiz;

  /// No description provided for @hintCorrect.
  ///
  /// In en, this message translates to:
  /// **'Type an English sentence'**
  String get hintCorrect;

  /// No description provided for @hintMeaning.
  ///
  /// In en, this message translates to:
  /// **'One word, English or Bangla'**
  String get hintMeaning;

  /// No description provided for @hintGrammar.
  ///
  /// In en, this message translates to:
  /// **'A topic, e.g. past simple'**
  String get hintGrammar;

  /// No description provided for @hintExamples.
  ///
  /// In en, this message translates to:
  /// **'An English word'**
  String get hintExamples;

  /// No description provided for @hintQuiz.
  ///
  /// In en, this message translates to:
  /// **'Press send for a question'**
  String get hintQuiz;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @recordYourself.
  ///
  /// In en, this message translates to:
  /// **'Record yourself'**
  String get recordYourself;

  /// No description provided for @stopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get stopRecording;

  /// No description provided for @playRecording.
  ///
  /// In en, this message translates to:
  /// **'Play my recording'**
  String get playRecording;

  /// No description provided for @deleteRecording.
  ///
  /// In en, this message translates to:
  /// **'Delete recording'**
  String get deleteRecording;

  /// No description provided for @recordingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Recording is not available. Check the microphone permission.'**
  String get recordingUnavailable;

  /// No description provided for @levelTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Level test'**
  String get levelTestTitle;

  /// No description provided for @takeLevelTest.
  ///
  /// In en, this message translates to:
  /// **'Take the test to reach {level}'**
  String takeLevelTest(String level);

  /// No description provided for @levelTestIntro.
  ///
  /// In en, this message translates to:
  /// **'{count} questions from your whole level. Score {percent}% to move up. Answers are not shown during the test.'**
  String levelTestIntro(int count, int percent);

  /// No description provided for @levelTestLocked.
  ///
  /// In en, this message translates to:
  /// **'Complete every lesson in your level with a high average first.'**
  String get levelTestLocked;

  /// No description provided for @levelTestPassed.
  ///
  /// In en, this message translates to:
  /// **'Well done. You have moved up to {level}.'**
  String levelTestPassed(String level);

  /// No description provided for @levelTestFailed.
  ///
  /// In en, this message translates to:
  /// **'You need {percent}%. Review your mistakes and try again.'**
  String levelTestFailed(int percent);

  /// No description provided for @weeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly assessment'**
  String get weeklyTitle;

  /// No description provided for @weeklyIntro.
  ///
  /// In en, this message translates to:
  /// **'{count} mixed questions from lessons you have completed.'**
  String weeklyIntro(int count);

  /// No description provided for @weeklyDone.
  ///
  /// In en, this message translates to:
  /// **'Your missed questions are in the mistake notebook.'**
  String get weeklyDone;

  /// No description provided for @weeklyGoalDays.
  ///
  /// In en, this message translates to:
  /// **'{days} of {goal} study days this week'**
  String weeklyGoalDays(int days, int goal);

  /// No description provided for @startAssessment.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startAssessment;

  /// No description provided for @challengesDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} parts done today'**
  String challengesDone(int done, int total);

  /// No description provided for @challengeVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary: review flashcards'**
  String get challengeVocabulary;

  /// No description provided for @challengeGrammar.
  ///
  /// In en, this message translates to:
  /// **'Grammar and quiz: answer questions'**
  String get challengeGrammar;

  /// No description provided for @challengeListening.
  ///
  /// In en, this message translates to:
  /// **'Listening: dictation'**
  String get challengeListening;

  /// No description provided for @challengeSpeaking.
  ///
  /// In en, this message translates to:
  /// **'Speaking: say sentences aloud'**
  String get challengeSpeaking;

  /// No description provided for @challengeWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing: save a piece of writing'**
  String get challengeWriting;

  /// No description provided for @sectionReview.
  ///
  /// In en, this message translates to:
  /// **'Review and test'**
  String get sectionReview;

  /// No description provided for @sectionInput.
  ///
  /// In en, this message translates to:
  /// **'Read and listen'**
  String get sectionInput;

  /// No description provided for @sectionOutput.
  ///
  /// In en, this message translates to:
  /// **'Speak and write'**
  String get sectionOutput;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersEnable.
  ///
  /// In en, this message translates to:
  /// **'Daily study reminders'**
  String get remindersEnable;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderCategories.
  ///
  /// In en, this message translates to:
  /// **'What to remind me about'**
  String get reminderCategories;

  /// No description provided for @reminderLesson.
  ///
  /// In en, this message translates to:
  /// **'Daily lesson'**
  String get reminderLesson;

  /// No description provided for @reminderVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary revision'**
  String get reminderVocabulary;

  /// No description provided for @reminderGoal.
  ///
  /// In en, this message translates to:
  /// **'Learning goal'**
  String get reminderGoal;

  /// No description provided for @reminderStreak.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak'**
  String get reminderStreak;

  /// No description provided for @reminderLessonBody.
  ///
  /// In en, this message translates to:
  /// **'A short lesson today keeps you moving.'**
  String get reminderLessonBody;

  /// No description provided for @reminderVocabularyBody.
  ///
  /// In en, this message translates to:
  /// **'Review your words before you forget them.'**
  String get reminderVocabularyBody;

  /// No description provided for @reminderGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Have you reached today\'s study goal?'**
  String get reminderGoalBody;

  /// No description provided for @reminderChallengeBody.
  ///
  /// In en, this message translates to:
  /// **'Today\'s challenge is waiting.'**
  String get reminderChallengeBody;

  /// No description provided for @reminderStreakBody.
  ///
  /// In en, this message translates to:
  /// **'Study today to keep your streak.'**
  String get reminderStreakBody;

  /// No description provided for @quietHours.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHours;

  /// No description provided for @quietHoursEnable.
  ///
  /// In en, this message translates to:
  /// **'No reminders during quiet hours'**
  String get quietHoursEnable;

  /// No description provided for @quietFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get quietFrom;

  /// No description provided for @quietTo.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get quietTo;

  /// No description provided for @remindersNote.
  ///
  /// In en, this message translates to:
  /// **'To save battery, Android may deliver reminders a little late. Each chosen reminder repeats daily, whether or not you have studied.'**
  String get remindersNote;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed. Turn them on in your phone\'s settings.'**
  String get notificationsDenied;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backupTitle;

  /// No description provided for @backupExplanation.
  ///
  /// In en, this message translates to:
  /// **'Save your profile and learning history to a file, and bring it back later or on another phone.'**
  String get backupExplanation;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get backupExport;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get backupImport;

  /// No description provided for @backupPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The backup file is not encrypted. It includes your name, answers and writing, so keep it somewhere safe. Voice recordings, reminders and display settings are not included.'**
  String get backupPrivacy;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be completed. Your data has not changed.'**
  String get backupFailed;

  /// No description provided for @backupNotABackup.
  ///
  /// In en, this message translates to:
  /// **'This is not a FluentPath backup file. Your data has not changed.'**
  String get backupNotABackup;

  /// No description provided for @backupTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of the app. Update the app first.'**
  String get backupTooNew;

  /// No description provided for @backupDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup is damaged and was not restored. Your data has not changed.'**
  String get backupDamaged;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your current data?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Backup of {names} from {date}. Completed lessons: {lessons}. Words in review: {words}. All data now in the app will be replaced. This cannot be undone.'**
  String restoreConfirmMessage(
    String names,
    String date,
    int lessons,
    int words,
  );

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Replace and restore'**
  String get restoreAction;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Your backup was restored.'**
  String get restoreDone;

  /// No description provided for @lessonsCompletedOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons completed'**
  String lessonsCompletedOf(int done, int total);

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'News reading'**
  String get newsTitle;

  /// No description provided for @newsIntro.
  ///
  /// In en, this message translates to:
  /// **'Read real news in English. Tap any word to see its Bangla meaning and how to use it in a sentence.'**
  String get newsIntro;

  /// No description provided for @newsNotice.
  ///
  /// In en, this message translates to:
  /// **'News is loaded from each publisher\'s own website and needs the internet. The articles belong to their publishers.'**
  String get newsNotice;

  /// No description provided for @newsBangladesh.
  ///
  /// In en, this message translates to:
  /// **'Bangladesh'**
  String get newsBangladesh;

  /// No description provided for @newsInternational.
  ///
  /// In en, this message translates to:
  /// **'International'**
  String get newsInternational;

  /// No description provided for @newsOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Connect and try again.'**
  String get newsOffline;

  /// No description provided for @newsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'{source} did not answer. Try again, or choose another source.'**
  String newsLoadFailed(String source);

  /// No description provided for @newsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get newsRefresh;

  /// No description provided for @newsOpenOriginal.
  ///
  /// In en, this message translates to:
  /// **'Open the original article'**
  String get newsOpenOriginal;

  /// No description provided for @newsShortText.
  ///
  /// In en, this message translates to:
  /// **'Only the short text from the news feed could be loaded. Open the original for the whole story.'**
  String get newsShortText;

  /// No description provided for @newsTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a word to see its Bangla meaning.'**
  String get newsTapHint;

  /// No description provided for @newsFrom.
  ///
  /// In en, this message translates to:
  /// **'From {source}'**
  String newsFrom(String source);

  /// No description provided for @usageTitle.
  ///
  /// In en, this message translates to:
  /// **'How to use it in a sentence'**
  String get usageTitle;

  /// No description provided for @usageSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Example sentences: Tatoeba (CC BY 2.0 FR).'**
  String get usageSourceNote;

  /// No description provided for @sentenceInArticle.
  ///
  /// In en, this message translates to:
  /// **'The sentence in this article'**
  String get sentenceInArticle;

  /// No description provided for @translateSentence.
  ///
  /// In en, this message translates to:
  /// **'Show Bangla translation'**
  String get translateSentence;

  /// No description provided for @sentenceTranslationNote.
  ///
  /// In en, this message translates to:
  /// **'Machine translation, so it can be wrong.'**
  String get sentenceTranslationNote;

  /// No description provided for @sentenceTranslationFailed.
  ///
  /// In en, this message translates to:
  /// **'The translation is not available now. Try again later.'**
  String get sentenceTranslationFailed;

  /// No description provided for @moreOnline.
  ///
  /// In en, this message translates to:
  /// **'More meanings and examples online'**
  String get moreOnline;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;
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

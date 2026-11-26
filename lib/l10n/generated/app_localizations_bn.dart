// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get tagline => 'ইংরেজিতে সাবলীল হওয়ার পথে আপনার যাত্রা।';

  @override
  String get navHome => 'হোম';

  @override
  String get navLearn => 'শিখুন';

  @override
  String get navPractice => 'অনুশীলন';

  @override
  String get navAiTutor => 'AI টিউটর';

  @override
  String get navProfile => 'প্রোফাইল';

  @override
  String get homeWelcomeTitle => 'FluentPath-এ স্বাগতম';

  @override
  String get aiTutorEmptyTitle => 'টিউটর এখনো যুক্ত হয়নি';

  @override
  String get aiTutorEmptyMessage =>
      'এই সংস্করণে কোনো টিউটর বা AI সেবা যুক্ত নেই।';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsAppearance => 'থিম';

  @override
  String get themeSystem => 'সিস্টেমের সেটিং অনুযায়ী';

  @override
  String get themeLight => 'লাইট';

  @override
  String get themeDark => 'ডার্ক';

  @override
  String get settingsExplanationLanguage => 'ব্যাখ্যার ভাষা';

  @override
  String get settingsExplanationLanguageHint =>
      'ব্যাখ্যা ও অ্যাপের নির্দেশনার জন্য ব্যবহৃত হয়। আপনি সবসময় ইংরেজিই শিখবেন।';

  @override
  String get settingsSaveError =>
      'আপনার সেটিং সংরক্ষণ করা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।';

  @override
  String get startupLoading => 'আপনার শেখার পরিবেশ প্রস্তুত করা হচ্ছে';

  @override
  String get startupErrorTitle => 'FluentPath চালু করা যায়নি';

  @override
  String get startupErrorMessage =>
      'শেখার লোকাল তথ্য প্রস্তুত করা যায়নি। আপনার কোনো তথ্য মুছে ফেলা হয়নি।';

  @override
  String get pageNotFoundTitle => 'পৃষ্ঠাটি পাওয়া যায়নি';

  @override
  String get pageNotFoundMessage => 'এই স্ক্রিনটি নেই।';

  @override
  String get actionRetry => 'আবার চেষ্টা করুন';

  @override
  String get actionGoHome => 'হোমে যান';

  @override
  String get actionCancel => 'বাতিল';

  @override
  String get actionContinue => 'এগিয়ে যান';

  @override
  String get actionCheck => 'যাচাই করুন';

  @override
  String get actionDone => 'সম্পন্ন';

  @override
  String get actionSave => 'সংরক্ষণ করুন';

  @override
  String get actionDelete => 'মুছে ফেলুন';

  @override
  String get loadErrorTitle => 'কোনো একটি সমস্যা হয়েছে';

  @override
  String get loadErrorMessage => 'এটি লোড করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get progressSaveError => 'আপনার অগ্রগতি সংরক্ষণ করা যায়নি।';

  @override
  String get speak => 'শুনুন';

  @override
  String get speakSlowly => 'ধীরে শুনুন';

  @override
  String get speechUnavailable =>
      'ইংরেজি টেক্সট-টু-স্পিচ পাওয়া যাচ্ছে না। ফোনের টেক্সট-টু-স্পিচ সেটিংস দেখুন এবং একটি ইংরেজি ভয়েস ইনস্টল করুন।';

  @override
  String get quizProgress => 'কুইজের অগ্রগতি';

  @override
  String questionOf(int current, int total) {
    return 'প্রশ্ন $current/$total';
  }

  @override
  String get yourAnswer => 'আপনার উত্তর';

  @override
  String get answerCorrect => 'সঠিক!';

  @override
  String answerIncorrect(String answer) {
    return 'ঠিক হয়নি। সঠিক উত্তর: $answer';
  }

  @override
  String get onboardingIntro =>
      'অফলাইনে ছোট ছোট পাঠ, অনুশীলন ও রিভিশন। চলুন আপনার শেখার পরিকল্পনা তৈরি করি।';

  @override
  String get onboardingGoals => 'আপনি কেন ইংরেজি শিখছেন?';

  @override
  String get onboardingTime => 'প্রতিদিন কতক্ষণ পড়বেন?';

  @override
  String get onboardingName => 'আপনাকে কী নামে ডাকব?';

  @override
  String get yourName => 'আপনার নাম';

  @override
  String get onboardingLevel => 'আপনার শুরুর স্তর নির্ধারণ করুন';

  @override
  String get placementIntro =>
      'ব্যাকরণ ও শব্দভান্ডারের কয়েকটি প্রশ্নের উত্তর দিন। প্রশ্ন বেশি কঠিন হয়ে গেলে পরীক্ষা থেমে যাবে।';

  @override
  String get placementStart => 'প্লেসমেন্ট টেস্ট দিন';

  @override
  String get placementSkip => 'আমি একেবারে নতুন';

  @override
  String get placementHint =>
      'পারলে অনুমান করে উত্তর দেবেন না। সঠিক উত্তর দেখানো হবে না।';

  @override
  String placementResult(String level) {
    return 'আপনার শুরুর স্তর: $level';
  }

  @override
  String get placementDisclaimer =>
      'এটি আপনার ব্যাকরণ ও শব্দভান্ডারের একটি সংক্ষিপ্ত আনুমানিক ফল। এটি কোনো আনুষ্ঠানিক CEFR ফলাফল নয়।';

  @override
  String get startLearning => 'শেখা শুরু করুন';

  @override
  String get goalEveryday => 'দৈনন্দিন কথোপকথন';

  @override
  String get goalStudy => 'পড়াশোনা';

  @override
  String get goalJob => 'চাকরি খোঁজা';

  @override
  String get goalTech => 'সফটওয়্যার ও আইটি ক্যারিয়ার';

  @override
  String get goalWork => 'কর্মক্ষেত্রে যোগাযোগ';

  @override
  String get goalSpeaking => 'কথা বলার আত্মবিশ্বাস';

  @override
  String minutesValue(int count) {
    return '$count মিনিট';
  }

  @override
  String greeting(String name) {
    return 'হ্যালো, $name';
  }

  @override
  String currentLevel(String level) {
    return 'স্তর $level';
  }

  @override
  String get todayGoal => 'আজকের লক্ষ্য';

  @override
  String goalProgress(int done, int target) {
    return '$target মিনিটের মধ্যে $done মিনিট';
  }

  @override
  String streakDays(int count) {
    return 'টানা $count দিন';
  }

  @override
  String levelReady(String level) {
    return 'আপনি $level-এর প্রতিটি পাঠে ভালো ফল করেছেন।';
  }

  @override
  String levelUp(String level) {
    return '$level-এ যান';
  }

  @override
  String get continueLearning => 'শেখা চালিয়ে যান';

  @override
  String get recommended => 'আপনার জন্য প্রস্তাবিত';

  @override
  String get wordOfTheDay => 'আজকের শব্দ';

  @override
  String recReview(int count) {
    return 'রিভিউয়ের সময় হওয়া $countটি শব্দ ঝালিয়ে নিন';
  }

  @override
  String recMistakes(int count) {
    return 'আপনার $countটি ভুল অনুশীলন করুন';
  }

  @override
  String recRetry(String lesson) {
    return 'স্কোর বাড়াতে আবার চেষ্টা করুন: $lesson';
  }

  @override
  String recWeakSkill(String skill) {
    return '$skill অনুশীলন করুন: সাম্প্রতিক উত্তরে দুর্বলতা দেখা গেছে';
  }

  @override
  String get recListening => 'শোনার অনুশীলন করুন';

  @override
  String get skillVocabulary => 'শব্দভান্ডার';

  @override
  String get skillGrammar => 'ব্যাকরণ';

  @override
  String get skillReading => 'পড়া';

  @override
  String get skillWriting => 'লেখা';

  @override
  String get skillListening => 'শোনা';

  @override
  String get skillSpeaking => 'বলা';

  @override
  String get tabLessons => 'পাঠ';

  @override
  String get levelLocked => 'এই স্তরে পৌঁছানো পর্যন্ত বন্ধ।';

  @override
  String get openLesson => 'পাঠ খুলুন';

  @override
  String get statusCompleted => 'সম্পন্ন';

  @override
  String get statusInProgress => 'চলমান';

  @override
  String get statusNotStarted => 'শুরু হয়নি';

  @override
  String get objective => 'যা শিখবেন';

  @override
  String get commonMistake => 'সাধারণ ভুল';

  @override
  String get startPractice => 'অনুশীলন শুরু করুন';

  @override
  String get practiceHeading => 'অনুশীলন';

  @override
  String assessmentHeading(int percent) {
    return 'মূল্যায়ন: পাঠ সম্পন্ন করতে $percent% স্কোর করুন';
  }

  @override
  String scoreResult(int percent) {
    return 'স্কোর: $percent%';
  }

  @override
  String get lessonPassed =>
      'পাঠ সম্পন্ন হয়েছে। এর শব্দগুলো রিভিউ কার্ডে আছে।';

  @override
  String lessonNotPassed(int percent) {
    return 'পাঠটি সম্পন্ন করতে $percent% দরকার। আবার পড়ে চেষ্টা করুন।';
  }

  @override
  String get dailyChallenge => 'দৈনিক চ্যালেঞ্জ';

  @override
  String get flashcardsTitle => 'শব্দের ফ্ল্যাশকার্ড';

  @override
  String get practiceQuiz => 'রিভিশন কুইজ';

  @override
  String get mistakesTitle => 'ভুলের খাতা';

  @override
  String get quizEmptyTitle => 'অনুশীলনের মতো এখনো কিছু নেই';

  @override
  String get quizEmptyMessage =>
      'আগে একটি পাঠ সম্পন্ন করুন। কোনো প্রশ্নের ভুল উত্তর দিলে ভুলের খাতায় যোগ হবে।';

  @override
  String get quizDone => 'অনুশীলনের জন্য সাবাস।';

  @override
  String get sessionDone => 'সেশন সম্পন্ন';

  @override
  String get listeningTitle => 'শোনা: ডিক্টেশন';

  @override
  String get listeningHint => 'বাক্যটি শুনুন, তারপর যা শুনলেন তা লিখুন।';

  @override
  String get typeWhatYouHear => 'যা শুনলেন লিখুন';

  @override
  String wordsMatched(int matched, int expected) {
    return '$expectedটি শব্দের মধ্যে $matchedটি মিলেছে';
  }

  @override
  String get wordMissing => 'বাদ পড়েছে';

  @override
  String get wordExtra => 'অতিরিক্ত';

  @override
  String get comparisonLegend =>
      'নিচে দাগ দেওয়া শব্দ বাদ পড়েছে। কাটা শব্দগুলো অতিরিক্ত।';

  @override
  String get speakingTitle => 'বলার অনুশীলন';

  @override
  String get shadowingTitle => 'শ্যাডোয়িং';

  @override
  String get speakingHint => 'বাক্যটি জোরে পড়ুন।';

  @override
  String get shadowingHint => 'শুনুন, চাইলে আবার বাজান, তারপর একইভাবে বলুন।';

  @override
  String get startSpeaking => 'বলা শুরু করুন';

  @override
  String get stopListening => 'থামুন';

  @override
  String youSaid(String text) {
    return 'শনাক্ত হয়েছে: $text';
  }

  @override
  String get nextSentence => 'পরের বাক্য';

  @override
  String get recognitionUnavailable =>
      'স্পিচ রিকগনিশন পাওয়া যাচ্ছে না। মাইক্রোফোনের অনুমতি দিন এবং ফোনে স্পিচ রিকগনিশন সেবা আছে কি না দেখুন।';

  @override
  String get recognitionNotice =>
      'আপনার ফোনের স্পিচ সেবা কথা থেকে লেখা তৈরি করে এবং এতে ইন্টারনেট লাগতে পারে। এখানে শুধু শব্দ মিলিয়ে দেখা হয়, উচ্চারণের স্কোর দেওয়া হয় না। অ্যাপ কোনো অডিও সংরক্ষণ করে না।';

  @override
  String get noCardsTitle => 'এখন রিভিউয়ের কোনো কার্ড নেই';

  @override
  String get noCardsMessage =>
      'একটি পাঠ শুরু করুন বা শব্দভান্ডার থেকে শব্দ যোগ করুন। সময় হলে আবার আসুন।';

  @override
  String get recallHint => 'আগে অর্থটি মনে করার চেষ্টা করুন।';

  @override
  String get showAnswer => 'উত্তর দেখুন';

  @override
  String get rateAgain => 'মনে ছিল না';

  @override
  String get rateHard => 'কঠিন';

  @override
  String get rateGood => 'ভালো';

  @override
  String get rateEasy => 'সহজ';

  @override
  String get searchWords => 'ইংরেজি বা বাংলায় খুঁজুন';

  @override
  String get notebook => 'আমার নোটবুক';

  @override
  String get notebookEmpty =>
      'কোনো শব্দ পছন্দের তালিকায় রাখুন বা নোট লিখুন, তাহলে এখানে দেখা যাবে।';

  @override
  String get noWordsFound => 'কোনো শব্দ পাওয়া যায়নি।';

  @override
  String get loadMore => 'আরও দেখুন';

  @override
  String get favorite => 'পছন্দের';

  @override
  String synonyms(String words) {
    return 'সমার্থক শব্দ: $words';
  }

  @override
  String antonyms(String words) {
    return 'বিপরীত শব্দ: $words';
  }

  @override
  String get wordMastered => 'আয়ত্ত হয়েছে';

  @override
  String get wordInReview => 'রিভিউ কার্ডে আছে';

  @override
  String get addToReview => 'রিভিউতে যোগ করুন';

  @override
  String get myNote => 'আমার নোট';

  @override
  String get saveNote => 'নোট সংরক্ষণ করুন';

  @override
  String weekStudy(int minutes) {
    return 'গত ৭ দিন: $minutes মিনিট';
  }

  @override
  String get statistics => 'পরিসংখ্যান';

  @override
  String statLessons(int done, int total) {
    return 'এই স্তরে সম্পন্ন পাঠ: $totalটির মধ্যে $doneটি';
  }

  @override
  String statWords(int inReview, int mastered) {
    return 'রিভিউতে শব্দ: $inReview, আয়ত্ত: $mastered';
  }

  @override
  String get statNoReviews => 'এখনো কোনো শব্দ রিভিউ হয়নি।';

  @override
  String statRetention(int percent, int reviews) {
    return '$reviewsটি রিভিউয়ের $percent% ক্ষেত্রে মনে ছিল';
  }

  @override
  String statMistakes(int count) {
    return 'অমীমাংসিত ভুল: $count';
  }

  @override
  String statSkill(String skill, int percent, int total) {
    return '$skill: $percent% সঠিক (সাম্প্রতিক $totalটি উত্তর)';
  }

  @override
  String get achievementsTitle => 'অর্জন';

  @override
  String get badgeFirstLesson => 'প্রথম পাঠ সম্পন্ন';

  @override
  String get badgeFiveLessons => 'পাঁচটি পাঠ সম্পন্ন';

  @override
  String get badgeStreak3 => 'টানা ৩ দিন পড়েছেন';

  @override
  String get badgeStreak7 => 'টানা ৭ দিন পড়েছেন';

  @override
  String get badgeWords10 => '১০টি ভিন্ন শব্দ রিভিউ করেছেন';

  @override
  String get badgeMistakes5 => '৫টি ভুল শুধরেছেন';

  @override
  String get goalsTitle => 'শেখার লক্ষ্য';

  @override
  String get editGoals => 'লক্ষ্য পরিবর্তন করুন';

  @override
  String get privacyTitle => 'গোপনীয়তা ও তথ্য';

  @override
  String get privacyText =>
      'আপনার শেখার তথ্য এই ফোনেই থাকে। FluentPath-এ কোনো অ্যাকাউন্ট বা সার্ভার নেই। Android-এর ডিভাইস ব্যাকআপ অ্যাপের তথ্য আপনার Google অ্যাকাউন্টে কপি করতে পারে। ফোনের স্পিচ সেবাগুলোর নিজস্ব গোপনীয়তা নীতি আছে।';

  @override
  String get deleteHistory => 'শেখার ইতিহাস মুছুন';

  @override
  String get deleteHistoryMessage =>
      'অগ্রগতি, উত্তর, ভুল, রিভিউ কার্ড, বলার ইতিহাস, স্ট্রিক ও XP স্থায়ীভাবে মুছে যাবে। আপনার প্রোফাইল থাকবে।';

  @override
  String get deleteProfile => 'প্রোফাইল মুছুন';

  @override
  String get deleteProfileMessage =>
      'আপনার প্রোফাইল ও শেখার সব তথ্য স্থায়ীভাবে মুছে যাবে।';
}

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
  String get navAiTutor => 'টিউটর';

  @override
  String get navProfile => 'প্রোফাইল';

  @override
  String get homeWelcomeTitle => 'FluentPath-এ স্বাগতম';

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
    return 'না-শোধরানো $countটি ভুল আবার অনুশীলন করুন';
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
  String get quizDone => 'অনুশীলনের জন্য শাবাশ।';

  @override
  String get sessionDone => 'সেশন সম্পন্ন';

  @override
  String get listeningTitle => 'শোনা: শ্রুতিলিপি';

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
  String get addToReview => 'ফ্ল্যাশকার্ডে যোগ করুন';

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
    return 'না-শোধরানো ভুল: $count';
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
  String get statusDone => 'সম্পন্ন';

  @override
  String get statusNotDone => 'সম্পন্ন হয়নি';

  @override
  String get restoreFromBackup => 'ব্যাকআপ থেকে ফিরিয়ে আনুন';

  @override
  String get backupUnknownContent =>
      'এই ব্যাকআপে এমন পাঠ আছে যা অ্যাপের এই সংস্করণে নেই। অ্যাপ আপডেট করে আবার চেষ্টা করুন। কিছুই বদলানো হয়নি।';

  @override
  String get aboutTitle => 'সম্পর্কে';

  @override
  String get aboutTagline =>
      'বাংলা ব্যাখ্যাসহ অফলাইন ইংরেজি পাঠ। আপনার শেখার তথ্য আপনার ফোনেই থাকে।';

  @override
  String get aboutDeveloper => 'ডেভেলপার';

  @override
  String get aboutRole => 'সফটওয়্যার ইঞ্জিনিয়ার';

  @override
  String get aboutContact => 'মতামত ও সহায়তা';

  @override
  String get aboutFeedback =>
      'কোনো সমস্যায় পড়েছেন, বা অ্যাপটি আরও ভালো করার কোনো পরামর্শ আছে? নির্দ্বিধায় আমাকে ইমেইল করুন। আপনার মতামত সবসময় স্বাগত।';

  @override
  String get aboutEmail => 'ইমেইল';

  @override
  String get aboutTapToCopy => 'কপি করতে ইমেইল ঠিকানায় ট্যাপ করুন';

  @override
  String aboutVersion(String version, int build) {
    return 'সংস্করণ $version (বিল্ড $build)';
  }

  @override
  String aboutCopied(String label) {
    return '$label কপি হয়েছে';
  }

  @override
  String searchOnline(String term) {
    return 'অনলাইনে “$term” খুঁজুন';
  }

  @override
  String searchingOnline(String term) {
    return 'অনলাইনে “$term” খোঁজা হচ্ছে…';
  }

  @override
  String get onlineResultTitle => 'অনলাইন ফলাফল';

  @override
  String lookupOffline(String term) {
    return '“$term” অ্যাপে নেই। আরও গভীরভাবে খুঁজতে ইন্টারনেট সংযোগ দিন।';
  }

  @override
  String lookupNotFound(String term) {
    return 'অনলাইনে “$term”-এর অর্থ পাওয়া যায়নি। বানান দেখুন, অথবা আরও খুঁজুন।';
  }

  @override
  String get lookupUnavailable =>
      'অনলাইন অভিধান সাড়া দিচ্ছে না, অথবা আজকের বিনামূল্যের সীমা শেষ।';

  @override
  String get lookupTranslationOnly =>
      'শুধু অনুবাদ পাওয়া গেছে, অভিধানে ভুক্তি নেই। বানান দেখে নিন।';

  @override
  String get lookupSources =>
      'ইংরেজি: Free Dictionary API (Wiktionary, CC BY-SA)। অনুবাদ: MyMemory; যন্ত্রের অনুবাদ ভুল হতে পারে।';

  @override
  String get searchMore => 'আরও খুঁজুন:';

  @override
  String get geminiCopied => 'প্রশ্নটি কপি হয়েছে। Gemini-তে পেস্ট করুন।';

  @override
  String get linkFailed => 'ব্রাউজার খোলা যায়নি।';

  @override
  String get foundInOtherLevel =>
      'শব্দটি অন্য স্তরে আছে। ফিল্টার সরাতে নির্বাচিত স্তরে ট্যাপ করুন।';

  @override
  String get lookupPartial =>
      'অনুসন্ধানের একটি অংশ ব্যর্থ হয়েছে, তাই ফলাফলটি অসম্পূর্ণ।';

  @override
  String get clearChat => 'চ্যাট মুছুন';

  @override
  String get clearChatTitle => 'এই চ্যাট মুছবেন?';

  @override
  String get clearChatMessage =>
      'এই স্ক্রিনের সব বার্তা মুছে যাবে। আপনার পাঠ ও অগ্রগতিতে কোনো প্রভাব পড়বে না।';

  @override
  String get clearChatAction => 'মুছুন';

  @override
  String get videosTitle => 'ভিডিও পাঠ';

  @override
  String get videosEmptyTitle => 'এখনো কোনো ভিডিও নেই';

  @override
  String get videosEmptyMessage =>
      'অ্যাপে এখনো কোনো পাঠ যোগ করা হয়নি। আপনার স্তরের ইংরেজি পাঠ YouTube-এ খুঁজতে পারেন। ফলাফল YouTube বেছে দেয়; অ্যাপ এগুলো যাচাই করেনি।';

  @override
  String get videosNotice =>
      'ভিডিও YouTube থেকে চলে এবং ইন্টারনেট লাগে। YouTube বিজ্ঞাপন দেখাতে পারে।';

  @override
  String get videoHelp =>
      'ভিডিও না এলে ইন্টারনেট সংযোগ দেখে আবার লোড করুন। কিছু ভিডিও শুধু YouTube-এই দেখা যায়।';

  @override
  String get videoReload => 'ভিডিও আবার লোড করুন';

  @override
  String get openInYouTube => 'YouTube-এ খুলুন';

  @override
  String get openYouTube => 'YouTube খুলুন';

  @override
  String get privacyTitle => 'গোপনীয়তা ও তথ্য';

  @override
  String get privacyText =>
      'আপনার শেখার তথ্য এই ফোনেই থাকে। FluentPath-এ কোনো অ্যাকাউন্ট বা সার্ভার নেই। অ্যাপে নেই এমন শব্দ খুঁজলে শব্দটি Free Dictionary API ও MyMemory অনুবাদ সেবায় পাঠানো হয়। আপনি YouTube, Google, ChatGPT বা Gemini খুললে আপনার অনুসন্ধান সেই সেবায় যায়। আপনার শেখার তথ্য পাঠানো হয় না। Android-এর স্বয়ংক্রিয় ব্যাকআপ বন্ধ রাখা হয়েছে। আপনি নিজে যে ব্যাকআপ ফাইল সংরক্ষণ করেন তা এনক্রিপ্ট করা নয়, তাই নিরাপদ জায়গায় রাখুন। ভয়েস রেকর্ডিং অস্থায়ী; স্ক্রিন থেকে বের হলে তা মুছে যায়। ফোনের স্পিচ সেবা ইন্টারনেট ব্যবহার করতে পারে এবং সেগুলোর নিজস্ব গোপনীয়তা নীতি আছে। ভিডিও পাঠ YouTube-এর প্লেয়ারে চলে। ভিডিও খুললে YouTube আপনার ডিভাইস ও দেখার তথ্য পায়, কুকি ব্যবহার করতে পারে এবং বিজ্ঞাপন দেখাতে পারে; এতে Google-এর গোপনীয়তা নীতি প্রযোজ্য।';

  @override
  String get discardWritingTitle => 'সংরক্ষণ না করে বের হবেন?';

  @override
  String get discardWritingMessage =>
      'আপনার লেখা সংরক্ষণ করা হয়নি। এটি হারিয়ে যাবে।';

  @override
  String get discardWritingAction => 'বের হন';

  @override
  String get keepWritingAction => 'লেখা চালিয়ে যান';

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

  @override
  String get readingTitle => 'পড়া';

  @override
  String get readingIntro =>
      'অনুচ্ছেদ পড়ুন, যেকোনো শব্দে চাপ দিয়ে অর্থ দেখুন, তারপর প্রশ্নের উত্তর দিন।';

  @override
  String get tapWordHint =>
      'অর্থ দেখতে শব্দে ট্যাপ করুন। অ্যাপে না থাকা শব্দ অনলাইনে খোঁজা হয়।';

  @override
  String get wordNotInDictionary => 'এই শব্দটি অ্যাপের শব্দভান্ডারে নেই।';

  @override
  String get answerQuestions => 'প্রশ্নের উত্তর দিন';

  @override
  String get markAsRead => 'সম্পন্ন হিসেবে চিহ্নিত করুন';

  @override
  String get showPassage => 'অনুচ্ছেদ দেখুন';

  @override
  String get passageCompleted => 'আপনি অনুচ্ছেদটি বুঝতে পেরেছেন।';

  @override
  String passageTryAgain(int percent) {
    return 'সম্পন্ন করতে হলে $percent% বা তার বেশি নম্বর পেতে হবে।';
  }

  @override
  String get transcript => 'লিখিত রূপ';

  @override
  String get stopAudio => 'অডিও থামান';

  @override
  String get listeningLabTitle => 'শোনার অনুশীলন';

  @override
  String get listeningLabIntro =>
      'প্রথমে না পড়ে শুনুন। অডিওতে আপনার ফোনের ইংরেজি কণ্ঠ ব্যবহার হয়।';

  @override
  String get listenFirst => 'যতবার প্রয়োজন অডিওটি শুনুন।';

  @override
  String recordingNumber(String level, int number) {
    return '$level · অডিও $number';
  }

  @override
  String questionCount(int count) {
    return '$countটি প্রশ্ন';
  }

  @override
  String get dictationTitle => 'শ্রুতিলিপি';

  @override
  String get writingTitle => 'লেখার অনুশীলন';

  @override
  String get writingGoalTitle => 'সাপ্তাহিক লেখার লক্ষ্য';

  @override
  String writingGoalProgress(int words, int goal) {
    return 'এই সপ্তাহে $goalটির মধ্যে $wordsটি শব্দ। বদলাতে চাপ দিন।';
  }

  @override
  String wordsPerWeek(int count) {
    return 'সপ্তাহে $countটি শব্দ';
  }

  @override
  String get freeWriting => 'মুক্ত লেখা';

  @override
  String get writingPromptsTitle => 'লেখার বিষয়';

  @override
  String get writingHistoryTitle => 'আমার লেখা';

  @override
  String get deleteWritingTitle => 'এই লেখাটি মুছবেন?';

  @override
  String get deleteWritingMessage => 'এটি আর ফেরত আনা যাবে না।';

  @override
  String minimumWords(int count) {
    return 'কমপক্ষে $countটি শব্দ';
  }

  @override
  String get kindSentence => 'বাক্য';

  @override
  String get kindParagraph => 'অনুচ্ছেদ';

  @override
  String get kindStory => 'গল্প';

  @override
  String get kindEmail => 'ইমেইল';

  @override
  String get kindProfessional => 'পেশাগত';

  @override
  String get yourWriting => 'ইংরেজিতে লিখুন';

  @override
  String wordsWritten(int count) {
    return '$countটি শব্দ';
  }

  @override
  String wordsOfMinimum(int count, int minimum) {
    return '$countটি শব্দ (লক্ষ্য $minimum)';
  }

  @override
  String get checkWriting => 'আমার লেখা যাচাই করুন';

  @override
  String get writingSaved => 'আপনার লেখা সংরক্ষিত হয়েছে।';

  @override
  String get selfCheck => 'নিজে যাচাই করুন';

  @override
  String get modelAnswer => 'নমুনা উত্তর';

  @override
  String modelAnswerLocked(int count) {
    return 'নমুনা উত্তর দেখতে কমপক্ষে $countটি শব্দ লিখুন।';
  }

  @override
  String get noIssuesFound => 'সাধারণ কোনো ভুল পাওয়া যায়নি';

  @override
  String issuesFound(int count) {
    return '$countটি সম্ভাব্য সমস্যা';
  }

  @override
  String get checkerLimits =>
      'এই সাধারণ অফলাইন যাচাই শুধু কিছু প্রচলিত ভুল চেনে। এটি ভুল ধরতে না-ও পারে, আবার নিজেও ভুল করতে পারে।';

  @override
  String suggestionLine(String original, String suggestion) {
    return '“$original” → “$suggestion”';
  }

  @override
  String get applySuggestions => 'সব প্রস্তাব প্রয়োগ করুন';

  @override
  String get conversationTitle => 'কথোপকথন অনুশীলন';

  @override
  String get careerTitle => 'পেশাগত ইংরেজি';

  @override
  String get scenarioIntro =>
      'এগুলো আগে থেকে লেখা রোল-প্লে। অ্যাপ আপনার কথার অর্থ বিচার করে না: নমুনা উত্তরের সাথে নিজের উত্তর মিলিয়ে দেখুন।';

  @override
  String get aboveYourLevel => 'আপনার স্তরের ওপরে';

  @override
  String get categoryDaily => 'দৈনন্দিন';

  @override
  String get categorySelfIntroduction => 'আত্মপরিচয়';

  @override
  String get categoryHrInterview => 'সাক্ষাৎকার';

  @override
  String get categoryOffice => 'অফিস';

  @override
  String get categoryMeeting => 'দলীয় মিটিং';

  @override
  String get categoryProject => 'প্রকল্প ব্যাখ্যা';

  @override
  String get categoryPresentation => 'উপস্থাপনা';

  @override
  String get categoryClient => 'ক্লায়েন্টের সাথে যোগাযোগ';

  @override
  String get yourReply => 'ইংরেজিতে আপনার উত্তর';

  @override
  String get speakYourReply => 'মুখে উত্তর দিন';

  @override
  String get compareReply => 'নমুনা উত্তরের সাথে মেলান';

  @override
  String get sampleAnswers => 'নমুনা উত্তর';

  @override
  String tryPhrases(String phrases) {
    return 'চেষ্টা করতে পারেন: $phrases';
  }

  @override
  String phrasesUsed(String phrases) {
    return 'আপনি দরকারি বাক্যাংশ ব্যবহার করেছেন: $phrases';
  }

  @override
  String get scenarioDone => 'সহজে উত্তর দিতে পারা পর্যন্ত আবার অনুশীলন করুন।';

  @override
  String get tutorBadge => 'স্টাডি সহায়ক (নিয়মভিত্তিক, AI নয়)';

  @override
  String get tutorExplanation =>
      'এটি প্রচলিত ভুল যাচাই করে, শব্দ খোঁজে, পাঠের ব্যাকরণ বোঝায় এবং অনুশীলনের প্রশ্ন দেয়। পাঠে নেই এমন শব্দ অনলাইনে খোঁজা হয়। এটি ইচ্ছেমতো আলাপ করতে বা বাক্য অনুবাদ করতে পারে না।';

  @override
  String get toolCorrect => 'সংশোধন';

  @override
  String get toolMeaning => 'অর্থ';

  @override
  String get toolExamples => 'উদাহরণ';

  @override
  String get toolQuiz => 'প্রশ্ন করুন';

  @override
  String get hintCorrect => 'একটি ইংরেজি বাক্য লিখুন';

  @override
  String get hintMeaning => 'একটি শব্দ, ইংরেজি বা বাংলা';

  @override
  String get hintGrammar => 'বিষয়, যেমন past simple';

  @override
  String get hintExamples => 'একটি ইংরেজি শব্দ';

  @override
  String get hintQuiz => 'প্রশ্ন পেতে “পাঠান” চাপুন';

  @override
  String get send => 'পাঠান';

  @override
  String get recordYourself => 'নিজের কণ্ঠ রেকর্ড করুন';

  @override
  String get stopRecording => 'রেকর্ডিং থামান';

  @override
  String get playRecording => 'আমার রেকর্ডিং শুনুন';

  @override
  String get deleteRecording => 'রেকর্ডিং মুছুন';

  @override
  String get recordingUnavailable =>
      'রেকর্ড করা যাচ্ছে না। মাইক্রোফোনের অনুমতি দেখুন।';

  @override
  String get levelTestTitle => 'স্তর পরীক্ষা';

  @override
  String takeLevelTest(String level) {
    return '$level-এ যেতে পরীক্ষা দিন';
  }

  @override
  String levelTestIntro(int count, int percent) {
    return 'আপনার পুরো স্তর থেকে $countটি প্রশ্ন। পরের স্তরে যেতে $percent% নম্বর লাগবে। পরীক্ষার সময় উত্তর দেখানো হয় না।';
  }

  @override
  String get levelTestLocked =>
      'আগে আপনার স্তরের সব পাঠ ভালো গড় নম্বরসহ শেষ করুন।';

  @override
  String levelTestPassed(String level) {
    return 'চমৎকার। আপনি $level-এ উঠেছেন।';
  }

  @override
  String levelTestFailed(int percent) {
    return '$percent% নম্বর দরকার। ভুলগুলো রিভিউ করে আবার চেষ্টা করুন।';
  }

  @override
  String get weeklyTitle => 'সাপ্তাহিক মূল্যায়ন';

  @override
  String weeklyIntro(int count) {
    return 'আপনার শেষ করা পাঠ থেকে $countটি মিশ্র প্রশ্ন।';
  }

  @override
  String get weeklyDone => 'ভুল হওয়া প্রশ্নগুলো ভুলের খাতায় আছে।';

  @override
  String weeklyGoalDays(int days, int goal) {
    return 'এই সপ্তাহে লক্ষ্য $goal দিন, পড়েছেন $days দিন';
  }

  @override
  String get startAssessment => 'শুরু করুন';

  @override
  String challengesDone(int done, int total) {
    return 'আজ $totalটির মধ্যে $doneটি অংশ শেষ';
  }

  @override
  String get challengeVocabulary => 'শব্দভান্ডার: ফ্ল্যাশকার্ড রিভিউ';

  @override
  String get challengeGrammar => 'ব্যাকরণ ও কুইজ: প্রশ্নের উত্তর দিন';

  @override
  String get challengeListening => 'শোনা: শ্রুতিলিপি';

  @override
  String get challengeSpeaking => 'বলা: বাক্য উচ্চারণ করুন';

  @override
  String get challengeWriting => 'লেখা: একটি লেখা সংরক্ষণ করুন';

  @override
  String get sectionReview => 'রিভিউ ও পরীক্ষা';

  @override
  String get sectionInput => 'পড়ুন ও শুনুন';

  @override
  String get sectionOutput => 'বলুন ও লিখুন';

  @override
  String get remindersTitle => 'রিমাইন্ডার';

  @override
  String get remindersEnable => 'প্রতিদিনের পড়ার রিমাইন্ডার';

  @override
  String get reminderTime => 'রিমাইন্ডারের সময়';

  @override
  String get reminderCategories => 'কী মনে করিয়ে দেবে';

  @override
  String get reminderLesson => 'প্রতিদিনের পাঠ';

  @override
  String get reminderVocabulary => 'শব্দ রিভিউ';

  @override
  String get reminderGoal => 'পড়ার লক্ষ্য';

  @override
  String get reminderStreak => 'ধারাবাহিকতা ধরে রাখুন';

  @override
  String get reminderLessonBody => 'আজ একটি ছোট পাঠ আপনাকে এগিয়ে রাখবে।';

  @override
  String get reminderVocabularyBody => 'ভুলে যাওয়ার আগে শব্দগুলো ঝালিয়ে নিন।';

  @override
  String get reminderGoalBody => 'আজকের পড়ার লক্ষ্য পূরণ হয়েছে?';

  @override
  String get reminderChallengeBody => 'আজকের চ্যালেঞ্জ অপেক্ষা করছে।';

  @override
  String get reminderStreakBody => 'ধারাবাহিকতা রাখতে আজ পড়ুন।';

  @override
  String get quietHours => 'নীরব সময়';

  @override
  String get quietHoursEnable => 'নীরব সময়ে কোনো রিমাইন্ডার নয়';

  @override
  String get quietFrom => 'শুরু';

  @override
  String get quietTo => 'শেষ';

  @override
  String get remindersNote =>
      'ব্যাটারি বাঁচাতে Android রিমাইন্ডার কিছুটা দেরিতে দেখাতে পারে। আপনি পড়ুন বা না পড়ুন, বেছে নেওয়া রিমাইন্ডার প্রতিদিন আসবে।';

  @override
  String get notificationsDenied =>
      'নোটিফিকেশনের অনুমতি নেই। ফোনের সেটিংস থেকে চালু করুন।';

  @override
  String get backupTitle => 'ব্যাকআপ ও পুনরুদ্ধার';

  @override
  String get backupExplanation =>
      'আপনার প্রোফাইল ও পড়ার ইতিহাস একটি ফাইলে সংরক্ষণ করুন, পরে বা অন্য ফোনে ফিরিয়ে আনুন।';

  @override
  String get backupExport => 'ব্যাকআপ সংরক্ষণ করুন';

  @override
  String get backupImport => 'ব্যাকআপ থেকে ফিরিয়ে আনুন';

  @override
  String get backupPrivacy =>
      'ব্যাকআপ ফাইলটি এনক্রিপ্ট করা নয়। এতে আপনার নাম, উত্তর ও লেখা থাকে, তাই নিরাপদে রাখুন। কণ্ঠের রেকর্ডিং, রিমাইন্ডার ও ডিসপ্লে সেটিংস এতে থাকে না।';

  @override
  String get backupSaved => 'ব্যাকআপ সংরক্ষিত হয়েছে।';

  @override
  String get backupFailed =>
      'ব্যাকআপের কাজ সম্পন্ন হয়নি। আপনার তথ্য অপরিবর্তিত আছে।';

  @override
  String get backupNotABackup =>
      'এটি FluentPath-এর ব্যাকআপ ফাইল নয়। আপনার তথ্য অপরিবর্তিত আছে।';

  @override
  String get backupTooNew =>
      'এই ব্যাকআপটি অ্যাপের নতুন সংস্করণে তৈরি। আগে অ্যাপ আপডেট করুন।';

  @override
  String get backupDamaged =>
      'ব্যাকআপটি ক্ষতিগ্রস্ত, তাই ফিরিয়ে আনা হয়নি। আপনার তথ্য অপরিবর্তিত আছে।';

  @override
  String get restoreConfirmTitle => 'বর্তমান তথ্য প্রতিস্থাপন করবেন?';

  @override
  String restoreConfirmMessage(
    String names,
    String date,
    int lessons,
    int words,
  ) {
    return '$date তারিখের ব্যাকআপ ($names)। সম্পন্ন পাঠ: $lessons। রিভিউতে থাকা শব্দ: $words। অ্যাপের বর্তমান সব তথ্য প্রতিস্থাপিত হবে। এটি ফেরানো যাবে না।';
  }

  @override
  String get restoreAction => 'প্রতিস্থাপন করে ফিরিয়ে আনুন';

  @override
  String get restoreDone => 'আপনার ব্যাকআপ ফিরিয়ে আনা হয়েছে।';

  @override
  String lessonsCompletedOf(int done, int total) {
    return '$totalটির মধ্যে $doneটি পাঠ শেষ';
  }

  @override
  String get newsTitle => 'নিউজ পড়া';

  @override
  String get newsIntro =>
      'ইংরেজিতে আসল খবর পড়ুন। যেকোনো শব্দে ট্যাপ করলে বাংলা অর্থ ও বাক্যে ব্যবহারের নিয়ম দেখতে পাবেন।';

  @override
  String get newsNotice =>
      'খবর প্রতিটি প্রকাশকের নিজস্ব ওয়েবসাইট থেকে আসে এবং ইন্টারনেট লাগে। লেখাগুলো প্রকাশকদের।';

  @override
  String get newsBangladesh => 'বাংলাদেশ';

  @override
  String get newsInternational => 'আন্তর্জাতিক';

  @override
  String get newsOffline =>
      'ইন্টারনেট সংযোগ নেই। সংযোগ দিয়ে আবার চেষ্টা করুন।';

  @override
  String newsLoadFailed(String source) {
    return '$source সাড়া দেয়নি। আবার চেষ্টা করুন, অথবা অন্য সূত্র বেছে নিন।';
  }

  @override
  String get newsRefresh => 'রিফ্রেশ';

  @override
  String get newsOpenOriginal => 'মূল খবরটি খুলুন';

  @override
  String get newsShortText =>
      'শুধু নিউজ ফিডের ছোট লেখাটি পাওয়া গেছে। পুরো খবরের জন্য মূল খবরটি খুলুন।';

  @override
  String get newsTapHint => 'বাংলা অর্থ দেখতে শব্দে ট্যাপ করুন।';

  @override
  String newsFrom(String source) {
    return 'সূত্র: $source';
  }

  @override
  String get usageTitle => 'বাক্যে কীভাবে ব্যবহার করবেন';

  @override
  String get usageSourceNote => 'উদাহরণ বাক্য: Tatoeba (CC BY 2.0 FR)।';

  @override
  String get sentenceInArticle => 'এই খবরের বাক্যটি';

  @override
  String get translateSentence => 'বাংলা অনুবাদ দেখুন';

  @override
  String get sentenceTranslationNote => 'যন্ত্রের অনুবাদ, তাই ভুল হতে পারে।';

  @override
  String get sentenceTranslationFailed =>
      'এখন অনুবাদ পাওয়া যাচ্ছে না। পরে আবার চেষ্টা করুন।';

  @override
  String get moreOnline => 'আরও অর্থ ও উদাহরণ অনলাইনে';

  @override
  String get actionClose => 'বন্ধ করুন';
}

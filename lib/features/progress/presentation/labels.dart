import 'package:fluentpath/l10n/generated/app_localizations.dart';

String skillLabel(AppLocalizations l10n, String skill) => switch (skill) {
  'vocabulary' => l10n.skillVocabulary,
  'grammar' => l10n.skillGrammar,
  'reading' => l10n.skillReading,
  'writing' => l10n.skillWriting,
  'listening' => l10n.skillListening,
  'speaking' => l10n.skillSpeaking,
  _ => skill,
};

String achievementLabel(AppLocalizations l10n, String code) => switch (code) {
  'firstLesson' => l10n.badgeFirstLesson,
  'fiveLessons' => l10n.badgeFiveLessons,
  'streak3' => l10n.badgeStreak3,
  'streak7' => l10n.badgeStreak7,
  'words10' => l10n.badgeWords10,
  'mistakes5' => l10n.badgeMistakes5,
  _ => code,
};

import 'package:fluentpath/features/reminders/data/reminder_service.dart';
import 'package:fluentpath/features/reminders/domain/reminder_plan.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';

String reminderLabel(AppLocalizations l10n, ReminderCategory category) =>
    switch (category) {
      ReminderCategory.lesson => l10n.reminderLesson,
      ReminderCategory.vocabulary => l10n.reminderVocabulary,
      ReminderCategory.goal => l10n.reminderGoal,
      ReminderCategory.challenge => l10n.dailyChallenge,
      ReminderCategory.streak => l10n.reminderStreak,
    };

/// The notification text in the learner's language.
ReminderMessage reminderMessage(
  AppLocalizations l10n,
  ReminderCategory category,
) => ReminderMessage(reminderLabel(l10n, category), switch (category) {
  ReminderCategory.lesson => l10n.reminderLessonBody,
  ReminderCategory.vocabulary => l10n.reminderVocabularyBody,
  ReminderCategory.goal => l10n.reminderGoalBody,
  ReminderCategory.challenge => l10n.reminderChallengeBody,
  ReminderCategory.streak => l10n.reminderStreakBody,
});

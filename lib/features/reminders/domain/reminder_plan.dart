/// When reminders fire. Pure rules; scheduling is done elsewhere.
library;

enum ReminderCategory { lesson, vocabulary, goal, challenge, streak }

/// A time of day in minutes after midnight.
typedef DayMinute = int;

class ReminderSettings {
  const ReminderSettings({
    this.enabled = false,
    this.time = 19 * 60,
    this.categories = const {ReminderCategory.lesson},
    this.quietEnabled = true,
    this.quietStart = 22 * 60,
    this.quietEnd = 7 * 60,
  });

  final bool enabled;
  final DayMinute time;
  final Set<ReminderCategory> categories;
  final bool quietEnabled;
  final DayMinute quietStart;
  final DayMinute quietEnd;

  ReminderSettings copyWith({
    bool? enabled,
    DayMinute? time,
    Set<ReminderCategory>? categories,
    bool? quietEnabled,
    DayMinute? quietStart,
    DayMinute? quietEnd,
  }) => ReminderSettings(
    enabled: enabled ?? this.enabled,
    time: time ?? this.time,
    categories: categories ?? this.categories,
    quietEnabled: quietEnabled ?? this.quietEnabled,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
  );

  /// The start is inside quiet hours and the end is not. The range may cross
  /// midnight.
  bool isQuiet(DayMinute minute) {
    if (!quietEnabled || quietStart == quietEnd) return false;
    return quietStart < quietEnd
        ? minute >= quietStart && minute < quietEnd
        : minute >= quietStart || minute < quietEnd;
  }
}

class PlannedReminder {
  const PlannedReminder(this.category, this.time);

  final ReminderCategory category;
  final DayMinute time;
}

/// Minutes between reminders, so several do not arrive at once.
const int reminderSpacingMinutes = 30;

/// One daily reminder per chosen category, starting at the chosen time. A
/// reminder that would fall in quiet hours moves to when they end.
List<PlannedReminder> planReminders(ReminderSettings settings) {
  if (!settings.enabled) return const [];
  final result = <PlannedReminder>[];
  final taken = <DayMinute>{};
  var next = settings.time;
  for (final category in ReminderCategory.values) {
    if (!settings.categories.contains(category)) continue;
    var time = next % (24 * 60);
    if (settings.isQuiet(time)) time = settings.quietEnd;
    while (taken.contains(time)) {
      time = (time + reminderSpacingMinutes) % (24 * 60);
    }
    taken.add(time);
    result.add(PlannedReminder(category, time));
    next += reminderSpacingMinutes;
  }
  return result;
}

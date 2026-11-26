/// Pure rules for study time, streaks, level progression and XP.
library;

/// The learner's calendar day as `YYYY-MM-DD`.
String localDateKey(DateTime time) {
  final local = time.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${local.year}-${two(local.month)}-${two(local.day)}';
}

/// Whole calendar days from [from] to [to]; unaffected by daylight saving.
int daysBetween(String from, String to) =>
    DateTime.parse('${to}T00:00:00Z')
        .difference(DateTime.parse('${from}T00:00:00Z'))
        .inDays;

class Streak {
  const Streak({this.current = 0, this.longest = 0, this.lastActiveDate});

  final int current;
  final int longest;
  final String? lastActiveDate;

  /// Records meaningful activity on [today].
  Streak recordActivity(String today) {
    final last = lastActiveDate;
    if (last != null) {
      final gap = daysBetween(last, today);
      // Same day, or the clock moved backwards: nothing changes.
      if (gap <= 0) return this;
      if (gap == 1) return _next(current + 1, today);
    }
    return _next(1, today);
  }

  Streak _next(int days, String today) => Streak(
    current: days,
    longest: days > longest ? days : longest,
    lastActiveDate: today,
  );

  /// The streak to show on [today]: zero once a whole day has been missed.
  int visibleOn(String today) {
    final last = lastActiveDate;
    return last == null || daysBetween(last, today) > 1 ? 0 : current;
  }
}

/// Study time that counts. A screen left open is capped, and very short visits
/// are ignored.
abstract final class StudyTime {
  static const int minimumSeconds = 5;
  static const int maximumSecondsPerSession = 30 * 60;

  static int countable(Duration elapsed) {
    final seconds = elapsed.inSeconds;
    if (seconds < minimumSeconds) return 0;
    return seconds > maximumSecondsPerSession
        ? maximumSecondsPerSession
        : seconds;
  }
}

const int lessonPassPercent = 70;

/// Moving up needs demonstrated performance: every lesson in the level passed,
/// with a high average assessment score.
abstract final class LevelProgression {
  static const int requiredAveragePercent = 80;
  static const List<String> levels = ['A0', 'A1', 'A2', 'B1', 'B2', 'C1'];

  /// [bestScores] has one entry per lesson in the level; null means not yet
  /// completed.
  static bool canAdvance(List<int?> bestScores) {
    if (bestScores.isEmpty) return false;
    var total = 0;
    for (final score in bestScores) {
      if (score == null || score < lessonPassPercent) return false;
      total += score;
    }
    return total / bestScores.length >= requiredAveragePercent;
  }

  static String? nextLevel(String code) {
    final index = levels.indexOf(code);
    return index < 0 || index == levels.length - 1 ? null : levels[index + 1];
  }

  /// Learners may open their own level and everything below it.
  static bool isUnlocked(String level, String learnerLevel) =>
      levels.indexOf(level) <= levels.indexOf(learnerLevel);
}

/// XP rewards firsts. Each reward has a source key that can be earned once.
abstract final class XpRules {
  static const int lessonCompleted = 50;
  static const int mistakeResolved = 10;
  static const int dailyGoalMet = 20;
  static const int dailyChallenge = 30;
}

class Achievement {
  const Achievement(this.code, this.isEarned);

  final String code;
  final bool Function(LearnerTotals totals) isEarned;
}

class LearnerTotals {
  const LearnerTotals({
    this.lessonsCompleted = 0,
    this.longestStreak = 0,
    this.wordsReviewed = 0,
    this.mistakesResolved = 0,
  });

  final int lessonsCompleted;
  final int longestStreak;
  final int wordsReviewed;
  final int mistakesResolved;
}

final List<Achievement> achievements = [
  Achievement('firstLesson', (t) => t.lessonsCompleted >= 1),
  Achievement('fiveLessons', (t) => t.lessonsCompleted >= 5),
  Achievement('streak3', (t) => t.longestStreak >= 3),
  Achievement('streak7', (t) => t.longestStreak >= 7),
  Achievement('words10', (t) => t.wordsReviewed >= 10),
  Achievement('mistakes5', (t) => t.mistakesResolved >= 5),
];

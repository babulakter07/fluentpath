enum LearningGoal {
  everydayConversation,
  study,
  jobSearch,
  technologyCareer,
  workplace,
  speakingConfidence,
}

class LearnerProfile {
  const LearnerProfile({
    required this.id,
    required this.displayName,
    required this.levelCode,
    required this.dailyStudyMinutes,
    required this.goals,
    required this.isActive,
    required this.createdAt,
  });

  final int id;
  final String displayName;
  final String levelCode;
  final int dailyStudyMinutes;
  final Set<LearningGoal> goals;
  final bool isActive;

  /// UTC.
  final DateTime createdAt;
}

class NewLearnerProfile {
  const NewLearnerProfile({
    required this.displayName,
    required this.levelCode,
    required this.dailyStudyMinutes,
    required this.goals,
  });

  static const int maxNameLength = 50;
  static const int minDailyMinutes = 5;
  static const int maxDailyMinutes = 180;

  final String displayName;
  final String levelCode;
  final int dailyStudyMinutes;
  final Set<LearningGoal> goals;

  Set<ProfileProblem> validate() {
    final name = displayName.trim();
    return {
      if (name.isEmpty || name.runes.length > maxNameLength)
        ProfileProblem.invalidName,
      if (dailyStudyMinutes < minDailyMinutes ||
          dailyStudyMinutes > maxDailyMinutes)
        ProfileProblem.invalidDailyMinutes,
      if (goals.isEmpty) ProfileProblem.noGoal,
    };
  }
}

enum ProfileProblem { invalidName, invalidDailyMinutes, noGoal }

class InvalidProfile implements Exception {
  const InvalidProfile(this.problems);

  final Set<ProfileProblem> problems;

  @override
  String toString() => 'Invalid profile: $problems';
}

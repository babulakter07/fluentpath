import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/profile/domain/learner_profile.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const List<int> dailyMinuteChoices = [5, 10, 15, 20, 30, 45];

String goalLabel(AppLocalizations l10n, LearningGoal goal) => switch (goal) {
  LearningGoal.everydayConversation => l10n.goalEveryday,
  LearningGoal.study => l10n.goalStudy,
  LearningGoal.jobSearch => l10n.goalJob,
  LearningGoal.technologyCareer => l10n.goalTech,
  LearningGoal.workplace => l10n.goalWork,
  LearningGoal.speakingConfidence => l10n.goalSpeaking,
};

class GoalPicker extends StatelessWidget {
  const GoalPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final Set<LearningGoal> selected;
  final ValueChanged<Set<LearningGoal>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final goal in LearningGoal.values)
          CheckboxListTile(
            value: selected.contains(goal),
            title: Text(goalLabel(l10n, goal)),
            onChanged: (checked) => onChanged(
              checked == true
                  ? {...selected, goal}
                  : selected.difference({goal}),
            ),
          ),
      ],
    );
  }
}

class DailyTimePicker extends StatelessWidget {
  const DailyTimePicker({
    required this.minutes,
    required this.onChanged,
    super.key,
  });

  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        for (final choice in dailyMinuteChoices)
          ChoiceChip(
            label: Text(l10n.minutesValue(choice)),
            selected: choice == minutes,
            onSelected: (_) => onChanged(choice),
          ),
      ],
    );
  }
}

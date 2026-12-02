import 'package:fluentpath/core/design_system/design_system.dart';
import 'package:fluentpath/features/reminders/data/reminder_service.dart';
import 'package:fluentpath/features/reminders/domain/reminder_plan.dart';
import 'package:fluentpath/features/reminders/presentation/reminder_messages.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final _reminderSettingsProvider = FutureProvider.autoDispose<ReminderSettings>(
  (ref) => ref.watch(reminderServiceProvider).load(),
);

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  bool _busy = false;

  Future<void> _apply(ReminderSettings settings) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final allowed = await ref
          .read(reminderServiceProvider)
          .apply(settings, (category) => reminderMessage(l10n, category));
      if (!allowed) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.notificationsDenied)),
        );
      }
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsSaveError)));
    }
    if (!mounted) return;
    ref.invalidate(_reminderSettingsProvider);
    setState(() => _busy = false);
  }

  Widget _timeTile(String title, int minutes, ValueChanged<int> onChanged) {
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return ListTile(
      title: Text(title),
      trailing: Text(time.format(context)),
      onTap: () async {
        final chosen = await showTimePicker(
          context: context,
          initialTime: time,
        );
        if (chosen != null) onChanged(chosen.hour * 60 + chosen.minute);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.remindersTitle)),
      body: AppAsyncView(
        value: ref.watch(_reminderSettingsProvider),
        onRetry: () => ref.invalidate(_reminderSettingsProvider),
        builder: (settings) => AbsorbPointer(
          absorbing: _busy,
          child: AppPage(
            children: [
              SwitchListTile(
                title: Text(l10n.remindersEnable),
                value: settings.enabled,
                onChanged: (value) => _apply(settings.copyWith(enabled: value)),
              ),
              if (settings.enabled) ...[
                _timeTile(
                  l10n.reminderTime,
                  settings.time,
                  (value) => _apply(settings.copyWith(time: value)),
                ),
                AppSectionTitle(l10n.reminderCategories),
                for (final category in ReminderCategory.values)
                  CheckboxListTile(
                    title: Text(reminderLabel(l10n, category)),
                    value: settings.categories.contains(category),
                    onChanged: (value) => _apply(
                      settings.copyWith(
                        categories: value == true
                            ? {...settings.categories, category}
                            : settings.categories.difference({category}),
                      ),
                    ),
                  ),
                AppSectionTitle(l10n.quietHours),
                SwitchListTile(
                  title: Text(l10n.quietHoursEnable),
                  value: settings.quietEnabled,
                  onChanged: (value) =>
                      _apply(settings.copyWith(quietEnabled: value)),
                ),
                if (settings.quietEnabled) ...[
                  _timeTile(
                    l10n.quietFrom,
                    settings.quietStart,
                    (value) => _apply(settings.copyWith(quietStart: value)),
                  ),
                  _timeTile(
                    l10n.quietTo,
                    settings.quietEnd,
                    (value) => _apply(settings.copyWith(quietEnd: value)),
                  ),
                ],
              ],
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.remindersNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

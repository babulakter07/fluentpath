import 'dart:async';

import 'package:fluentpath/core/state/learner_data_revision.dart';
import 'package:fluentpath/features/profile/presentation/active_profile.dart';
import 'package:fluentpath/features/progress/domain/study_rules.dart';
import 'package:fluentpath/features/reminders/data/reminder_service.dart';
import 'package:fluentpath/features/reminders/presentation/reminder_messages.dart';
import 'package:fluentpath/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps what depends on the date or the device correct while the app stays in
/// memory: today's figures after midnight, and the scheduled reminders.
class AppLifecycleSync extends ConsumerStatefulWidget {
  const AppLifecycleSync({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppLifecycleSync> createState() => _AppLifecycleSyncState();
}

class _AppLifecycleSyncState extends ConsumerState<AppLifecycleSync> {
  late final AppLifecycleListener _listener;
  String _day = localDateKey(DateTime.now());
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onShow: _onShow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Also runs on first build, which covers app start.
    final locale = Localizations.localeOf(context);
    if (locale == _locale) return;
    _locale = locale;
    unawaited(_syncReminders());
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  void _onShow() {
    final today = localDateKey(DateTime.now());
    if (today != _day) {
      _day = today;
      ref.read(learnerDataRevisionProvider.notifier).bump();
    }
    unawaited(_syncReminders());
  }

  Future<void> _syncReminders() async {
    final l10n = AppLocalizations.of(context);
    final service = ref.read(reminderServiceProvider);
    try {
      final profile = await ref.read(activeProfileProvider.future);
      if (profile != null) {
        await service.refresh((category) => reminderMessage(l10n, category));
        return;
      }
      // The profile was deleted, so its reminders must stop.
      final settings = await service.load();
      if (settings.enabled) {
        await service.apply(
          settings.copyWith(enabled: false),
          (category) => reminderMessage(l10n, category),
        );
      }
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeProfileProvider, (previous, next) {
      if (previous?.value != null && next.hasValue && next.value == null) {
        unawaited(_syncReminders());
      }
    });
    return widget.child;
  }
}

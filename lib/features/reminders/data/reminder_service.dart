import 'package:fluentpath/features/reminders/domain/reminder_plan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
// The full database: the smaller one lacks zones such as Asia/Kuala_Lumpur.
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The text of one notification, already in the learner's language.
class ReminderMessage {
  const ReminderMessage(this.title, this.body);

  final String title;
  final String body;
}

/// Stores reminder choices and schedules them on the device. Reminders are a
/// device preference, so they are not part of a backup.
abstract interface class ReminderService {
  Future<ReminderSettings> load();

  /// Saves and reschedules. False if the notification permission was refused,
  /// in which case nothing is saved.
  Future<bool> apply(
    ReminderSettings settings,
    ReminderMessage Function(ReminderCategory category) message,
  );

  /// Schedules saved reminders again, without asking for permission. Android
  /// drops alarms when an app is force-stopped, and the timezone or language
  /// may have changed.
  Future<void> refresh(
    ReminderMessage Function(ReminderCategory category) message,
  );
}

/// The next time a daily reminder is due. The next day is built from calendar
/// fields because adding 24 hours moves the time across a DST change.
tz.TZDateTime nextOccurrence(tz.TZDateTime now, int minuteOfDay) {
  tz.TZDateTime on(int day) => tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    day,
    minuteOfDay ~/ 60,
    minuteOfDay % 60,
  );
  final today = on(now.day);
  return today.isAfter(now) ? today : on(now.day + 1);
}

class DeviceReminderService implements ReminderService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  bool _ready = false;

  /// Scheduling runs one at a time, so two changes cannot interleave.
  Future<void> _queue = Future.value();

  Future<T> _inTurn<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  static const String _prefix = 'reminders.';

  Future<void> _prepare() async {
    if (!_ready) tz_data.initializeTimeZones();
    // Read every time because the learner may have travelled. An unknown zone
    // throws: an error is better than a reminder at the wrong hour.
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  Future<bool> _requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<ReminderSettings> load() async {
    const defaults = ReminderSettings();
    final categories = await _preferences.getStringList('${_prefix}categories');
    return ReminderSettings(
      enabled: await _preferences.getBool('${_prefix}enabled') ?? false,
      time: await _preferences.getInt('${_prefix}time') ?? defaults.time,
      categories: categories == null
          ? defaults.categories
          : {
              for (final name in categories)
                ?ReminderCategory.values.asNameMap()[name],
            },
      quietEnabled:
          await _preferences.getBool('${_prefix}quiet') ??
          defaults.quietEnabled,
      quietStart:
          await _preferences.getInt('${_prefix}quietStart') ??
          defaults.quietStart,
      quietEnd:
          await _preferences.getInt('${_prefix}quietEnd') ?? defaults.quietEnd,
    );
  }

  @override
  Future<bool> apply(
    ReminderSettings settings,
    ReminderMessage Function(ReminderCategory category) message,
  ) => _inTurn(() async {
    await _prepare();
    if (settings.enabled && !await _requestPermission()) return false;
    await _schedule(settings, message);
    await _preferences.setBool('${_prefix}enabled', settings.enabled);
    await _preferences.setInt('${_prefix}time', settings.time);
    await _preferences.setStringList('${_prefix}categories', [
      for (final category in settings.categories) category.name,
    ]);
    await _preferences.setBool('${_prefix}quiet', settings.quietEnabled);
    await _preferences.setInt('${_prefix}quietStart', settings.quietStart);
    await _preferences.setInt('${_prefix}quietEnd', settings.quietEnd);
    return true;
  });

  @override
  Future<void> refresh(
    ReminderMessage Function(ReminderCategory category) message,
  ) => _inTurn(() async {
    final settings = await load();
    if (!settings.enabled) return;
    await _prepare();
    await _schedule(settings, message);
  });

  Future<void> _schedule(
    ReminderSettings settings,
    ReminderMessage Function(ReminderCategory category) message,
  ) async {
    await _plugin.cancelAll();
    for (final reminder in planReminders(settings)) {
      final text = message(reminder.category);
      await _plugin.zonedSchedule(
        id: reminder.category.index,
        title: text.title,
        body: text.body,
        scheduledDate: nextOccurrence(
          tz.TZDateTime.now(tz.local),
          reminder.time,
        ),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'study_reminders',
            'Study reminders',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        // Inexact needs no special alarm permission and saves battery.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        // Repeats daily at the same time.
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }
}

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => DeviceReminderService(),
);

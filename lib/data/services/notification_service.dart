import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/utils/date_utils.dart';
import '../../prediction/prediction_models.dart';

class ScheduledReminderPlan {
  const ScheduledReminderPlan({
    required this.id,
    required this.daysBefore,
    required this.scheduledDate,
    required this.body,
  });

  final int id;
  final int daysBefore;
  final DateTime scheduledDate;
  final String body;
}

/// Schedules daily local reminders for the 3 days preceding a predicted period.
/// Each notification reads: "Your period will arrive after {number} days."
class PeriodNotificationService {
  PeriodNotificationService([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String _channelId = 'flora_period_reminders';
  static const String _channelName = 'Period Reminders';
  static const String _channelDescription =
      'Daily reminders 3 days before your predicted period start date.';

  static const List<int> reminderIds = [1001, 1002, 1003];

  /// Pure helper computing the upcoming reminder schedule (used by both
  /// platform scheduling and unit tests).
  static List<ScheduledReminderPlan> buildReminderPlans({
    required DateTime? predictedNextPeriodDate,
    DateTime? now,
  }) {
    if (predictedNextPeriodDate == null) return const [];

    final current = now ?? DateTime.now();
    final today = FloraDateUtils.dateOnly(current);
    final plans = <ScheduledReminderPlan>[];

    for (final daysBefore in [3, 2, 1]) {
      final targetDay = FloraDateUtils.addDays(
        FloraDateUtils.dateOnly(predictedNextPeriodDate),
        -daysBefore,
      );
      if (FloraDateUtils.daysBetween(today, targetDay) < 0) {
        continue;
      }

      // Schedule at 09:00 AM local calendar time (or 1 minute ahead if today after 09:00).
      var fireTime = DateTime(
        targetDay.year,
        targetDay.month,
        targetDay.day,
        9,
        0,
      );
      if (FloraDateUtils.isSameDay(targetDay, today) &&
          !fireTime.isAfter(current)) {
        fireTime = current.add(const Duration(minutes: 1));
      }

      plans.add(
        ScheduledReminderPlan(
          id: 1000 + daysBefore,
          daysBefore: daysBefore,
          scheduledDate: fireTime,
          body: 'Your period will arrive after $daysBefore days.',
        ),
      );
    }

    return plans;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    if (kIsWeb) {
      _initialized = true;
      return;
    }

    try {
      tz_data.initializeTimeZones();
      _configureLocalTimeZone();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const windowsInit = WindowsInitializationSettings(
        appName: 'Flora',
        appUserModelId: 'com.flora.flora',
        guid: 'a8e6c7b4-3f1d-4d8e-9b2a-7c4e5f1a9032',
        groupName: 'flora_reminders',
      );
      const settings = InitializationSettings(
        android: androidInit,
        windows: windowsInit,
      );

      await _plugin.initialize(settings: settings);

      if (Platform.isAndroid) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
    } on MissingPluginException {
      // Headless unit/widget test environments without platform channels.
    } on UnimplementedError {
      // No-op on unsupported test bindings.
    } catch (_) {
      // Never block app startup if OS notification setup fails.
    }
    _initialized = true;
  }

  Future<void> syncPeriodReminders(PredictionResult prediction) async {
    await initialize();
    if (kIsWeb) return;

    try {
      for (final id in reminderIds) {
        try {
          await _plugin.cancel(id: id);
        } catch (_) {}
      }

      if (prediction.insufficientData ||
          prediction.predictedNextPeriodDate == null) {
        return;
      }

      final plans = buildReminderPlans(
        predictedNextPeriodDate: prediction.predictedNextPeriodDate,
      );
      if (plans.isEmpty) return;

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        windows: WindowsNotificationDetails(),
      );

      for (final plan in plans) {
        final tzDate = tz.TZDateTime.from(plan.scheduledDate, tz.local);
        await _plugin.zonedSchedule(
          id: plan.id,
          title: 'Flora Period Reminder',
          body: plan.body,
          scheduledDate: tzDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } on MissingPluginException {
      // Headless test environment.
    } on UnimplementedError {
      // Platform test environment.
    } catch (_) {
      // Never fail database writes due to notification scheduling.
    }
  }

  Future<void> showTestReminder({int daysRemaining = 3}) async {
    await initialize();
    if (kIsWeb) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      windows: WindowsNotificationDetails(),
    );

    await _plugin.show(
      id: 1099,
      title: 'Flora Period Reminder',
      body: 'Your period will arrive after $daysRemaining days.',
      notificationDetails: details,
    );
  }

  void _configureLocalTimeZone() {
    final targetOffset = DateTime.now().timeZoneOffset;
    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.currentTimeZone.offset == targetOffset) {
        tz.setLocalLocation(location);
        return;
      }
    }
    tz.setLocalLocation(tz.UTC);
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'reminder_device.dart';
import 'reminder_rules.dart';

ReminderDevice makeReminderDevice() =>
    defaultTargetPlatform == TargetPlatform.android
    ? PhoneReminders()
    : const NoReminderDevice();

/// Reminders made and kept by the phone itself. Nothing leaves it.
class PhoneReminders implements ReminderDevice {
  PhoneReminders();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<String>.broadcast();

  late final Future<void> _ready = _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    ),
    onDidReceiveNotificationResponse: (tap) {
      if (tap.payload case final payload?) _taps.add(payload);
    },
  );

  AndroidFlutterLocalNotificationsPlugin get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()!;

  @override
  bool get available => true;

  /// Android does not tell "never asked" from "refused". The records remember
  /// whether we asked.
  @override
  Future<ReminderPermission> permission() async {
    await _ready;
    return await _android.areNotificationsEnabled() ?? false
        ? ReminderPermission.allowed
        : ReminderPermission.notAsked;
  }

  @override
  Future<bool> turnOn() async {
    try {
      await _ready;
      return await _android.requestNotificationsPermission() ?? false;
    } on Object {
      throw const ReminderFailed();
    }
  }

  @override
  Future<void> turnOff() async {
    await _ready;
    await _plugin.cancelAll();
  }

  @override
  Future<void> Function()? get openSettings => () async {
    await _ready;
    await _plugin.openAppNotificationSettings();
  };

  @override
  Future<void> sync(List<Reminder> wanted, {required Set<String> open}) async {
    await _ready;
    final waiting = {
      for (final one in await _plugin.pendingNotificationRequests())
        one.id: one.payload,
    };
    final changes = reminderChanges(wanted, waiting);
    for (final id in changes.remove) {
      await _plugin.cancel(id: id);
      waiting.remove(id);
    }
    // One that is on the screen says nothing true any more once its visit was
    // logged, moved or cancelled.
    for (final shown in await _plugin.getActiveNotifications()) {
      final (id, plan) = (shown.id, shown.tag);
      if (id != null && plan != null && !open.contains(plan)) {
        await _plugin.cancel(id: id, tag: plan);
      }
    }
    for (final reminder in changes.add) {
      // Its moment may have passed since it was planned. The plugin refuses such
      // a one, and the reminders after it would be lost too.
      if (!reminder.at.isAfter(DateTime.now())) continue;
      var id = numberFor(reminder.payload);
      while (waiting.containsKey(id)) {
        id = (id + 1) & 0x3fffffff;
      }
      waiting[id] = reminder.payload;
      await _plugin.zonedSchedule(
        id: id,
        title: reminder.title,
        body: reminder.body,
        payload: reminder.payload,
        // A moment, not a time on the wall: that was worked out already.
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'visits',
            'Visits',
            channelDescription: 'Before a planned visit, and after it',
            category: AndroidNotificationCategory.reminder,
            // A locked phone that hides private content hides the name too.
            visibility: NotificationVisibility.private,
            tag: reminder.plan,
          ),
        ),
        // Needs no special permission. The phone may be some minutes late.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Stream<String> get tapped async* {
    await _ready;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final payload = launch?.notificationResponse?.payload;
    if (payload != null && (launch?.didNotificationLaunchApp ?? false)) {
      yield payload;
    }
    yield* _taps.stream;
  }
}

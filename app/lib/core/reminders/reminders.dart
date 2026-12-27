import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/records.dart';
import '../data/drift_records.dart';
import '../data/plans.dart';
import '../routing/routes.dart';
import 'reminder_device.dart';
import 'reminder_rules.dart';

export 'reminder_device.dart';
export 'reminder_rules.dart';

/// Set in `main`. Without it there are no reminders, as in most tests.
final reminderDeviceProvider = Provider<ReminderDevice>(
  (ref) => const NoReminderDevice(),
);

final reminderChoicesProvider = StreamProvider<ReminderChoices>((ref) async* {
  final records = await ref.watch(localRecordsProvider.future);
  yield* records.watchReminderChoices();
});

enum RemindersState {
  /// This device or this build has none, so offer nothing.
  unavailable,
  off,

  /// The phone or browser refuses. Only its own settings can change that.
  blocked,
  on,
}

/// Whether reminders will arrive. Today shows "Turn on reminders" when
/// [RemindersState.off]. No value while the records are opening.
final remindersStateProvider = StreamProvider<RemindersState>((ref) async* {
  final device = ref.watch(reminderDeviceProvider);
  if (!device.available) {
    yield RemindersState.unavailable;
    return;
  }
  // Asked for again when the app comes back: settings may have changed.
  final back = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(back.dispose);
  final choices = await ref.watch(reminderChoicesProvider.future);
  yield switch ((await device.permission(), choices.wanted)) {
    (ReminderPermission.blocked, _) => RemindersState.blocked,
    (_, false) => RemindersState.off,
    (ReminderPermission.allowed, true) => RemindersState.on,
    (ReminderPermission.notAsked, true) => RemindersState.blocked,
  };
});

/// Turns reminders on after the reader said so. False when the phone refused.
/// Throws [ReminderFailed] when it could not be done now.
Future<bool> turnOnReminders(ProviderContainer container) async {
  final device = container.read(reminderDeviceProvider);
  final allowed = await device.turnOn();
  final records = await container.read(localRecordsProvider.future);
  await records.saveReminderChoice(wanted: true, asked: true);
  container.invalidate(remindersStateProvider);
  return allowed;
}

Future<void> turnOffReminders(ProviderContainer container) async {
  final records = await container.read(localRecordsProvider.future);
  await records.saveReminderChoice(wanted: false);
  await container.read(reminderDeviceProvider).turnOff();
}

/// Keeps the scheduled reminders the same as the plans: when a plan, a person
/// or a choice changes, at the start, and when the app comes back, because the
/// time zone or the clock may have changed. The only place that schedules.
final reminderKeeperProvider = Provider<void>((ref) {
  final device = ref.watch(reminderDeviceProvider);
  if (!device.available) return;
  (ReminderChoices, List<PlanToRemember>)? latest;
  var running = false;
  var again = false;

  Future<void> run() async {
    if (running) {
      again = true;
      return;
    }
    running = true;
    do {
      again = false;
      final (choices, plans) = latest!;
      final state = ref.read(remindersStateProvider).value;
      // Not known yet: leave what is scheduled alone.
      if (state == null) break;
      try {
        await device.sync(
          state == RemindersState.on
              ? wantedReminders(
                  plans: plans,
                  choices: choices,
                  now: ref.read(clockProvider)(),
                  clock24: WidgetsBinding
                      .instance
                      .platformDispatcher
                      .alwaysUse24HourFormat,
                )
              : const [],
          open: {for (final plan in plans) plan.id},
        );
      } on Object {
        // Tried again with the next change, and each time the app opens.
      }
    } while (again && ref.mounted);
    running = false;
  }

  void poke() {
    if (latest != null && ref.mounted) unawaited(run());
  }

  ref
    ..listen(remindersStateProvider, (_, _) => poke())
    ..listen(_plansProvider, (_, next) {
      if (next.value case final value?) {
        latest = value;
        poke();
      }
    }, fireImmediately: true);
  final back = AppLifecycleListener(onResume: poke);
  ref.onDispose(back.dispose);
});

final _plansProvider = StreamProvider<(ReminderChoices, List<PlanToRemember>)>((
  ref,
) async* {
  final records = await ref.watch(localRecordsProvider.future);
  yield* records.watchReminders();
});

/// The screens to open for reminders that were tapped.
final tappedReminderProvider = StreamProvider<String>(
  (ref) => ref
      .watch(reminderDeviceProvider)
      .tapped
      .map(routeOfReminder)
      .where((route) => route != null)
      .cast<String>(),
);

/// Null for a payload that is not ours.
String? routeOfReminder(String payload) => switch (payload.split('|')) {
  [_, _, _, 'today', _] => Routes.today,
  [_, _, _, 'person', final id] when id.isNotEmpty => Routes.person(id),
  [_, _, _, 'logVisit', final id] when id.isNotEmpty => Routes.logVisit(id),
  _ => null,
};

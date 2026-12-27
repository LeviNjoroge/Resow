import 'dart:async';

import 'package:resow/core/reminders/reminders.dart';

/// A phone that remembers what it was asked to schedule.
class FakeReminders implements ReminderDevice {
  FakeReminders({
    this.available = true,
    this.state = ReminderPermission.notAsked,
    this.answer = true,
  });

  @override
  bool available;
  ReminderPermission state;

  /// What the reader answers when the phone asks. Null fails.
  bool? answer;
  var asked = 0;
  var openedSettings = 0;
  var failSync = false;

  /// By payload, as on a phone. Never cleared by the test itself.
  final scheduled = <String, Reminder>{};
  final syncs = <int>[];
  final taps = StreamController<String>.broadcast();

  List<Reminder> get waiting =>
      scheduled.values.toList()..sort((a, b) => a.at.compareTo(b.at));

  @override
  Future<ReminderPermission> permission() async => state;

  @override
  Future<bool> turnOn() async {
    asked++;
    final answer = this.answer;
    if (answer == null) throw const ReminderFailed();
    state = answer ? ReminderPermission.allowed : ReminderPermission.blocked;
    return answer;
  }

  @override
  Future<void> turnOff() async => scheduled.clear();

  @override
  Future<void> Function()? get openSettings =>
      () async => openedSettings++;

  @override
  Future<void> sync(List<Reminder> wanted, {required Set<String> open}) async {
    if (failSync) throw const ReminderFailed();
    syncs.add(wanted.length);
    scheduled
      ..clear()
      ..addEntries([for (final r in wanted) MapEntry(r.payload, r)]);
  }

  @override
  Stream<String> get tapped => taps.stream;
}

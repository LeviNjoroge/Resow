/// Which reminders there should be, and their words. Nothing here asks the
/// phone anything, so every rule can be tested.
library;

import '../../features/when.dart';
import '../data/plans.dart';

/// More than anyone plans, and well under the 500 alarms some phones allow.
const mostReminders = 200;

enum ReminderOpens { today, person, logVisit }

class Reminder {
  const Reminder({
    required this.key,
    required this.at,
    required this.title,
    required this.body,
    required this.personId,
    required this.opens,
  });

  /// The plan's random id and which of its reminders this is. The same
  /// reminder has the same key each time it is worked out.
  final String key;
  final DateTime at;
  final String title;
  final String body;
  final String personId;
  final ReminderOpens opens;

  /// The random id of the plan.
  String get plan => key.split('/').first;

  /// Kept with the scheduled reminder. Tells whether it is still the right one
  /// and what to open. Holds a number made from the words, never the words.
  String get payload =>
      '$key|${at.millisecondsSinceEpoch}|${numberFor('$title\n$body')}|'
      '${opens.name}|$personId';
}

/// A positive number below 2^30, the same on every device and every run. Only
/// for telling things apart, never for keeping something secret.
int numberFor(String text) =>
    text.codeUnits.fold(7, (hash, unit) => (hash * 31 + unit) & 0x3fffffff);

/// Every reminder that should come after [now], soonest first.
///
/// A visit is at a time on the wall, so 2:00 pm stays 2:00 pm when the phone
/// moves to another time zone. "1 day before" is the same time on the day
/// before, also when the clocks change that night; hours are real hours.
List<Reminder> wantedReminders({
  required List<PlanToRemember> plans,
  required ReminderChoices choices,
  required DateTime now,
  bool clock24 = false,

  /// A moment on this phone's wall clock. Tests give another place's.
  DateTime Function(int year, int month, int day, int hour, int minute)? wall,
}) {
  final at = wall ?? DateTime.new;
  final all = <Reminder>[];
  for (final plan in plans) {
    final s = plan.slot;
    final visit = at(s.year, s.month, s.day, s.hour, s.minute);
    void add(String part, DateTime moment, ReminderOpens opens) {
      if (!moment.isAfter(now)) return;
      final words = opens == ReminderOpens.logVisit
          ? _nudgeWords(plan, choices.showNames)
          : _visitWords(plan, choices.showNames, moment, clock24);
      all.add(
        Reminder(
          key: '${plan.id}/$part',
          at: moment,
          title: words.$1,
          body: words.$2,
          personId: plan.personId,
          opens: opens,
        ),
      );
    }

    for (final minutes in {...plan.before ?? choices.before}) {
      const day = ReminderChoices.oneDay;
      final moment = minutes % day == 0
          ? at(s.year, s.month, s.day - minutes ~/ day, s.hour, s.minute)
          : visit.subtract(Duration(minutes: minutes));
      add(
        '$minutes',
        moment,
        choices.showNames ? ReminderOpens.person : ReminderOpens.today,
      );
    }
    add(
      'log',
      visit.add(Duration(minutes: plan.nudgeAfter ?? choices.nudgeAfter)),
      ReminderOpens.logVisit,
    );
  }
  all.sort((a, b) {
    final byTime = a.at.compareTo(b.at);
    return byTime != 0 ? byTime : a.key.compareTo(b.key);
  });
  return all.take(mostReminders).toList();
}

(String, String) _visitWords(
  PlanToRemember plan,
  bool showName,
  DateTime moment,
  bool clock24,
) {
  final today = DateTime.utc(moment.year, moment.month, moment.day);
  final when = When(now: moment, clock24: clock24);
  final day = plan.slot.dayUtc.difference(today).inDays == 1
      ? 'Tomorrow, ${when.slotTime(plan.slot)}'
      : when.planned(plan.slot);
  return (
    showName
        ? 'Time to resow with ${shortName(plan.name)}'
        : 'You have a visit planned',
    day,
  );
}

(String, String) _nudgeWords(PlanToRemember plan, bool showName) => (
  showName ? 'Did you visit ${shortName(plan.name)}?' : 'Did you visit?',
  'Log it while it is fresh.',
);

/// "Mary" for "Mary Wanjiru" and for "Mary, green door", but all of "Mama Njeri
/// at the fruit stall" and "Blue gate", where one word would say little.
String shortName(String name) {
  final start = name.split(',').first.trim();
  final words = start.split(RegExp(r'\s+'));
  final isName = RegExp(r"^\p{Lu}[\p{L}'’-]*$", unicode: true);
  final whole =
      words.length > 3 ||
      !words.every(isName.hasMatch) ||
      _titles.contains(words.first);
  if (!whole) return words.first;
  return start.isEmpty ? name.trim() : start;
}

const _titles = {
  'Mr', 'Mrs', 'Ms', 'Miss', 'Dr', 'Mama', 'Baba', 'Mzee', 'Uncle', //
  'Aunt', 'Auntie', 'Grandma', 'Grandpa', 'Old', 'The',
};

/// What to add and what to take away, given what is [scheduled] by payload.
({List<Reminder> add, List<int> remove}) reminderChanges(
  List<Reminder> wanted,
  Map<int, String?> scheduled,
) {
  final missing = {for (final reminder in wanted) reminder.payload: reminder};
  final remove = <int>[];
  for (final MapEntry(key: id, value: payload) in scheduled.entries) {
    if (missing.remove(payload) == null) remove.add(id);
  }
  return (add: missing.values.toList(), remove: remove);
}

/// "1 day and 1 hour before", or "None".
String beforeWords(List<int> minutes) {
  if (minutes.isEmpty) return 'None';
  final words = [for (final m in minutes) lengthWords(m)];
  final last = words.removeLast();
  return words.isEmpty
      ? '$last before'
      : '${words.join(', ')} and $last before';
}

/// "1 day", "2 hours" or "30 minutes", without a break inside.
String lengthWords(int minutes) {
  final (count, unit) = switch (minutes) {
    > 0 when minutes % (7 * 24 * 60) == 0 => (minutes ~/ (7 * 24 * 60), 'week'),
    > 0 when minutes % (24 * 60) == 0 => (minutes ~/ (24 * 60), 'day'),
    > 0 when minutes % 60 == 0 => (minutes ~/ 60, 'hour'),
    _ => (minutes, 'minute'),
  };
  return '$count\u00A0$unit${count == 1 ? '' : 's'}';
}

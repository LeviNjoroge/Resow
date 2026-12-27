import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/plans.dart';
import 'package:resow/core/reminders/reminder_rules.dart';
import 'package:resow/core/short_name.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

PlanToRemember plan(
  LocalSlot slot, {
  String id = 'plan',
  String name = 'Mary Wanjiru',
  List<int>? before,
  int? nudge,
}) => PlanToRemember(
  id: id,
  personId: 'mary',
  name: name,
  slot: slot,
  before: before,
  nudgeAfter: nudge,
);

/// The reminders of a phone in [place].
List<Reminder> inPlace(
  String place,
  List<PlanToRemember> plans, {
  required (int, int, int, int, int) now,
  ReminderChoices choices = const ReminderChoices(showNames: true),
}) {
  final zone = tz.getLocation(place);
  tz.TZDateTime wall(int y, int m, int d, int h, int min) =>
      tz.TZDateTime(zone, y, m, d, h, min);
  final (y, m, d, h, min) = now;
  return wantedReminders(
    plans: plans,
    choices: choices,
    now: wall(y, m, d, h, min),
    wall: wall,
  );
}

List<String> times(List<Reminder> all) => [
  for (final r in all) r.at.toUtc().toIso8601String().substring(0, 16),
];

void main() {
  setUpAll(tz.initializeTimeZones);
  const sunday = LocalSlot(2026, 12, 27, 14, 0);

  test('one day and one hour before, then a nudge, in these words', () {
    final all = inPlace(
      'Africa/Nairobi',
      [plan(sunday)],
      now: (2026, 12, 20, 9, 0),
    );
    expect(times(all), [
      '2026-12-26T11:00',
      '2026-12-27T10:00',
      '2026-12-27T12:00',
    ]);
    expect(all.map((r) => (r.title, r.body)), [
      ('Time to resow with Mary', 'Tomorrow, 2:00\u00A0pm'),
      ('Time to resow with Mary', 'Today, 2:00\u00A0pm'),
      ('Did you visit Mary?', 'Log it while it is fresh.'),
    ]);
    expect(all.map((r) => r.opens), [
      ReminderOpens.person,
      ReminderOpens.person,
      ReminderOpens.logVisit,
    ]);
  });

  test('hidden names are nowhere in a reminder', () {
    final all = inPlace(
      'Africa/Nairobi',
      [plan(sunday)],
      now: (2026, 12, 20, 9, 0),
      choices: const ReminderChoices(showNames: false),
    );
    expect(all.map((r) => (r.title, r.body)), [
      ('You have a visit planned', 'Tomorrow, 2:00\u00A0pm'),
      ('You have a visit planned', 'Today, 2:00\u00A0pm'),
      ('Did you visit?', 'Log it while it is fresh.'),
    ]);
    expect(all.first.opens, ReminderOpens.today);
    for (final r in all) {
      expect('${r.title}${r.body}${r.payload}', isNot(contains('Mary')));
    }
  });

  test('moments that have passed are left out', () {
    List<String> at((int, int, int, int, int) now) => [
      for (final r in inPlace('Africa/Nairobi', [plan(sunday)], now: now))
        r.key,
    ];
    expect(at((2026, 12, 26, 14, 0)), ['plan/60', 'plan/log']);
    expect(at((2026, 12, 27, 14, 30)), ['plan/log']);
    expect(at((2026, 12, 27, 15, 0)), isEmpty);
  });

  test('a visit keeps its time on the wall in another time zone', () {
    for (final place in ['Pacific/Apia', 'America/New_York', 'Asia/Kolkata']) {
      final all = inPlace(place, [plan(sunday)], now: (2026, 12, 20, 9, 0));
      expect(all.map((r) => (r.at.day, r.at.hour)), [
        (26, 14),
        (27, 13),
        (27, 15),
      ]);
    }
  });

  test('clocks going forward: the day before keeps its time', () {
    // New York, 8 March 2026: 2:00 am becomes 3:00 am.
    final all = inPlace(
      'America/New_York',
      [
        plan(const LocalSlot(2026, 3, 8, 3, 30), before: [1440, 60]),
      ],
      now: (2026, 3, 1, 9, 0),
    );
    expect(all.map((r) => (r.at.day, r.at.hour, r.at.minute)), [
      (7, 3, 30),
      (8, 1, 30), // One real hour earlier.
      (8, 4, 30),
    ]);
  });

  test('clocks going back, and a time the clock skips', () {
    // New York, 1 November 2026: 2:00 am becomes 1:00 am again.
    final back = inPlace(
      'America/New_York',
      [plan(const LocalSlot(2026, 11, 1, 10, 0))],
      now: (2026, 10, 25, 9, 0),
    );
    expect(times(back), [
      '2026-10-31T14:00',
      '2026-11-01T14:00',
      '2026-11-01T16:00',
    ]);
    final skipped = inPlace(
      'America/New_York',
      [plan(const LocalSlot(2026, 3, 8, 2, 30), before: [])],
      now: (2026, 3, 1, 9, 0),
    );
    expect(skipped, hasLength(1));
  });

  test('a day before the first of the month and of the year', () {
    final all = inPlace(
      'Africa/Nairobi',
      [
        plan(const LocalSlot(2027, 1, 1, 8, 0), before: [7 * 1440, 1440]),
      ],
      now: (2026, 12, 20, 9, 0),
    );
    expect(all.map((r) => (r.at.month, r.at.day)), [
      (12, 25),
      (12, 31),
      (1, 1),
    ]);
    expect(all.first.body, 'Friday 1\u00A0January, 8:00\u00A0am');
    expect(all[1].body, 'Tomorrow, 8:00\u00A0am');
  });

  test('a plan can have its own reminders, or none', () {
    List<String> keys(List<int>? before, {int? nudge}) => [
      for (final r in inPlace(
        'Africa/Nairobi',
        [plan(sunday, before: before, nudge: nudge)],
        now: (2026, 12, 20, 9, 0),
      ))
        r.key,
    ];
    expect(keys([30, 30]), ['plan/30', 'plan/log']);
    expect(keys([]), ['plan/log']);
    expect(keys(null), ['plan/1440', 'plan/60', 'plan/log']);
  });

  test('never more than the phone can hold, and the soonest win', () {
    final many = [
      for (var i = 0; i < 300; i++)
        plan(LocalSlot.of(DateTime.utc(2027, 1, 1 + i, 9)), id: 'p$i'),
    ];
    final all = inPlace(
      'Africa/Nairobi',
      many.reversed.toList(),
      now: (2026, 12, 20, 9, 0),
    );
    expect(all, hasLength(mostReminders));
    expect(all.first.key, 'p0/1440');
    for (var i = 1; i < all.length; i++) {
      expect(all[i].at.isBefore(all[i - 1].at), isFalse);
    }
  });

  test('only what changed is scheduled again', () {
    List<Reminder> wanted(LocalSlot slot) =>
        inPlace('Africa/Nairobi', [plan(slot)], now: (2026, 12, 20, 9, 0));
    final first = wanted(sunday);
    final scheduled = {
      for (final (i, r) in first.indexed) i: r.payload as String?,
    };
    expect(reminderChanges(first, scheduled).add, isEmpty);
    expect(reminderChanges(first, scheduled).remove, isEmpty);
    expect(reminderChanges(const [], scheduled).remove, [0, 1, 2]);

    final moved = reminderChanges(
      wanted(const LocalSlot(2026, 12, 28, 14, 0)),
      {...scheduled, 9: null},
    );
    expect(moved.add, hasLength(3));
    expect(moved.remove, [0, 1, 2, 9]);

    // Hiding names has to replace words that are already waiting.
    final hidden = inPlace(
      'Africa/Nairobi',
      [plan(sunday)],
      now: (2026, 12, 20, 9, 0),
      choices: const ReminderChoices(showNames: false),
    );
    expect(reminderChanges(hidden, scheduled).remove, hasLength(3));
  });

  test('short names', () {
    for (final (name, short) in [
      ('Mary Wanjiru', 'Mary'),
      ('Mary', 'Mary'),
      ("Seán O'Brien", 'Seán'),
      ('Mama Njeri', 'Mama Njeri'),
      ('Mama Njeri at the fruit stall', 'Mama Njeri at the fruit stall'),
      ('Blue gate, past the kiosk', 'Blue gate'),
      ('Mary, green door', 'Mary'),
    ]) {
      expect(shortName(name), short);
    }
  });

  test('words for lengths', () {
    expect(beforeWords([1440, 60]), '1\u00A0day and 1\u00A0hour before');
    expect(
      beforeWords([10080, 120, 30]),
      '1\u00A0week, 2\u00A0hours and 30\u00A0minutes before',
    );
    expect(beforeWords([60]), '1\u00A0hour before');
    expect(beforeWords([]), 'None');
  });
}

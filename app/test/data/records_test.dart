import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/database/tables.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';

import 'support.dart';

NewVisit met(
  String person, {
  String discussed = '',
  String nextTopic = '',
  LocalSlot? next,
}) => NewVisit(
  personId: person,
  outcome: VisitOutcome.met,
  discussed: discussed,
  nextTopic: nextTopic,
  next: next,
);

NewVisit away(String person) =>
    NewVisit(personId: person, outcome: VisitOutcome.notHome);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Phone phone;
  late DriftRecords records;
  setUp(() async {
    phone = await Phone.start(); // Wednesday 11 March 2026, 14:05.
    records = await phone.open();
  });

  Future<List<(String, String, String)>> plans() async => [
    for (final row
        in await phone.db!
            .customSelect(
              'SELECT * FROM planned_visits '
              'ORDER BY local_date, local_time, created_at',
            )
            .get())
      (row.read('local_date'), row.read('local_time'), row.read('state')),
  ];

  Future<TodayView> today() => records.watchToday().first;

  group('today', () {
    test('says when there is nobody yet', () async {
      expect((await today()).hasPeople, isFalse);
      await add(records, 'Amara');
      final view = await today();
      expect(view.hasPeople, isTrue);
      expect(view.today, isEmpty);
      expect(view.overdue, isEmpty);
    });

    test('puts people in order, once each', () async {
      final late1 = await add(records, 'Late');
      final later = await add(records, 'Later');
      final noon = await add(records, 'Noon');
      final nine = await add(records, 'Nine');
      final both = await add(records, 'Both');
      final future = await add(records, 'Future');
      await phone.plan(late1, const LocalSlot(2026, 3, 10, 9, 0));
      await phone.plan(late1, const LocalSlot(2026, 3, 1, 9, 0));
      await phone.plan(later, const LocalSlot(2025, 12, 31, 18, 0));
      await phone.plan(noon, const LocalSlot(2026, 3, 11, 12, 0));
      await phone.plan(nine, const LocalSlot(2026, 3, 11, 9, 0));
      await phone.plan(both, const LocalSlot(2026, 3, 9, 9, 0));
      await phone.plan(both, const LocalSlot(2026, 3, 11, 20, 0));
      await phone.plan(future, const LocalSlot(2026, 3, 12, 0, 0));
      await phone.plan(
        future,
        const LocalSlot(2026, 3, 11, 9, 0),
        state: PlanState.cancelled,
      );

      final view = await today();
      expect(view.today.map((d) => d.name), ['Nine', 'Noon', 'Both']);
      expect(view.overdue.map((d) => d.name), ['Later', 'Late']);
      expect(view.overdue.last.slot, const LocalSlot(2026, 3, 1, 9, 0));
    });

    test('takes the next topic from the newest visit that set one', () async {
      final id = await add(records, 'Amara');
      await records.logVisit(met(id, nextTopic: 'Old topic'));
      phone.now = phone.now.add(const Duration(minutes: 1));
      await records.logVisit(met(id, nextTopic: 'Why we hope'));
      phone.now = phone.now.add(const Duration(minutes: 1));
      await records.logVisit(met(id, nextTopic: '   '));
      await phone.plan(id, const LocalSlot(2026, 3, 11, 16, 0));
      expect((await today()).today.single.nextTopic, 'Why we hope');
    });

    test('names the friend being covered for', () async {
      final id = await add(records, 'Amara');
      await phone.plan(id, const LocalSlot(2026, 3, 11, 16, 0));
      Future<void> cover(CoverRole role, CoverState state, String friend) =>
          phone.db!
              .into(phone.db!.covers)
              .insert(
                CoversCompanion.insert(
                  id: fakeId(),
                  personId: id,
                  role: role,
                  friendName: Value(friend),
                  state: state,
                  createdAt: phone.now,
                  updatedAt: phone.now,
                ),
              );
      await cover(CoverRole.friend, CoverState.ended, 'Ended');
      await cover(CoverRole.owner, CoverState.active, 'Owner');
      expect((await today()).today.single.coveringFor, isNull);
      await cover(CoverRole.friend, CoverState.active, 'Daniel');
      expect((await today()).today.single.coveringFor, 'Daniel');
      expect((await records.watchPeople().first).single.coveringFor, 'Daniel');
    });

    test('updates after a change, and not when nothing changed', () async {
      final id = await add(records, 'Amara');
      final other = await add(records, 'Bo');
      final seen = <int>[];
      final sub = records.watchToday().listen((v) => seen.add(v.today.length));
      addTearDown(sub.cancel);
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(seen, [0]);

      await records.logVisit(
        met(id, next: const LocalSlot(2026, 3, 11, 18, 0)),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(seen, [0, 1]);

      await records.logVisit(away(other)); // Changes nothing on this screen.
      await records.saveDraft(other, const VisitDraft(discussed: 'Words'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(seen, [0, 1]);
    });

    test('moves on at midnight without being asked', () async {
      final id = await add(records, 'Amara');
      await phone.plan(id, const LocalSlot(2026, 3, 12, 9, 0));
      phone.now = DateTime(2026, 3, 11, 23, 59, 59);
      final seen = <(int, int)>[];
      final sub = records.watchToday().listen(
        (v) => seen.add((v.today.length, v.overdue.length)),
      );
      addTearDown(sub.cancel);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      records.checkDay(); // Still the same day.
      phone.now = DateTime(2026, 3, 12);
      records.checkDay();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      phone.now = DateTime(2026, 3, 13, 0, 0, 1);
      records.checkDay();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(seen, [(0, 0), (1, 0), (0, 1)]);
    });

    test('a plan stays at its time when the phone changes zone', () async {
      final id = await add(records, 'Amara');
      await records.logVisit(
        met(id, next: const LocalSlot(2026, 3, 12, 14, 0)),
      );
      phone
        ..zone = 'Asia/Tokyo'
        ..now = DateTime(2026, 3, 12, 8);
      records.checkDay();
      expect(
        (await today()).today.single.slot,
        const LocalSlot(2026, 3, 12, 14, 0),
      );
      final plan = await phone.db!.select(phone.db!.plannedVisits).getSingle();
      expect(plan.timeZone, 'Africa/Nairobi');
    });
  });

  group('the suggested next visit', () {
    Future<LocalSlot> suggested(String id) async =>
        (await records.logContext(id))!.suggestedNext;

    test('is null for someone who does not exist', () async {
      expect(await records.logContext(fakeId()), isNull);
    });

    test('is the earliest open plan after today', () async {
      final id = await add(
        records,
        'Amara',
        bestDay: 1,
        bestTime: (hour: 9, minute: 30),
      );
      await phone.plan(id, const LocalSlot(2026, 3, 11, 20, 0)); // Today.
      await phone.plan(id, const LocalSlot(2026, 4, 2, 10, 0));
      await phone.plan(id, const LocalSlot(2026, 3, 20, 10, 0));
      await phone.plan(
        id,
        const LocalSlot(2026, 3, 12, 10, 0),
        state: PlanState.cancelled,
      );
      expect(await suggested(id), const LocalSlot(2026, 3, 20, 10, 0));
    });

    test('is otherwise the best day and time', () async {
      final monday = await add(
        records,
        'Amara',
        bestDay: DateTime.monday,
        bestTime: (hour: 9, minute: 30),
      );
      expect(await suggested(monday), const LocalSlot(2026, 3, 16, 9, 30));
      final sameDay = await add(records, 'Bo', bestDay: DateTime.wednesday);
      expect(await suggested(sameDay), const LocalSlot(2026, 3, 18, 14, 5));
      final time = await add(records, 'Cy', bestTime: (hour: 7, minute: 0));
      expect(await suggested(time), const LocalSlot(2026, 3, 18, 7, 0));
    });

    test('is otherwise the same time next week', () async {
      final id = await add(records, 'Amara');
      expect(await suggested(id), const LocalSlot(2026, 3, 18, 14, 5));
    });

    test('follows the visit that was due, not the time of logging', () async {
      final today = await add(records, 'Amara');
      await phone.plan(today, const LocalSlot(2026, 3, 11, 14, 0));
      expect(await suggested(today), const LocalSlot(2026, 3, 18, 14, 0));
      final late = await add(records, 'Bo'); // Due last Friday at five.
      await phone.plan(late, const LocalSlot(2026, 3, 6, 17, 0));
      expect(await suggested(late), const LocalSlot(2026, 3, 13, 17, 0));
      final best = await add(records, 'Cy', bestDay: DateTime.monday);
      await phone.plan(best, const LocalSlot(2026, 3, 6, 17, 0));
      expect(await suggested(best), const LocalSlot(2026, 3, 16, 17, 0));
    });

    test('is right at the edges of the calendar', () {
      LocalSlot week(int y, int m, int d, [int h = 23, int min = 59]) =>
          suggestNext(LocalSlot(y, m, d, h, min));
      expect(week(2026, 1, 31), const LocalSlot(2026, 2, 7, 23, 59));
      expect(week(2028, 2, 22), const LocalSlot(2028, 2, 29, 23, 59));
      expect(week(2026, 2, 22), const LocalSlot(2026, 3, 1, 23, 59));
      expect(week(2028, 2, 29), const LocalSlot(2028, 3, 7, 23, 59));
      expect(week(2026, 12, 28), const LocalSlot(2027, 1, 4, 23, 59));
      // Clocks change in these weeks in Europe and in the United States.
      expect(week(2026, 3, 25, 1, 30), const LocalSlot(2026, 4, 1, 1, 30));
      expect(week(2026, 3, 1, 2, 30), const LocalSlot(2026, 3, 8, 2, 30));
      expect(week(2026, 10, 28, 0, 0), const LocalSlot(2026, 11, 4, 0, 0));
    });

    test('is always after today, and on the best day', () {
      for (var i = 0; i < 800; i++) {
        final day = DateTime.utc(2027, 1, 1 + i);
        for (var best = 1; best <= 7; best++) {
          final next = suggestNext(LocalSlot.of(day), bestDay: best).dayUtc;
          expect(next.weekday, best);
          expect(next.difference(day).inDays, inInclusiveRange(1, 7));
        }
      }
    });
  });

  group('drafts', () {
    test('come back exactly, and survive a restart', () async {
      final id = await add(records, 'Amara');
      expect((await records.logContext(id))!.draft, isNull);
      await records.saveDraft(
        id,
        const VisitDraft(
          discussed: ' Half a sent',
          nextTopic: 'Hope',
          next: LocalSlot(2026, 3, 20, 10, 15),
        ),
      );
      records = await phone.reopen();
      var draft = (await records.logContext(id))!.draft!;
      expect(draft.discussed, ' Half a sent');
      expect(draft.nextTopic, 'Hope');
      expect(draft.next, const LocalSlot(2026, 3, 20, 10, 15));
      expect(draft.decideLater, isFalse);

      await records.saveDraft(id, const VisitDraft(decideLater: true));
      draft = (await records.logContext(id))!.draft!;
      expect(draft.discussed, '');
      expect(draft.next, isNull);
      expect(draft.decideLater, isTrue);

      await records.saveDraft(id, const VisitDraft());
      expect((await records.logContext(id))!.draft, isNull);
    });

    test('are cleared when they met, and kept when not at home', () async {
      final id = await add(records, 'Amara');
      await records.saveDraft(id, const VisitDraft(discussed: 'Words'));
      await records.logVisit(away(id));
      expect((await records.logContext(id))!.draft!.discussed, 'Words');
      await records.logVisit(met(id));
      expect((await records.logContext(id))!.draft, isNull);
    });
  });

  group('logging a visit', () {
    late String id;
    setUp(() async {
      id = await add(records, 'Amara');
      await phone.plan(id, const LocalSlot(2026, 3, 1, 9, 0));
      await phone.plan(id, const LocalSlot(2026, 3, 11, 20, 0));
      await phone.plan(id, const LocalSlot(2026, 3, 20, 10, 0));
      // Someone else's plans must never move.
      final other = await add(records, 'Bo');
      await phone.plan(other, const LocalSlot(1999, 1, 1, 9, 0));
      await phone.plan(other, const LocalSlot(2099, 1, 1, 9, 0));
    });

    const bosFirst = ('1999-01-01', '09:00', 'planned');
    const bosLast = ('2099-01-01', '09:00', 'planned');

    test('stores what was said, when, and where on the clock', () async {
      final visit = await records.logVisit(
        met(id, discussed: ' Hope \n', nextTopic: ''),
      );
      final row = await phone.db!.select(phone.db!.visits).getSingle();
      expect(row.id, visit);
      expect(
        visit,
        matches(
          RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'),
        ),
      );
      expect(row.happenedAt.toLocal(), DateTime(2026, 3, 11, 14, 5));
      expect(row.timeZone, 'Africa/Nairobi');
      expect(row.discussed, 'Hope');
      expect(row.nextTopic, isNull);
    });

    test('met: old plans are done and the later one is replaced', () async {
      await records.logVisit(
        met(id, next: const LocalSlot(2026, 3, 18, 14, 0)),
      );
      expect(await plans(), [
        bosFirst,
        ('2026-03-01', '09:00', 'done'),
        ('2026-03-11', '20:00', 'done'),
        ('2026-03-18', '14:00', 'planned'),
        ('2026-03-20', '10:00', 'moved'),
        bosLast,
      ]);
    });

    test('met, decide later: the later plan is cancelled', () async {
      await records.logVisit(met(id));
      expect(await plans(), [
        bosFirst,
        ('2026-03-01', '09:00', 'done'),
        ('2026-03-11', '20:00', 'done'),
        ('2026-03-20', '10:00', 'cancelled'),
        bosLast,
      ]);
    });

    test('met, same plan again: it is kept, not copied', () async {
      final before = await phone.db!.select(phone.db!.plannedVisits).get();
      await records.logVisit(
        met(id, next: const LocalSlot(2026, 3, 20, 10, 0)),
      );
      final after = await phone.db!.select(phone.db!.plannedVisits).get();
      expect(after.length, before.length);
      expect(after[2], before[2]);
    });

    test('met, next later today: it is planned, not marked done', () async {
      await records.logVisit(
        met(id, next: const LocalSlot(2026, 3, 11, 21, 0)),
      );
      expect((await today()).today.map((d) => d.slot.hour), [21]);
    });

    test('not at home: later plans stay', () async {
      await records.logVisit(away(id));
      expect(await plans(), [
        bosFirst,
        ('2026-03-01', '09:00', 'done'),
        ('2026-03-11', '20:00', 'done'),
        ('2026-03-20', '10:00', 'planned'),
        bosLast,
      ]);
    });

    for (final (what, make) in [
      (
        'met',
        (String id) => met(
          id,
          discussed: 'Hope',
          next: const LocalSlot(2026, 3, 18, 14, 0),
        ),
      ),
      ('met, decide later', met),
      ('not at home', away),
    ]) {
      test('undo after $what puts everything back exactly', () async {
        await records.saveDraft(id, const VisitDraft(discussed: 'Words'));
        final before = await phone.snapshot();
        phone.now = phone.now.add(const Duration(minutes: 3, microseconds: 7));
        final visit = await records.logVisit(make(id));
        expect(await phone.snapshot(), isNot(before));
        await records.undoLogVisit(visit);
        expect(await phone.snapshot(), before);
        await records.undoLogVisit(visit); // A second tap does no harm.
        expect(await phone.snapshot(), before);
      });
    }

    test('undo keeps newer words', () async {
      await records.saveDraft(id, const VisitDraft(discussed: 'Old'));
      final visit = await records.logVisit(met(id));
      await records.saveDraft(id, const VisitDraft(discussed: 'New'));
      await records.undoLogVisit(visit);
      expect((await records.logContext(id))!.draft!.discussed, 'New');
    });

    test('undo that cannot be exact changes nothing', () async {
      final first = await records.logVisit(met(id));
      await records.logVisit(met(id));
      final before = await phone.snapshot();
      await expectLater(records.undoLogVisit(first), savesFail());
      expect(await phone.snapshot(), before);
    });

    test('tapping Save twice saves once', () async {
      final visit = met(
        id,
        discussed: 'Hope',
        next: const LocalSlot(2026, 3, 18, 14, 0),
      );
      final ids = await Future.wait([
        records.logVisit(visit),
        records.logVisit(visit),
      ]);
      expect(ids.first, ids.last);
      expect(await phone.db!.select(phone.db!.visits).get(), hasLength(1));
      expect(
        (await plans()).where((p) => p.$3 == 'planned'),
        [('2026-03-18', '14:00', 'planned'), bosFirst, bosLast]
          ..sort((a, b) => a.$1.compareTo(b.$1)),
      );

      // Later, on purpose, it is a new visit.
      expect(await records.logVisit(visit), isNot(ids.first));
    });

    test('many different saves at once all arrive', () async {
      final ids = await Future.wait([
        for (var i = 0; i < 20; i++) records.logVisit(met(id, discussed: '$i')),
      ]);
      expect(ids.toSet(), hasLength(20));
      expect(await phone.db!.select(phone.db!.visits).get(), hasLength(20));
    });

    test('a failure half way changes nothing', () async {
      await records.saveDraft(id, const VisitDraft(discussed: 'Words'));
      final before = await phone.snapshot();
      for (final next in const [
        LocalSlot(2026, 2, 30, 9, 0),
        LocalSlot(2026, 3, 18, 24, 0),
      ]) {
        await expectLater(
          records.logVisit(met(id, next: next)),
          savesFail(SaveProblem.unknown),
        );
      }
      await expectLater(
        records.logVisit(met(fakeId())),
        savesFail(SaveProblem.unknown),
      );
      // Breaks after the visit and the plans have been written.
      await phone.db!.customStatement(
        "CREATE TRIGGER t BEFORE DELETE ON drafts BEGIN SELECT RAISE(ABORT, 'x'); END",
      );
      await expectLater(records.logVisit(met(id)), savesFail());
      await phone.db!.customStatement('DROP TRIGGER t');
      expect(await phone.snapshot(), before);

      await records.logVisit(met(id)); // And it still works afterwards.
    });

    test('a full phone is reported, and changes nothing', () async {
      await records.saveDraft(id, const VisitDraft(discussed: 'Words'));
      final before = await phone.snapshot();
      final pages =
          (await phone.db!.customSelect('PRAGMA page_count').getSingle())
              .read<int>('page_count');
      await phone.db!.customSelect('PRAGMA max_page_count = $pages').get();
      final long = 'word ' * 20000;
      await expectLater(
        records.logVisit(met(id, discussed: long)),
        savesFail(SaveProblem.storageFull),
      );
      await expectLater(
        records.saveDraft(id, VisitDraft(discussed: long)),
        savesFail(SaveProblem.storageFull),
      );
      expect(await phone.snapshot(), before);

      await phone.db!.customSelect('PRAGMA max_page_count = 100000').get();
      await records.logVisit(met(id, discussed: long));
    });

    test('works when the zone cannot be read', () async {
      final slow = DriftRecords(
        phone.db!,
        now: () => phone.now,
        timeZone: () async => throw StateError('no answer'),
      );
      await slow.logVisit(met(id, discussed: 'No zone'));
      final row = await phone.db!.select(phone.db!.visits).getSingle();
      expect(row.timeZone, 'Etc/Unknown');
      slow.onClose(() {});
    });
  });

  test('closing ends the screens that were watching', () async {
    final done = expectLater(
      records.watchToday(),
      emitsInOrder([isA<TodayView>(), emitsDone]),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await records.close();
    phone.records = null;
    await done;
  });

  test('every status reads back as it was stored', () async {
    for (final status in PersonStatus.values) {
      final id = await add(records, status.name);
      await phone.db!.customStatement(
        "UPDATE people SET name = CASE WHEN ?1 = 'do_not_call' THEN '' ELSE "
        'name END, status = ?1 WHERE id = ?2',
        [
          switch (status) {
            PersonStatus.active => 'active',
            PersonStatus.doNotCall => 'do_not_call',
            PersonStatus.doNotReturn => 'do_not_return',
            PersonStatus.handedOver => 'handed_over',
          },
          id,
        ],
      );
      final person = await records.watchPerson(id).first;
      expect(person!.summary.status, status);
    }
  });
}

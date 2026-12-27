import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/database/tables.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/data/plans.dart';

import 'support.dart';

// The phone's clock in these tests is Wednesday 11 March 2026, 2:05 pm.
const friday = LocalSlot(2026, 3, 13, 10, 0);
const monday = LocalSlot(2026, 3, 16, 17, 30);

void main() {
  late Phone phone;
  late DriftRecords records;

  setUp(() async {
    phone = await Phone.start();
    records = await phone.open();
  });

  Future<List<String>> states(String personId) async {
    final rows = await phone.snapshot(['planned_visits']);
    return [
      for (final row in rows['planned_visits']!)
        if (row['person_id'] == personId) row['state']! as String,
    ];
  }

  test('a visit is planned, moved and cancelled', () async {
    final mary = await add(records, 'Mary');
    expect(await records.openPlan(mary), isNull);

    await records.planVisit(mary, friday);
    final first = (await records.openPlan(mary))!;
    expect(first.slot, friday);
    expect(first.before, isNull, reason: 'the choice in the settings');

    await records.planVisit(mary, monday, before: [60, 2880, 60]);
    final second = (await records.openPlan(mary))!;
    expect(second.slot, monday);
    expect(second.before, [2880, 60]);
    expect(await states(mary), ['moved', 'planned']);

    await records.cancelPlan(second.id);
    expect(await records.openPlan(mary), isNull);
    expect(await states(mary), ['moved', 'cancelled']);
    await records.cancelPlan(second.id);
    expect(await states(mary), ['moved', 'cancelled']);
  });

  test('saving the same time again changes only the reminders', () async {
    final mary = await add(records, 'Mary');
    await records.planVisit(mary, friday, before: [30]);
    final id = (await records.openPlan(mary))!.id;
    await records.planVisit(mary, friday, before: []);
    final plan = (await records.openPlan(mary))!;
    expect(plan.id, id);
    expect(plan.before, isEmpty, reason: 'none is not the same as the default');
    await records.planVisit(mary, friday);
    expect((await records.openPlan(mary))!.before, isNull);
    expect(await states(mary), ['planned']);
  });

  test('moving an overdue visit leaves nobody overdue', () async {
    final peter = await add(records, 'Peter');
    await phone.plan(peter, const LocalSlot(2026, 3, 3, 9, 0));
    await records.planVisit(peter, friday);
    expect((await records.watchToday().first).overdue, isEmpty);
  });

  test('a day that does not exist and people nobody visits', () async {
    final mary = await add(records, 'Mary');
    await expectLater(
      records.planVisit(mary, const LocalSlot(2026, 2, 30, 9, 0)),
      savesFail(),
    );
    await records.markDoNotReturn(mary);
    await expectLater(records.planVisit(mary, friday), savesFail());
    await records.markDoNotCall(mary);
    await expectLater(records.planVisit(mary, friday), savesFail());
    await expectLater(records.planVisit(fakeId(), friday), savesFail());
    expect(await states(mary), isEmpty);
  });

  test('the month holds plans, visits and hours on their local days', () async {
    final mary = await add(records, 'Mary');
    final peter = await add(records, 'Peter');
    phone.now = DateTime(2026, 3, 1, 0, 5);
    await records.logVisit(
      NewVisit(personId: mary, outcome: VisitOutcome.notHome),
    );
    phone.now = DateTime(2026, 3, 31, 23, 55);
    await records.logVisit(NewVisit(personId: mary, outcome: VisitOutcome.met));
    phone.now = DateTime(2026, 4, 1, 0, 5);
    await records.logVisit(NewVisit(personId: mary, outcome: VisitOutcome.met));
    phone.now = DateTime(2026, 3, 11, 14, 5);
    await records.planVisit(peter, friday);
    await records.planVisit(mary, const LocalSlot(2026, 3, 13, 9, 0));
    await records.saveMinistryTime('2026-03-14', const MinistryTime(150));

    final march = await records.watchMonth(2026, 3).first;
    expect(march.marked, {1, 13, 14, 31});
    expect(march.visits[1]!.single.outcome, VisitOutcome.notHome);
    expect(march.visits[13]!.map((v) => v.name), ['Mary', 'Peter']);
    expect(march.visits[13]!.first.visitId, isNull);
    expect(march.minutes, 150);
    expect((await records.watchMonth(2026, 4).first).marked, {1});

    await records.markDoNotReturn(peter);
    expect((await records.watchMonth(2026, 3).first).visits[13], hasLength(1));
  });

  test('the month updates by itself', () async {
    final mary = await add(records, 'Mary');
    final marks = records.watchMonth(2026, 3).map((m) => m.marked);
    final seen = expectLater(
      marks,
      emitsInOrder([
        <int>{},
        {13},
        {16},
      ]),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await records.planVisit(mary, friday);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await records.planVisit(mary, monday);
    await seen;
  });

  test('hours are replaced, not added, and can be removed', () async {
    await records.saveMinistryTime(
      '2026-03-11',
      const MinistryTime(60, ' Market '),
      kind: PioneerKind.regular,
    );
    await records.saveMinistryTime('2026-03-11', const MinistryTime(150));
    final time = (await records.ministryTime('2026-03-11'))!;
    expect((time.minutes, time.note), (150, null));
    final row = (await phone.snapshot(['ministry_days'])).values.single.single;
    expect(row['kind'], 'regular');
    await records.saveMinistryTime('2026-03-11', const MinistryTime(0));
    expect(await records.ministryTime('2026-03-11'), isNull);
    for (final bad in ['2026-02-30', '11 March', '']) {
      await expectLater(
        records.saveMinistryTime(bad, const MinistryTime(60)),
        savesFail(),
      );
    }
  });

  test('the summary counts people met, and each study once', () async {
    final mary = await add(records, 'Mary');
    final james = await add(records, 'James');
    await phone.db!.customStatement(
      "UPDATE people SET stage = 'study' WHERE id = '$james'",
    );
    for (final (person, outcome) in [
      (mary, VisitOutcome.met),
      (mary, VisitOutcome.notHome),
      (james, VisitOutcome.met),
      (james, VisitOutcome.met),
    ]) {
      await records.logVisit(NewVisit(personId: person, outcome: outcome));
    }
    final byFriend = await records.logVisit(
      NewVisit(personId: mary, outcome: VisitOutcome.met),
    );
    await phone.db!.customStatement(
      "UPDATE visits SET author_name = 'Ruth' WHERE id = '$byFriend'",
    );
    await records.saveMinistryTime('2026-03-31', const MinistryTime(90));
    await records.saveMinistryTime('2026-04-01', const MinistryTime(60));
    final march = await records.watchSummary(2026, 3).first;
    expect((march.visits, march.studies, march.minutes), (3, 1, 90));
    final april = await records.watchSummary(2026, 4).first;
    expect((april.visits, april.studies, april.minutes), (0, 0, 60));
  });

  test('pioneer mode is off, and every goal can be changed', () async {
    var pioneer = await records.watchPioneer().first;
    expect((pioneer.kind, pioneer.goalHours), (null, null));
    await records.savePioneerKind(PioneerKind.regular);
    expect((await records.watchPioneer().first).goalHours, 50);
    for (final kind in [PioneerKind.auxiliary, PioneerKind.campaign]) {
      await records.savePioneerKind(kind);
      expect((await records.watchPioneer().first).goalHours, isNull);
    }
    await records.saveGoal(PioneerKind.campaign, 15);
    expect((await records.watchPioneer().first).goalHours, 15);
    await records.savePioneerKind(PioneerKind.regular);
    await records.saveGoal(PioneerKind.regular, 60);
    expect((await records.watchPioneer().first).goalHours, 60);
    await records.savePioneerKind(null);
    pioneer = await records.watchPioneer().first;
    expect(pioneer.kind, isNull);
  });

  test('reminder choices are kept, also when none is wanted', () async {
    var choices = await records.watchReminderChoices().first;
    expect(choices.wanted, isFalse);
    expect(choices.before, [1440, 60]);
    expect(choices.nudgeAfter, 60);
    expect(choices.showNames, isTrue);
    await records.saveReminderChoice(
      wanted: true,
      before: [],
      nudgeAfter: 120,
      showNames: false,
    );
    records = await phone.reopen();
    choices = await records.watchReminderChoices().first;
    expect(choices.wanted, isTrue);
    expect(choices.asked, isFalse);
    expect(choices.before, isEmpty);
    expect(choices.nudgeAfter, 120);
    expect(choices.showNames, isFalse);
  });

  test('only open plans with people who may be visited are reminded', () async {
    Future<List<String>> names() async =>
        (await records.watchReminders().first).$2.map((p) => p.name).toList();
    final people = {
      for (final name in ['Mary', 'Peter', 'Grace', 'James', 'Anna', 'Ruth'])
        name: await add(records, name),
    };
    for (final id in people.values) {
      await records.planVisit(id, friday);
    }
    expect(await names(), hasLength(6));

    await records.markDoNotReturn(people['Mary']!);
    await records.markDoNotCall(people['Peter']!);
    await records.deletePerson(people['Grace']!);
    await records.cancelPlan((await records.openPlan(people['James']!))!.id);
    await phone.db!.customStatement(
      "UPDATE people SET status = 'handed_over' "
      "WHERE id = '${people['Anna']}'",
    );
    expect(await names(), ['Ruth']);

    // Logged after the visit was due: nothing is left to remind about.
    phone.now = DateTime(2026, 3, 13, 11);
    await records.logVisit(
      NewVisit(personId: people['Ruth']!, outcome: VisitOutcome.met),
    );
    expect(await names(), isEmpty);
    expect(await states(people['Ruth']!), [PlanState.done.name]);
  });

  test('pins: everyone with a place, and Do not call without a name', () async {
    const pin = (latitude: -0.3677, longitude: 35.2831);
    final mary = await records.addPerson(
      const PersonDetails(
        name: 'Mary',
        address: 'Green door',
        pin: pin,
        avatar: (kind: AvatarKind.emoji, value: '🌿'),
      ),
    );
    final peter = await add(records, 'Peter');
    expect((await records.watchPins().first).single.id, mary);

    await records.setPin(peter, (latitude: -0.37, longitude: 35.29));
    await records.planVisit(peter, friday);
    var pins = await records.watchPins().first;
    expect(pins.map((p) => p.name), ['Peter', 'Mary']);
    expect(pins.first.due, friday);

    await records.markDoNotCall(mary);
    pins = await records.watchPins().first;
    expect(pins.last.name, isEmpty);
    expect(pins.last.address, 'Green door');
    expect(pins.last.pin, pin);
    expect(pins.last.avatar, isNull);
    await expectLater(records.setPin(mary, pin), savesFail());
    await expectLater(
      records.setPin(peter, (latitude: 95, longitude: 0)),
      savesFail(),
    );
  });

  test('a pin says which friend is visiting', () async {
    final gate = await add(records, 'Blue gate');
    await records.setPin(gate, (latitude: 1, longitude: 1));
    await phone.db!
        .into(phone.db!.covers)
        .insert(
          CoversCompanion.insert(
            id: fakeId(),
            personId: gate,
            role: CoverRole.owner,
            friendName: const Value('Daniel'),
            state: CoverState.active,
            createdAt: phone.now,
            updatedAt: phone.now,
          ),
        );
    expect((await records.watchPins().first).single.withFriend, 'Daniel');
  });
}

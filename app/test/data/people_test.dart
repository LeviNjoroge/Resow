import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/database/tables.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';

import 'support.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Phone phone;
  late DriftRecords records;
  setUp(() async {
    phone = await Phone.start(); // Wednesday 11 March 2026, 14:05.
    records = await phone.open();
  });

  Future<List<String>> names([String search = '']) async =>
      (await records.watchPeople(search: search).first)
          .map((p) => p.name)
          .toList();

  final everything = PersonDetails(
    name: 'Amara',
    gender: Gender.female,
    phone: '000 000',
    email: 'amara@example.com',
    address: '3 Baobab Lane',
    locationNotes: 'Blue gate',
    pin: (latitude: -1.25, longitude: 36.75),
    avatar: (kind: AvatarKind.customEmoji, value: '🌱'),
    firstVisitOn: DateTime(2024, 2, 29),
    bestDay: DateTime.sunday,
    bestTime: (hour: 0, minute: 5),
  );

  /// A row in every table that hangs off a person.
  Future<void> fill(String id) async {
    final db = phone.db!;
    final at = phone.now;
    final visit = await records.logVisit(
      NewVisit(
        personId: id,
        outcome: VisitOutcome.met,
        discussed: 'Hope',
        next: const LocalSlot(2026, 3, 18, 14, 0),
      ),
    );
    await records.saveDraft(id, const VisitDraft(discussed: 'Words'));
    final plan = await (db.select(
      db.plannedVisits,
    )..where((p) => p.personId.equals(id))).getSingle();
    await db
        .into(db.reminders)
        .insert(
          RemindersCompanion.insert(
            id: fakeId(),
            plannedVisitId: plan.id,
            offsetMinutes: 60,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.studies)
        .insert(
          StudiesCompanion.insert(
            id: fakeId(),
            personId: id,
            lesson: const Value('Lesson 4'),
            createdAt: at,
            updatedAt: at,
          ),
        );
    final item = fakeId();
    await db
        .into(db.toolboxItems)
        .insert(
          ToolboxItemsCompanion.insert(
            id: item,
            title: 'A leaflet',
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.visitItems)
        .insert(
          VisitItemsCompanion.insert(
            id: fakeId(),
            visitId: visit,
            toolboxItemId: item,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.voiceNotes)
        .insert(
          VoiceNotesCompanion.insert(
            id: fakeId(),
            visitId: visit,
            fileName: 'a.m4a',
            seconds: 3,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.covers)
        .insert(
          CoversCompanion.insert(
            id: fakeId(),
            personId: id,
            role: CoverRole.friend,
            friendName: const Value('Daniel'),
            state: CoverState.active,
            createdAt: at,
            updatedAt: at,
          ),
        );
  }

  const linked = [
    'visits',
    'planned_visits',
    'reminders',
    'studies',
    'visit_items',
    'voice_notes',
    'covers',
    'drafts',
  ];

  group('a person', () {
    test('needs only a name, and never a blank one', () async {
      await add(records, '  Mama Rose ');
      expect(await names(), ['Mama Rose']);
      for (final blank in ['', '   ', '\n\t']) {
        await expectLater(add(records, blank), throwsA(isA<NameRequired>()));
      }
      final id = await add(records, 'Bo');
      await expectLater(
        records.updatePerson(id, const PersonDetails(name: ' ')),
        throwsA(isA<NameRequired>()),
      );
      expect(await names(), ['Bo', 'Mama Rose']);
    });

    test('keeps every detail, and can be changed', () async {
      final id = await records.addPerson(everything);
      records = await phone.reopen();
      var saved = (await records.watchPerson(id).first)!;
      expect(saved.summary.stage, Stage.returnVisit);
      expect(saved.summary.status, PersonStatus.active);
      expect(saved.summary.avatar, everything.avatar);
      final d = saved.details;
      expect(
        [
          d.name, d.gender, d.phone, d.email, d.address, d.locationNotes, //
          d.pin, d.avatar, d.firstVisitOn, d.bestDay, d.bestTime,
        ],
        [
          'Amara', Gender.female, '000 000', 'amara@example.com', //
          '3 Baobab Lane', 'Blue gate', (latitude: -1.25, longitude: 36.75),
          (kind: AvatarKind.customEmoji, value: '🌱'), DateTime(2024, 2, 29),
          7, (hour: 0, minute: 5),
        ],
      );

      await records.updatePerson(id, const PersonDetails(name: 'Amara O'));
      saved = (await records.watchPerson(id).first)!;
      expect(saved.details.name, 'Amara O');
      expect(saved.details.phone, isNull);
      expect(saved.details.pin, isNull);
      expect(saved.details.bestTime, isNull);
    });

    test('that does not exist is null, or a failed save', () async {
      expect(await records.watchPerson(fakeId()).first, isNull);
      await expectLater(
        records.updatePerson(fakeId(), everything),
        savesFail(),
      );
      await expectLater(records.markDoNotCall(fakeId()), savesFail());
      await records.deletePerson(fakeId()); // Already gone, so nothing to do.
      expect((await phone.snapshot())['deleted_people'], isEmpty);
    });

    test('rejects a place that is not on the map', () async {
      await expectLater(
        records.addPerson(
          const PersonDetails(name: 'Bo', pin: (latitude: 91, longitude: 0)),
        ),
        savesFail(SaveProblem.unknown),
      );
    });
  });

  group('the list', () {
    test('is in due order, then by name, then those to leave alone', () async {
      final ids = {
        for (final name in ['zed', 'Abel', 'Later', 'Sooner', 'Stop'])
          name: await add(records, name),
      };
      await phone.plan(ids['Later']!, const LocalSlot(2026, 4, 1, 9, 0));
      await phone.plan(ids['Sooner']!, const LocalSlot(2026, 5, 1, 9, 0));
      await phone.plan(ids['Sooner']!, const LocalSlot(2026, 3, 1, 9, 0));
      await phone.plan(ids['Stop']!, const LocalSlot(2026, 1, 1, 9, 0));
      await records.markDoNotReturn(ids['Stop']!);
      final list = await records.watchPeople().first;
      expect(list.map((p) => p.name), [
        'Sooner', 'Later', 'Abel', 'zed', 'Stop', //
      ]);
      expect(list.first.due, const LocalSlot(2026, 3, 1, 9, 0));
      expect(list.last.due, isNull);
      expect(list.last.status, PersonStatus.doNotReturn);
    });

    test('searches names, places and notes', () async {
      final id = await records.addPerson(everything);
      await add(records, 'Bo');
      await records.logVisit(
        NewVisit(
          personId: id,
          outcome: VisitOutcome.met,
          discussed: 'The garden',
          nextTopic: '100% sure_thing',
        ),
      );
      for (final word in [
        'AMAR', 'baobab', 'blue g', 'GARDEN', 'sure', ' amara ', '100%', //
        'e_t',
      ]) {
        expect(await names(word), ['Amara'], reason: word);
      }
      for (final word in ['nobody', '%', '_', r'\', "'", '1%0', 'a_a']) {
        final found = await names(word);
        expect(
          found,
          word == '%' || word == '_' ? ['Amara'] : isEmpty,
          reason: word,
        );
      }
      expect(await names('   '), ['Amara', 'Bo']);
    });

    test('ignores capitals in other alphabets too', () async {
      await add(records, 'Élodie');
      await add(records, 'Мария');
      expect(await names('élo'), ['Élodie']);
      expect(await names('ÉLO'), ['Élodie']);
      expect(await names('мар'), ['Мария']);
    });

    test('keeps up with changes', () async {
      final seen = <List<String>>[];
      final sub = records.watchPeople().listen(
        (list) => seen.add([for (final p in list) p.name]),
      );
      addTearDown(sub.cancel);
      Future<void> settle() =>
          Future<void>.delayed(const Duration(milliseconds: 50));
      await settle();
      final id = await add(records, 'Amara');
      await settle();
      await records.updatePerson(id, const PersonDetails(name: 'Ama'));
      await settle();
      await records.deletePerson(id);
      await settle();
      expect(seen, [
        <String>[],
        ['Amara'],
        ['Ama'],
        <String>[],
      ]);
    });
  });

  group('a visit', () {
    test('is listed newest first, and can be changed or deleted', () async {
      final id = await add(records, 'Amara');
      final first = await records.logVisit(
        NewVisit(personId: id, outcome: VisitOutcome.notHome),
      );
      phone.now = DateTime(2026, 3, 12, 10);
      final second = await records.logVisit(
        NewVisit(personId: id, outcome: VisitOutcome.met, discussed: 'Hope'),
      );
      var person = (await records.watchPerson(id).first)!;
      expect(person.visits.map((v) => v.id), [second, first]);
      expect(person.visits.last.outcome, VisitOutcome.notHome);
      expect(person.visits.last.timeZone, 'Africa/Nairobi');

      await records.updateVisit(
        first,
        outcome: VisitOutcome.met,
        discussed: 'Peace',
        nextTopic: ' ',
        happenedAt: DateTime(2026, 3, 13, 8),
      );
      person = (await records.watchPerson(id).first)!;
      expect(person.visits.first.id, first);
      expect(person.visits.first.discussed, 'Peace');
      expect(person.visits.first.nextTopic, isNull);
      expect(
        person.visits.first.happenedAt.toLocal(),
        DateTime(2026, 3, 13, 8),
      );

      await records.deleteVisit(first);
      person = (await records.watchPerson(id).first)!;
      expect(person.visits.map((v) => v.id), [second]);
      await expectLater(
        records.updateVisit(
          first,
          outcome: VisitOutcome.met,
          discussed: '',
          nextTopic: '',
        ),
        savesFail(),
      );
    });
  });

  group('delete', () {
    test('erases everything linked, and keeps only the random id', () async {
      final other = await add(records, 'Bo');
      await fill(other);
      final before = await phone.snapshot(linked);
      final id = await records.addPerson(everything);
      await fill(id);
      for (final table in linked) {
        expect(
          (await phone.snapshot([table]))[table]!.length,
          greaterThan(before[table]!.length),
          reason: 'the test must cover $table',
        );
      }

      await records.deletePerson(id);
      expect(await phone.snapshot(linked), before);
      expect(await names(), ['Bo']);
      expect(await phone.snapshot(['deleted_people']), {
        'deleted_people': [
          {'id': id},
        ],
      });
      await records.deletePerson(id); // Twice does no harm.

      records = await phone.reopen();
      expect((await phone.snapshot())['deleted_people'], hasLength(1));
    });

    test('empties the write-ahead log', () async {
      final id = await records.addPerson(everything);
      expect(File('${phone.file.path}-wal').lengthSync(), greaterThan(0));
      await records.deletePerson(id);
      expect(File('${phone.file.path}-wal').lengthSync(), 0);
    });

    test('makes undo impossible, not wrong', () async {
      final id = await add(records, 'Amara');
      final visit = await records.logVisit(
        NewVisit(personId: id, outcome: VisitOutcome.met),
      );
      await records.deletePerson(id);
      await records.undoLogVisit(visit);
      expect(await names(), isEmpty);
    });
  });

  group('do not call', () {
    test('keeps only the pin, the address and the status', () async {
      final id = await records.addPerson(everything);
      await fill(id);
      await records.markDoNotCall(id);

      final tables = await phone.snapshot();
      for (final table in linked) {
        expect(tables[table], isEmpty, reason: table);
      }
      final row = tables['people']!.single;
      expect(
        Map.of(row)..removeWhere((_, value) => value == null || value == ''),
        {
          'id': id,
          'address': '3 Baobab Lane',
          'latitude': -1.25,
          'longitude': 36.75,
          'status': 'do_not_call',
          'stage': 'return_visit',
          'created_at': row['created_at'],
          'updated_at': row['updated_at'],
        },
      );
    });

    test('stops anything new being written about them', () async {
      final id = await records.addPerson(everything);
      await records.markDoNotCall(id);
      final before = await phone.snapshot();
      await expectLater(
        records.logVisit(NewVisit(personId: id, outcome: VisitOutcome.met)),
        savesFail(),
      );
      await expectLater(
        records.saveDraft(id, const VisitDraft(discussed: 'Words')),
        savesFail(),
      );
      await expectLater(records.updatePerson(id, everything), savesFail());
      await expectLater(records.markDoNotReturn(id), savesFail());
      await expectLater(records.undoDoNotReturn(id), savesFail());
      expect(await phone.snapshot(), before);
    });

    test('can be undone, with a name', () async {
      final id = await records.addPerson(everything);
      await records.markDoNotCall(id);
      await expectLater(
        records.undoDoNotCall(id, name: ' '),
        throwsA(isA<NameRequired>()),
      );
      await records.undoDoNotCall(id, name: 'Amara');
      final person = (await records.watchPerson(id).first)!;
      expect(person.summary.status, PersonStatus.active);
      expect(person.summary.address, '3 Baobab Lane');
      expect(person.details.phone, isNull);
    });
  });

  test('do not return hides the plan, and undo brings it back', () async {
    final id = await add(records, 'Amara');
    await phone.plan(id, const LocalSlot(2026, 3, 11, 9, 0));
    await records.logVisit(
      NewVisit(personId: await add(records, 'Bo'), outcome: VisitOutcome.met),
    );
    final before = await phone.snapshot(linked);

    await records.markDoNotReturn(id);
    expect((await records.watchToday().first).today, isEmpty);
    await records.markDoNotReturn(id); // Twice does no harm.

    await records.undoDoNotReturn(id);
    expect((await records.watchToday().first).today.single.name, 'Amara');
    expect(await phone.snapshot(linked), before);
  });
}

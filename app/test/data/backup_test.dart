import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/backup.dart';
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/database/tables.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';

import 'support.dart';

/// Through the bytes of the file, as in real use.
Future<BackupContent> backupOf(DriftRecords records) async =>
    decodeBackup(encodeBackup(await records.collectBackup()));

BackupContent changed(
  BackupContent backup,
  void Function(Map<String, Object?> json) change,
) {
  final bytes = encodeBackup(backup);
  final end = 4 + ByteData.sublistView(bytes).getUint32(0);
  final json = jsonDecode(utf8.decode(bytes.sublist(4, end)));
  change(json as Map<String, Object?>);
  final text = utf8.encode(jsonEncode(json));
  return decodeBackup(
    Uint8List.fromList([
      ...(ByteData(4)..setUint32(0, text.length)).buffer.asUint8List(),
      ...text,
      ...bytes.sublist(end),
    ]),
  );
}

void main() {
  // Two databases on purpose: two phones.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<String> visit(
    DriftRecords records,
    String person,
    String words, {
    LocalSlot? next,
  }) => records.logVisit(
    NewVisit(
      personId: person,
      outcome: VisitOutcome.met,
      discussed: words,
      next: next,
    ),
  );

  /// One of everything the database can hold.
  Future<({Phone phone, DriftRecords records, String mary})> full() async {
    final phone = await Phone.start();
    final records = await phone.open();
    final db = phone.db!;
    final mary = await records.addPerson(
      const PersonDetails(
        name: 'Mary Wanjiru',
        phone: '+254 700 000000',
        pin: (latitude: -1.28333, longitude: 36.81667),
        bestDay: 6,
        bestTime: (hour: 14, minute: 0),
      ),
    );
    final visitId = await visit(
      records,
      mary,
      'Read Psalm 37 “together” 🌱',
      next: const LocalSlot(2026, 3, 14, 10, 0),
    );
    await records.saveDraft(
      mary,
      const VisitDraft(discussed: 'Half a thought'),
    );
    final at = phone.now;
    final plan = await db.select(db.plannedVisits).getSingle();
    await db
        .into(db.reminders)
        .insert(
          RemindersCompanion.insert(
            id: fakeId(),
            plannedVisitId: plan.id,
            offsetMinutes: 60,
            platformId: const Value(17),
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.studies)
        .insert(
          StudiesCompanion.insert(
            id: fakeId(),
            personId: mary,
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
            title: 'A brochure',
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.visitItems)
        .insert(
          VisitItemsCompanion.insert(
            id: fakeId(),
            visitId: visitId,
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
            visitId: visitId,
            fileName: 'sound-1.m4a',
            seconds: 9,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.media)
        .insert(
          MediaCompanion.insert(
            name: 'sound-1.m4a',
            bytes: Uint8List.fromList(List.generate(3000, (i) => i & 0xff)),
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.ministryDays)
        .insert(
          MinistryDaysCompanion.insert(
            id: fakeId(),
            localDate: '2026-03-11',
            minutes: 90,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.covers)
        .insert(
          CoversCompanion.insert(
            id: fakeId(),
            personId: mary,
            role: CoverRole.friend,
            friendName: const Value('Daniel'),
            state: CoverState.active,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await db
        .into(db.shares)
        .insert(
          SharesCompanion.insert(
            id: fakeId(),
            manageToken: 'private-manage-word',
            personIds: '[]',
            state: 'ready',
            expiresAt: at,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await records.saveSetting('pioneer.kind', 'regular');
    await records.saveSetting('push.address', 'https://push.example/secret');
    final gone = await add(records, 'Someone else');
    await records.deletePerson(gone);
    return (phone: phone, records: records, mary: mary);
  }

  Future<(Phone, DriftRecords)> empty() async {
    final phone = await Phone.start();
    return (phone, await phone.open());
  }

  test('everything comes back exactly, on another phone', () async {
    final old = await full();
    final (phone, records) = await empty();
    final backup = await backupOf(old.records);
    final summary = await records.inspectBackup(backup);
    expect(
      (summary.people, summary.visits, summary.recordings, summary.heldBack),
      (1, 1, 1, 0),
    );
    await records.importBackup(backup, replace: false, bringBack: false);

    final expected = await old.phone.snapshot()
      ..remove('settings')
      ..['shares'] = []
      ..update(
        'reminders',
        (rows) => [
          {...rows.single, 'platform_id': null},
        ],
      );
    expect(
      await phone.snapshot()
        ..remove('settings'),
      expected,
    );
    expect(await records.readSetting('pioneer.kind'), 'regular');
  });

  test('private values never leave', () async {
    final old = await full();
    final bytes = latin1.decode(
      encodeBackup(await old.records.collectBackup()),
    );
    expect(bytes, contains('Mary Wanjiru'));
    expect(bytes, isNot(contains('private-manage-word')));
    expect(bytes, isNot(contains('push')));
  });

  test('importing twice changes nothing the second time', () async {
    final old = await full();
    final (phone, records) = await empty();
    final backup = await backupOf(old.records);
    await records.importBackup(backup, replace: false, bringBack: false);
    final once = await phone.snapshot();
    final result = await records.importBackup(
      backup,
      replace: false,
      bringBack: false,
    );
    expect(await phone.snapshot(), once);
    expect(result.newPeople, 0);
    expect(result.twiceEdited, isEmpty);
  });

  group('Add to what is here', () {
    late Phone phone;
    late DriftRecords records;
    late String mary;
    late String first;

    setUp(() async {
      (phone, records) = await empty();
      mary = await add(records, 'Mary');
      first = await visit(records, mary, 'First words');
    });

    Future<void> later() async =>
        phone.now = phone.now.add(const Duration(minutes: 5));
    Future<void> edit(String words) => records.updateVisit(
      first,
      outcome: VisitOutcome.met,
      discussed: words,
      nextTopic: '',
    );
    Future<List<String?>> words() async => [
      for (final v in (await records.watchPerson(mary).first)!.visits)
        v.discussed,
    ];
    Future<ImportResult> merge(BackupContent backup) =>
        records.importBackup(backup, replace: false, bringBack: false);

    test('the newer details win, whichever side they are on', () async {
      final old = await backupOf(records);
      await later();
      await records.updatePerson(mary, const PersonDetails(name: 'Mary W.'));
      final recent = await backupOf(records);
      await merge(old);
      expect((await records.watchPerson(mary).first)!.details.name, 'Mary W.');

      final (_, other) = await empty();
      await other.importBackup(old, replace: false, bringBack: false);
      await other.importBackup(recent, replace: false, bringBack: false);
      expect((await other.watchPerson(mary).first)!.details.name, 'Mary W.');
    });

    test('an edit beats a visit that was never changed', () async {
      final old = await backupOf(records);
      await later();
      await edit('Better words');
      expect((await merge(old)).twiceEdited, isEmpty);
      expect(await words(), ['Better words']);
    });

    for (final newerInFile in [true, false]) {
      test('two edits of one visit are both kept, once '
          '(newer in the file: $newerInFile)', () async {
        final base = await phone.snapshot(['visits']);
        await later();
        await edit(newerInFile ? 'Words here' : 'Words in the file');
        final early = await backupOf(records);
        await phone.db!.customStatement(
          'UPDATE visits SET discussed = ?, updated_at = ?',
          [
            base['visits']!.single['discussed'],
            base['visits']!.single['updated_at'],
          ],
        );
        await later();
        await edit(newerInFile ? 'Words in the file' : 'Words here');
        final late = await backupOf(records);

        final (_, other) = await empty();
        records = other;
        await merge(newerInFile ? early : late);
        final result = await merge(newerInFile ? late : early);
        expect(result.twiceEdited.single.name, 'Mary');
        expect(
          await words(),
          unorderedEquals(['Words here', 'Words in the file']),
        );
        expect((await merge(newerInFile ? late : early)).twiceEdited, isEmpty);
        expect(await words(), hasLength(2));
      });
    }

    test('someone deleted here stays deleted, unless asked for', () async {
      final backup = await backupOf(records);
      await records.deletePerson(mary);
      expect((await records.inspectBackup(backup)).heldBack, 1);
      await merge(backup);
      expect(await records.watchPeople().first, isEmpty);
      expect((await phone.snapshot(['visits']))['visits'], isEmpty);

      await records.importBackup(backup, replace: false, bringBack: true);
      expect(await words(), ['First words']);
      expect((await phone.snapshot())['deleted_people'], isEmpty);
    });

    test('a person here is not deleted because a backup says so', () async {
      final (_, other) = await empty();
      await other.importBackup(
        await backupOf(records),
        replace: false,
        bringBack: false,
      );
      await other.deletePerson(mary);
      await merge(await backupOf(other));
      expect(await words(), ['First words']);
    });

    test('Do not call here wins over an old backup', () async {
      final backup = await backupOf(records);
      await later();
      await records.markDoNotCall(mary);
      for (final replace in [false, true]) {
        await records.importBackup(backup, replace: replace, bringBack: false);
        final person = (await records.watchPeople().first).single;
        expect(person.status, PersonStatus.doNotCall);
        expect(person.name, '');
        expect((await phone.snapshot(['visits']))['visits'], isEmpty);
      }
      await records.importBackup(backup, replace: false, bringBack: true);
      expect(await words(), ['First words']);
    });

    test('a newer Do not call in the backup erases the notes here', () async {
      final (otherPhone, other) = await empty();
      await other.importBackup(
        await backupOf(records),
        replace: false,
        bringBack: false,
      );
      otherPhone.now = phone.now.add(const Duration(days: 1));
      await other.markDoNotCall(mary);
      await records.saveDraft(mary, const VisitDraft(discussed: 'More'));
      await merge(await backupOf(other));
      final after = await phone.snapshot();
      expect(after['people']!.single['status'], 'do_not_call');
      expect(after['people']!.single['name'], '');
      expect(after['visits'], isEmpty);
      expect(after['drafts'], isEmpty);
    });

    test('what is half written here stays', () async {
      await records.saveDraft(mary, const VisitDraft(discussed: 'Old'));
      final backup = await backupOf(records);
      await records.saveDraft(mary, const VisitDraft(discussed: 'New'));
      await merge(backup);
      expect((await records.logContext(mary))!.draft!.discussed, 'New');
    });
  });

  test('Replace leaves only the backup, and what must outlive it', () async {
    final old = await full();
    final (phone, records) = await empty();
    final peter = await add(records, 'Peter');
    await visit(records, peter, 'Words');
    final quiet = await add(records, 'Quiet');
    await records.markDoNotCall(quiet);
    final gone = await add(records, 'Gone');
    await records.deletePerson(gone);
    await records.rememberBackup();

    final result = await records.importBackup(
      await backupOf(old.records),
      replace: true,
      bringBack: false,
    );
    expect(result.newPeople, 1);
    final after = await phone.snapshot();
    expect(after['people']!.map((p) => p['id']), {old.mary, quiet});
    expect(after['visits'], hasLength(1));
    expect(after['deleted_people'], hasLength(2));
    expect((await records.watchSafety().first).lastBackup, isNotNull);
    expect(
      await phone.db!.customSelect('PRAGMA foreign_key_check').get(),
      isEmpty,
    );
  });

  test('a failed import changes nothing', () async {
    final old = await full();
    final good = await backupOf(old.records);
    final (phone, records) = await empty();
    final peter = await add(records, 'Peter');
    await visit(records, peter, 'Words');
    final before = await phone.snapshot();

    Map<String, Object?> row(Map<String, Object?> json, String table) =>
        ((json['tables']! as Map)[table]! as List).first
            as Map<String, Object?>;
    final bad = <String, void Function(Map<String, Object?>)>{
      'an unknown table': (j) => (j['tables']! as Map)['sqlite_master'] = [],
      'a missing table': (j) => (j['tables']! as Map).remove('visits'),
      'an unknown column': (j) => row(j, 'people')['x) --'] = 1,
      'a missing column': (j) => row(j, 'people').remove('stage'),
      'a wrong type': (j) => row(j, 'people')['name'] = 7,
      'a missing name': (j) => row(j, 'people')['name'] = null,
      'a link to nobody': (j) => row(j, 'visits')['person_id'] = fakeId(),
      'an id that is not one': (j) => row(j, 'people')['id'] = 'mary',
      'an unknown setting': (j) => (j['settings']! as Map)['share.key'] = 'x',
      'a deleted id that is not one': (j) => j['deleted_people'] = ['x'],
    };
    for (final MapEntry(key: name, value: change) in bad.entries) {
      final backup = changed(good, change);
      await expectLater(
        records.inspectBackup(backup),
        throwsA(isA<BadBackup>()),
        reason: name,
      );
      await expectLater(
        records.importBackup(backup, replace: true, bringBack: false),
        throwsA(isA<BadBackup>()),
        reason: name,
      );
    }
    // Only the database itself notices these, after some rows are written.
    for (final change in <void Function(Map<String, Object?>)>[
      (j) => row(j, 'visits')['outcome'] = 'nonsense',
      (j) => row(j, 'covers')['state'] = 'nonsense',
      (j) => row(j, 'people')['status'] = 'do_not_call',
    ]) {
      await expectLater(
        records.importBackup(
          changed(good, change),
          replace: true,
          bringBack: false,
        ),
        savesFail(),
      );
    }
    expect(await phone.snapshot(), before);

    await expectLater(
      records.inspectBackup(changed(good, (j) => j['schema'] = 99)),
      throwsA(isA<BadBackup>().having((e) => e.newer, 'newer', isTrue)),
    );
    expect(
      () => changed(good, (j) => j['format'] = 2),
      throwsA(isA<BadBackup>().having((e) => e.newer, 'newer', isTrue)),
    );
  });

  test('nonsense inside a file is refused without saying what it was', () {
    for (final bytes in [
      <int>[],
      [255, 255, 255, 255, 1],
      [0, 0, 0, 2, ...'{}'.codeUnits],
      [0, 0, 0, 4, ...'Mary'.codeUnits],
    ]) {
      expect(
        () => decodeBackup(Uint8List.fromList(bytes)),
        throwsA(isA<BadBackup>()),
      );
    }
    expect('${const BadBackup()}', isNot(contains('Mary')));
  });

  test('this month is counted by the calendar here', () async {
    final (phone, records) = await empty();
    final id = await add(records, 'Mary');
    phone.now = DateTime(2026, 2, 28, 23, 59);
    await visit(records, id, 'February');
    phone.now = DateTime(2026, 3, 1, 0, 0);
    await visit(records, id, 'March');
    expect((await records.watchSummary(2026, 3).first).visits, 1);
  });
}

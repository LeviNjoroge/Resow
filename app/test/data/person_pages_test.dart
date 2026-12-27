import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/data/person_records.dart';

import 'support.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Phone phone;
  late DriftRecords records;
  late String mary;
  setUp(() async {
    phone = await Phone.start(); // Wednesday 11 March 2026, 14:05.
    records = await phone.open();
    mary = await add(records, 'Mary Wanjiru');
  });

  final sound = Uint8List.fromList(List.filled(300, 7));

  Future<int> count(String table) async =>
      (await phone.snapshot([table]))[table]!.length;

  Future<String> visit({
    VisitOutcome outcome = VisitOutcome.met,
    String said = '',
    LocalSlot? next,
    String? person,
  }) => records.logVisit(
    NewVisit(
      personId: person ?? mary,
      outcome: outcome,
      discussed: said,
      next: next,
    ),
  );

  Future<PersonMore> more() async =>
      (await records.watchPersonMore(mary).first)!;

  Future<PersonWithVisits> person() async =>
      (await records.watchPerson(mary).first)!;

  group('a study', () {
    test('starts with the history, and keeps its lesson', () async {
      await visit(said: 'First talk');
      phone.now = DateTime(2026, 3, 12, 9);
      await records.savePerson(
        const PersonDetails(name: 'Mary Wanjiru'),
        id: mary,
        stage: Stage.study,
      );
      expect((await person()).summary.stage, Stage.study);
      expect((await person()).visits.single.discussed, 'First talk');
      expect((await more()).study!.lesson, '');
      expect(
        (await more()).studySince!.isAfter(
          (await person()).visits.single.happenedAt,
        ),
        isTrue,
      );

      await records.saveStudy(
        mary,
        const Study(lesson: ' 8, from question 3 ', progress: 'Reads ahead'),
      );
      expect((await more()).study!.lesson, '8, from question 3');
      expect((await more()).study!.publication, '');

      // Stopped, then started again.
      await records.savePerson(
        const PersonDetails(name: 'Mary Wanjiru'),
        id: mary,
      );
      expect((await more()).study, isNull);
      await records.savePerson(
        const PersonDetails(name: 'Mary Wanjiru'),
        id: mary,
        stage: Stage.study,
      );
      expect((await more()).study!.progress, 'Reads ahead');
      expect(await count('studies'), 1);
    });

    test('of one person does not change another', () async {
      final james = await add(records, 'James Mwangi');
      await records.saveStudy(james, const Study(lesson: '2'));
      await records.saveStudy(mary, const Study(lesson: '5'));
      final his = await records.watchPersonMore(james).first;
      expect(his!.study!.lesson, '2');
    });

    test('is found by typing study, overdue or a status', () async {
      final james = await add(records, 'James Mwangi');
      await records.saveStudy(james, const Study());
      await phone.plan(mary, const LocalSlot(2026, 3, 9, 14, 0));
      final gone = await add(records, 'Someone');
      await records.markDoNotReturn(gone);
      Future<List<String>> names(String search) async => [
        for (final p in await records.watchPeople(search: search).first) p.name,
      ];
      expect(await names('Study'), ['James Mwangi']);
      expect(await names('overdue'), ['Mary Wanjiru']);
      expect(await names('do not return'), ['Someone']);
      expect(await names('stu'), isEmpty);
    });
  });

  group('left or shown', () {
    late String first;
    setUp(() async => first = await visit());

    test('is one item however often it is typed', () async {
      await records.addItem(first, 'Tract on suffering');
      await records.addItem(first, 'tract on suffering ');
      expect(await records.watchItems(first).first, hasLength(1));
      phone.now = DateTime(2026, 3, 18, 10);
      final second = await visit();
      await records.addItem(second, 'TRACT ON SUFFERING');
      expect(await count('toolbox_items'), 1);
      expect(await count('visit_items'), 2);
    });

    test('the next visit is offered it, with where they stopped', () async {
      await records.addItem(first, 'Tract on suffering');
      final item = (await records.watchItems(first).first).single;
      await records.changeItem(
        item.id,
        title: 'Tract on suffering',
        covered: 'Read the first two questions',
      );
      expect((await more()).lastShown, (
        title: 'Tract on suffering',
        covered: 'Read the first two questions',
      ));
      phone.now = DateTime(2026, 3, 18, 10);
      final second = await visit();
      final past = await records.watchPastItems(mary, second).first;
      expect(past.single.coveredHere, 'Read the first two questions');
      expect(past.single.lastUsed!.toLocal().day, 11);
      // Someone else sees the item, but not how far Mary got.
      final james = await add(records, 'James Mwangi');
      final his = await visit(person: james);
      final forHim = await records.watchPastItems(james, his).first;
      expect(forHim.single.title, 'Tract on suffering');
      expect(forHim.single.coveredHere, isNull);

      await records.useItem(second, past.single.itemId);
      expect(await records.watchPastItems(mary, second).first, isEmpty);
    });

    test('taken off again leaves nothing, unless used elsewhere', () async {
      await records.addItem(first, 'Slip');
      await records.removeItem(
        (await records.watchItems(first).first).single.id,
      );
      expect(await count('toolbox_items'), 0);

      await records.addItem(first, 'Video on hope');
      phone.now = DateTime(2026, 3, 18, 10);
      final second = await visit();
      await records.addItem(second, 'Video on hope');
      await records.removeItem(
        (await records.watchItems(second).first).single.id,
      );
      expect(await records.watchItems(first).first, hasLength(1));
    });

    test('reads titles and links', () {
      expect(readItem(' Tract  on hope '), (
        title: 'Tract on hope',
        link: null,
      ));
      expect(readItem('A video https://www.example.org/v?x=1'), (
        title: 'A video',
        link: 'https://www.example.org/v?x=1',
      ));
      expect(readItem('https://www.example.org/v'), (
        title: 'example.org',
        link: 'https://www.example.org/v',
      ));
      expect(readItem('https://'), (title: 'https://', link: null));
    });
  });

  group('a voice note', () {
    Future<void> record([int seconds = 42]) =>
        records.keepRecording(mary, sound, seconds: seconds, ending: 'aac');

    test(
      'waits through a restart, and joins the visit that is saved',
      () async {
        await record();
        records = await phone.reopen();
        final waiting = await records.watchDraftRecordings(mary).first;
        expect(waiting.single.seconds, 42);
        expect(await records.readMedia(waiting.single.media), sound);

        // Not at home keeps it, like the words.
        await visit(outcome: VisitOutcome.notHome);
        expect(await records.watchDraftRecordings(mary).first, hasLength(1));

        phone.now = phone.now.add(const Duration(minutes: 5));
        final met = await visit();
        expect(await records.watchDraftRecordings(mary).first, isEmpty);
        final note = (await records.watchVoiceNotes(mary).first).single;
        expect(note.visitId, met);
        expect(note.seconds, 42);
        expect(note.media, endsWith('.aac'));
        expect(note.media, isNot(contains(mary)));
        expect(await records.readMedia(note.media), sound);
      },
    );

    test('belongs to one person only', () async {
      final james = await add(records, 'James Mwangi');
      await record();
      await visit(person: james);
      expect(await records.watchVoiceNotes(james).first, isEmpty);
      expect(await records.watchDraftRecordings(mary).first, hasLength(1));
    });

    test('goes when it is dropped, undone or deleted', () async {
      await record();
      await records.dropRecording(
        (await records.watchDraftRecordings(mary).first).single.media,
      );
      expect(await count('media'), 0);

      await record();
      await records.undoLogVisit(await visit());
      expect(await count('media'), 0);

      await record();
      await visit();
      await records.deleteVoiceNote(
        (await records.watchVoiceNotes(mary).first).single.id,
      );
      expect(await count('media'), 0);

      await record();
      await records.deleteVisit(await visit());
      expect(await count('media'), 0);
      expect(await count('voice_notes'), 0);
    });

    test('goes with the person, waiting or not', () async {
      await record();
      await visit();
      await record();
      expect(await count('media'), 2);
      await records.markDoNotCall(mary);
      expect(await count('media'), 0);
      await expectLater(record(), savesFail());

      final james = await add(records, 'James');
      await records.keepRecording(james, sound, seconds: 1, ending: 'aac');
      await records.deletePerson(james);
      expect(await count('media'), 0);
    });

    test('is not dropped by tidying after someone else', () async {
      await record();
      await records.deletePerson(await add(records, 'James'));
      expect(await records.watchDraftRecordings(mary).first, hasLength(1));
    });

    test('is encrypted on the disk', () async {
      final words = Uint8List.fromList('SPOKEN WORDS SPOKEN WORDS'.codeUnits);
      await records.keepRecording(mary, words, seconds: 1, ending: 'aac');
      await visit();
      await records.close();
      phone.records = null;
      final disk = String.fromCharCodes(phone.file.readAsBytesSync());
      expect(disk, isNot(contains('SPOKEN WORDS')));
    });
  });

  test('a picture is stored with its person, and replaced', () async {
    final first = Uint8List.fromList([1, 2]);
    final second = Uint8List.fromList([3, 4]);
    final id = await records.savePerson(
      const PersonDetails(name: 'Grace'),
      picture: first,
    );
    var saved = (await records.watchPerson(id).first)!.details;
    expect(saved.avatar!.kind, AvatarKind.photo);
    expect(await records.readMedia(saved.avatar!.value), first);
    await records.savePerson(saved, id: id, picture: second);
    saved = (await records.watchPerson(id).first)!.details;
    expect(await records.readMedia(saved.avatar!.value), second);
    expect(await count('media'), 1);
    await records.savePerson(
      saved.withAvatar((kind: AvatarKind.emoji, value: '🌿')),
      id: id,
    );
    expect(await count('media'), 0);
  });

  test('a person without a name is refused, and no picture stays', () async {
    await expectLater(
      records.savePerson(
        const PersonDetails(name: ' '),
        picture: Uint8List.fromList([1]),
      ),
      throwsA(isA<NameRequired>()),
    );
    expect(await count('media'), 0);
  });

  test('a Do not call person comes back with a name', () async {
    await records.markDoNotCall(mary);
    phone.now = DateTime(2026, 3, 20, 9);
    expect((await more()).changedAt.toLocal().day, 11);
    await records.savePerson(
      const PersonDetails(name: 'Mary', phone: '0700 000 000'),
      id: mary,
      restore: true,
    );
    final back = await person();
    expect(back.summary.status, PersonStatus.active);
    expect(back.details.phone, '0700 000 000');
  });

  test('three misses in a row are noticed, with their usual time', () async {
    Future<Misses?> miss(DateTime at) async {
      phone.now = at;
      await visit(outcome: VisitOutcome.notHome);
      return records.missesInARow(mary);
    }

    expect(await miss(DateTime(2026, 3, 15, 14)), isNull);
    expect(await miss(DateTime(2026, 3, 22, 13, 40)), isNull);
    final third = await miss(DateTime(2026, 3, 29, 14, 20));
    expect(third!.count, 3);
    expect(third.usual, (weekday: DateTime.sunday, hour: 14, minute: 0));
    expect(await miss(DateTime(2026, 4, 1, 9)), isNull);
    await miss(DateTime(2026, 4, 2, 9));
    final sixth = await miss(DateTime(2026, 4, 3, 18));
    expect(sixth!.count, 6);
    expect(sixth.usual, isNull);
    phone.now = DateTime(2026, 4, 4, 9);
    await visit();
    expect(await miss(DateTime(2026, 4, 5, 9)), isNull);
  });

  test('counts people', () async {
    expect(await records.watchPeopleCount().first, 1);
    await add(records, 'Two');
    expect(await records.watchPeopleCount().first, 2);
  });
}

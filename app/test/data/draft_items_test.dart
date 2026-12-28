import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/backup.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';

import 'support.dart';

const tract = (title: 'Tract on hope', link: null);
const video = (title: 'A video', link: 'https://example.org/v');

/// Left or shown, before and while a visit is saved.
void main() {
  late Phone phone;
  late DriftRecords records;
  late String mary;
  setUp(() async {
    phone = await Phone.start();
    records = await phone.open();
    mary = await add(records, 'Mary Wanjiru');
  });

  NewVisit met(List<Item> items, {LocalSlot? next}) => NewVisit(
    personId: mary,
    outcome: VisitOutcome.met,
    items: items,
    next: next,
  );

  Future<List<String>> itemsOf(String visit) async => [
    for (final item in await records.watchItems(visit).first) item.title,
  ];

  Future<int> count(String table) async =>
      (await phone.snapshot([table]))[table]!.length;

  Future<List<Object?>> keptItems() async => [
    for (final row in (await phone.snapshot(['settings']))['settings']!)
      if ('${row['key']}'.startsWith('draft.')) row['value'],
  ];

  group('saved with the visit', () {
    test('in order, and used again rather than copied', () async {
      final first = await records.logVisit(met([tract, video]));
      expect(await itemsOf(first), ['Tract on hope', 'A video']);
      phone.now = phone.now.add(const Duration(days: 7));
      final second = await records.logVisit(
        met([(title: 'tract on hope', link: null), video]),
      );
      expect(await itemsOf(second), ['Tract on hope', 'A video']);
      expect(await count('toolbox_items'), 2);
      expect(
        (await records.watchItems(second).first).last.link,
        'https://example.org/v',
      );
    });

    test('or not at all, when the visit does not save', () async {
      await records.saveDraft(mary, const VisitDraft(items: [tract]));
      final before = await phone.snapshot();
      await expectLater(
        records.logVisit(
          met([tract], next: const LocalSlot(2026, 2, 30, 9, 0)),
        ),
        savesFail(),
      );
      // Breaks after the visit and its items have been written.
      await phone.db!.customStatement(
        'CREATE TRIGGER t BEFORE DELETE ON drafts '
        "BEGIN SELECT RAISE(ABORT, 'x'); END",
      );
      await expectLater(records.logVisit(met([tract, video])), savesFail());
      await phone.db!.customStatement('DROP TRIGGER t');
      // Breaks at the second item.
      await phone.db!.customStatement(
        'CREATE TRIGGER t BEFORE INSERT ON toolbox_items '
        "WHEN NEW.title = 'A video' BEGIN SELECT RAISE(ABORT, 'x'); END",
      );
      await expectLater(records.logVisit(met([tract, video])), savesFail());
      await phone.db!.customStatement('DROP TRIGGER t');
      expect(await phone.snapshot(), before);
    });

    test('tapping Save twice saves them once', () async {
      final ids = await Future.wait([
        records.logVisit(
          met([
            ...const [tract],
          ]),
        ),
        records.logVisit(
          met([
            ...const [tract],
          ]),
        ),
      ]);
      expect(ids.first, ids.last);
      expect(await count('visit_items'), 1);
    });

    test('nothing extra is stored when there are none', () async {
      final before = await phone.snapshot(['settings', 'toolbox_items']);
      await records.saveDraft(mary, const VisitDraft(discussed: 'Words'));
      await records.logVisit(met(const []));
      expect(await phone.snapshot(['settings', 'toolbox_items']), before);
      expect(await count('visit_items'), 0);
      expect(await count('drafts'), 0);
    });
  });

  group('undo', () {
    test('takes them away and puts everything back exactly', () async {
      await records.logVisit(met([tract]));
      phone.now = phone.now.add(const Duration(days: 7));
      await records.saveDraft(
        mary,
        const VisitDraft(discussed: 'Words', items: [tract, video]),
      );
      final before = await phone.snapshot();
      phone.now = phone.now.add(const Duration(minutes: 3));
      final visit = await records.logVisit(met([tract, video]));
      expect(await keptItems(), isEmpty);
      await records.undoLogVisit(visit);
      expect(await phone.snapshot(), before);
      expect((await records.logContext(mary))!.draft!.items, [tract, video]);
    });

    test('leaves an item that someone else was shown since', () async {
      final visit = await records.logVisit(met([tract]));
      final james = await add(records, 'James Mwangi');
      phone.now = phone.now.add(const Duration(minutes: 1));
      final his = await records.logVisit(
        NewVisit(
          personId: james,
          outcome: VisitOutcome.met,
          items: const [tract],
        ),
      );
      await records.undoLogVisit(visit);
      expect(await itemsOf(his), ['Tract on hope']);
    });

    test('keeps a newer draft, with its own items', () async {
      await records.saveDraft(mary, const VisitDraft(items: [tract]));
      final visit = await records.logVisit(met([tract]));
      await records.saveDraft(mary, const VisitDraft(discussed: 'New'));
      await records.undoLogVisit(visit);
      final draft = (await records.logContext(mary))!.draft!;
      expect(draft.discussed, 'New');
      expect(draft.items, isEmpty);
    });
  });

  group('a draft', () {
    test('keeps them through a restart, even without words', () async {
      await records.saveDraft(mary, const VisitDraft(items: [tract, video]));
      records = await phone.reopen();
      expect((await records.logContext(mary))!.draft!.items, [tract, video]);
      await records.saveDraft(mary, const VisitDraft(items: [video]));
      expect((await records.logContext(mary))!.draft!.items, [video]);
      await records.saveDraft(mary, const VisitDraft());
      expect((await records.logContext(mary))!.draft, isNull);
      expect(await keptItems(), isEmpty);
    });

    test('from before there were items still opens', () async {
      final at = phone.now.millisecondsSinceEpoch;
      await phone.db!.customStatement(
        'INSERT INTO drafts (person_id, discussed, next_topic, decide_later, '
        "created_at, updated_at) VALUES ('$mary', 'Old', '', 0, $at, $at)",
      );
      final draft = (await records.logContext(mary))!.draft!;
      expect(draft.discussed, 'Old');
      expect(draft.items, isEmpty);
    });

    test('stays when nobody was home', () async {
      await records.saveDraft(mary, const VisitDraft(items: [tract]));
      await records.logVisit(
        NewVisit(personId: mary, outcome: VisitOutcome.notHome),
      );
      expect((await records.logContext(mary))!.draft!.items, [tract]);
      expect(await count('visit_items'), 0);
    });

    test('goes with the person, and with nobody else', () async {
      final james = await add(records, 'James Mwangi');
      final grace = await add(records, 'Grace Achieng');
      for (final id in [mary, james, grace]) {
        await records.saveDraft(id, const VisitDraft(items: [tract]));
      }
      await records.deletePerson(mary);
      expect(await keptItems(), hasLength(2));
      await records.markDoNotCall(james);
      expect(await keptItems(), hasLength(1));
      expect((await records.logContext(grace))!.draft!.items, [tract]);
    });

    test('its items stay out of a backup, and Replace clears them', () async {
      await records.saveDraft(
        mary,
        const VisitDraft(discussed: 'Words', items: [tract]),
      );
      final backup = decodeBackup(encodeBackup(await records.collectBackup()));
      expect(backup.settings, isEmpty);
      await records.importBackup(backup, replace: false, bringBack: false);
      expect((await records.logContext(mary))!.draft!.items, [tract]);
      await records.importBackup(backup, replace: true, bringBack: false);
      final draft = (await records.logContext(mary))!.draft!;
      expect(draft.discussed, 'Words');
      expect(draft.items, isEmpty);
      expect(await keptItems(), isEmpty);
    });
  });
}

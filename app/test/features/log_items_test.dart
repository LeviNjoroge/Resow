import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/memory_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/core/widgets/rs_buttons.dart';

import '../widgets/devices.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';

const _field = 'Add a title or paste a link';

/// Left or shown, on Log visit.
void main() {
  setUpAll(loadFonts);

  late DriftRecords records;
  late String mary;

  /// Log visit for Mary, on a real database with the invented people.
  Future<void> open(
    WidgetTester tester, {
    FontChoice font = FontChoice.modern,
  }) async {
    records = await pumpReal(
      tester,
      at: '/people',
      sample: true,
      font: font,
      overrides: FakeDevice().overrides,
    );
    mary = await idOf(records, 'Mary');
    goTo(tester, '/log/$mary');
    await tester.pumpAndSettle();
  }

  Future<void> addItem(WidgetTester tester, String words) async {
    await tester.write(_field, words);
    await tester.tapText('Add');
  }

  Future<List<Item>> savedItems() async {
    final visit = (await records.watchPerson(mary).first)!.visits.first;
    return [
      for (final item in await records.watchItems(visit.id).first)
        (title: item.title, link: item.link),
    ];
  }

  Future<int> visits() async =>
      (await records.watchPerson(mary).first)!.visits.length;

  testWidgets('add, reuse and take off, then save with the visit', (
    tester,
  ) async {
    setScreen(tester);
    await open(tester);
    expect(find.text('Nothing'), findsOneWidget);
    await tester.tapText('Left or shown');
    expect(find.text('Add'), findsNothing, reason: 'nothing typed yet');
    expect(find.text('Last time: Up to the second question'), findsOneWidget);

    await tester.tapText('Why can we hope?');
    expect(find.text('Used before'), findsNothing);
    await addItem(tester, 'A slip');
    await addItem(tester, 'Family video https://example.org/family');
    await addItem(tester, 'WHY can we hope?');
    expect(find.text('Take off'), findsNWidgets(3), reason: 'no copies');
    await tester.tapText('A slip');
    expect(find.text('A slip'), findsNothing);

    // Typed, and never added by hand.
    await tester.write(_field, 'Tract on peace');
    await tester.tapNamed('Back');
    expect(find.text('3 items'), findsOneWidget);
    expect((await records.logContext(mary))!.draft?.items ?? [], hasLength(3));
    await tester.tapText('Save');
    expect(find.text('Saved'), findsOneWidget);
    expect(await savedItems(), [
      (title: 'Why can we hope?', link: null),
      (title: 'Family video', link: 'https://example.org/family'),
      (title: 'Tract on peace', link: null),
    ]);
    expect((await records.logContext(mary))!.draft, isNull);
    await tester.pump(const Duration(seconds: 11));
    await closeReal(tester, records);
  });

  testWidgets('an item taken off is offered again', (tester) async {
    setScreen(tester);
    await open(tester);
    await tester.tapText('Left or shown');
    await tester.tapText('Why can we hope?');
    await tester.tapText('Why can we hope?');
    expect(find.text('Used before'), findsOneWidget);
    await tester.tapNamed('Back');
    expect(find.text('Nothing'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect((await records.logContext(mary))!.draft, isNull);
    await closeReal(tester, records);
  });

  testWidgets('closing keeps them, and they are there again', (tester) async {
    setScreen(tester);
    await open(tester);
    await tester.tapText('Left or shown');
    await addItem(tester, 'A slip');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 item'), findsOneWidget);
    await tester.tapNamed('Close and keep a draft');
    // Today may offer a lock, now that there are several people.
    expect(find.textContaining('lock the app'), findsOneWidget);
    await tester.tapText('Not now');
    goTo(tester, '/log/$mary');
    await tester.pumpAndSettle();
    expect(find.text('1 item'), findsOneWidget);
    await tester.tapText('Left or shown');
    expect(find.text('A slip'), findsOneWidget);
    await tester.tapNamed('Back');
    await closeReal(tester, records);
  });

  testWidgets('not at home keeps them in the draft, and Undo leaves no trace', (
    tester,
  ) async {
    setScreen(tester);
    await open(tester);
    final before = await visits();
    await tester.tapText('Left or shown');
    await addItem(tester, 'A slip');
    await tester.tapNamed('Back');
    await tester.tapText('Not at home');
    expect(find.textContaining('stays here as a draft'), findsOneWidget);
    await tester.tap(find.widgetWithText(RsButton, 'Not at home'));
    await tester.pumpAndSettle();
    expect(await visits(), before + 1);
    expect(await savedItems(), isEmpty);
    expect(find.textContaining('lock the app'), findsOneWidget);
    await tester.tapText('Not now');
    await tester.tapText('Undo');
    expect(await visits(), before);
    expect(find.text('1 item'), findsOneWidget);
    await tester.pump(const Duration(seconds: 11));
    await closeReal(tester, records);
  });

  testWidgets('a failed save keeps them, and unused they are not stored', (
    tester,
  ) async {
    setScreen(tester);
    final memory = MemoryRecords.sample(now: testNow);
    await pumpApp(tester, records: memory, at: '/log/mary');
    await tester.tapText('Left or shown');
    await addItem(tester, 'A slip');
    await tester.tapNamed('Back');
    memory.failWith = SaveProblem.unknown;
    await tester.tapText('Save');
    expect(memory.visitCount, 0);
    expect(find.text('1 item'), findsOneWidget);
    memory.failWith = null;
    await tester.tapText('Save');
    expect(memory.lastVisit('mary')!.items, [(title: 'A slip', link: null)]);

    goTo(tester, '/log/grace');
    await tester.pumpAndSettle();
    await tester.tapText('Save');
    expect(memory.lastVisit('grace')!.items, isEmpty);
    expect(memory.draftOf('grace'), isNull);
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
  });

  testWidgets('spoken labels', (tester) async {
    final handle = tester.ensureSemantics();
    setScreen(tester);
    await open(tester);
    expect(
      find.semantics.byLabel('Left or shown\nNothing'),
      isSemantics(isButton: true),
    );
    await tester.tapText('Left or shown');
    expect(find.semantics.byLabel('Back'), findsOne);
    expect(
      find.semantics.byLabel(_field),
      isSemantics(isTextField: true, label: _field),
    );
    await addItem(tester, 'A slip');
    expect(
      find.semantics.byLabel('A slip\nTake off'),
      isSemantics(isButton: true),
    );
    expect(
      find.semantics.byLabel(
        'Why can we hope?\nLast time: Up to the second question',
      ),
      isSemantics(isButton: true),
    );
    await tester.tapNamed('Back');
    expect(
      find.semantics.byLabel('Left or shown\n1 item'),
      isSemantics(isButton: true),
    );
    handle.dispose();
    await closeReal(tester, records);
  });

  for (final font in FontChoice.values) {
    for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0)]) {
      testWidgets('fits: ${font.name}, $width wide, ${scale * 100} %', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        setScreen(tester, width: width, height: 2400, scale: scale);
        await open(tester, font: font);
        await tester.tapText('Left or shown');
        await addItem(tester, 'A long title about looking after your family');
        await tester.write(_field, 'https://example.org/family');
        expectTextFits(tester, reason: 'typing');
        await expectReachable(tester);
        await tester.tapText('Add');
        expect(find.text('Take off'), findsNWidgets(2));
        expect(find.text('Used before'), findsOneWidget);
        expectTextFits(tester, reason: 'items');
        await expectReachable(tester);
        await tester.tapNamed('Back');
        expect(find.text('2 items'), findsOneWidget);
        expectTextFits(tester, reason: 'form');
        await expectReachable(tester);
        handle.dispose();
        await closeReal(tester, records);
      });
    }
  }
}

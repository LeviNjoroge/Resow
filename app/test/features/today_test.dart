import 'dart:async';
import 'dart:ui' show AppLifecycleState;

import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/data_errors.dart';
import 'package:resow/core/data/memory_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/features/when.dart';

import 'package:resow/core/routing/routes.dart';

import '../widgets/harness.dart';

void main() {
  setUpAll(loadFonts);

  for (final font in FontChoice.values) {
    for (final width in [390.0, 320.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('fits: ${font.name}, $width wide, ${scale * 100} %', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          setScreen(tester, width: width, scale: scale);
          await pumpApp(tester, font: font);
          expectTextFits(tester, reason: 'due');
          await expectReachable(tester);
          await pumpApp(
            tester,
            font: font,
            records: MemoryRecords(now: testNow),
          );
          expectTextFits(tester, reason: 'empty');
          await expectReachable(tester);
          handle.dispose();
        });
      }
    }
  }

  testWidgets('the next person is large, the others are one line each', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(tester);
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(find.text('2:00\u00A0pm'), findsOneWidget);
    expect(find.text('Pick up at why we can trust the Bible.'), findsOneWidget);
    expect(find.text('Log visit'), findsOneWidget);
    expect(find.text('4:30\u00A0pm, for Daniel'), findsOneWidget);
    expect(find.text('Overdue since Tuesday'), findsOneWidget);
    // Topics of the others wait behind a tap.
    expect(find.text('Ask how the interview went.'), findsNothing);
  });

  testWidgets('spoken labels: rows, tabs and buttons', (tester) async {
    final handle = tester.ensureSemantics();
    setScreen(tester);
    await pumpApp(tester);
    expect(
      find.semantics.byLabel('Grace Achieng\n4:30\u00A0pm, for Daniel'),
      findsOne,
    );
    expect(
      tester.getSemantics(find.text('Log visit')),
      isSemantics(label: 'Log visit', isButton: true, hasTapAction: true),
    );
    for (final tab in ['People', 'Map', 'Schedule', 'More']) {
      expect(
        tester.getSemantics(find.text(tab)),
        isSemantics(label: tab, isButton: true, isSelected: false),
      );
    }
    handle.dispose();
  });

  testWidgets('nothing planned still lists who is overdue', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      records: MemoryRecords(now: testNow)
        ..add(
          id: 'a',
          name: 'Peter Otieno',
          plan: const LocalSlot(2026, 12, 12, 9, 0),
        ),
    );
    expect(find.text('Nothing planned today'), findsOneWidget);
    expect(find.text('Overdue since 12\u00A0December'), findsOneWidget);
    expect(find.text('Log visit'), findsNothing);
  });

  testWidgets('loading shows only the title, then the people', (tester) async {
    setScreen(tester);
    final gate = Completer<void>();
    await pumpApp(
      tester,
      settle: false,
      open: () async {
        await gate.future;
        return MemoryRecords.sample(now: testNow);
      },
    );
    await tester.pump(const Duration(seconds: 1));
    // The title and the tab.
    expect(find.text('Today'), findsNWidgets(2));
    expect(find.text('Nobody here yet'), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Mary Wanjiru'), findsOneWidget);
  });

  testWidgets('records that do not open can be tried again', (tester) async {
    setScreen(tester);
    var tries = 0;
    await pumpApp(
      tester,
      open: () async {
        if (tries++ == 0) throw StateError('broken');
        return MemoryRecords.sample(now: testNow);
      },
    );
    expect(find.text('Your records could not be opened.'), findsOneWidget);
    await tester.pump(const Duration(minutes: 1));
    expect(tries, 1, reason: 'nothing is retried behind the scenes');
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Mary Wanjiru'), findsOneWidget);
  });

  testWidgets('says why records did not open, and only offers what can help', (
    tester,
  ) async {
    setScreen(tester, width: 320, scale: 2);
    for (final (problem, words, retry) in [
      (OpenProblem.keyMissing, 'the phone has lost the key', false),
      (OpenProblem.newerVersion, 'newer version of Resow', false),
      (OpenProblem.storageFull, 'the phone is full', true),
      (OpenProblem.notKept, 'private window', false),
      (OpenProblem.openElsewhere, 'open in another tab', true),
      (OpenProblem.cannotUnlock, 'could not be opened', true),
    ]) {
      for (final at in ['/', Routes.logVisit('mary')]) {
        await pumpApp(
          tester,
          at: at,
          open: () async => throw RecordsUnavailable(problem),
        );
        expect(find.textContaining(words), findsOneWidget);
        expect(
          find.text('Try again'),
          retry ? findsOneWidget : findsNothing,
          reason: '$problem at $at',
        );
      }
    }
  });

  testWidgets('follows the phone when it uses 24 hours', (tester) async {
    setScreen(tester, clock24: true);
    await pumpApp(tester);
    expect(find.text('14:00'), findsOneWidget);
    expect(find.text('16:30, for Daniel'), findsOneWidget);
  });

  testWidgets('a new day is noticed when the app comes back', (tester) async {
    setScreen(tester);
    var now = testNow();
    await pumpApp(tester, now: () => now);
    now = DateTime(2026, 12, 28, 8);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('Nothing planned today'), findsOneWidget);
    expect(find.text('Overdue since Sunday'), findsOneWidget);
  });

  test('days in words', () {
    final when = When(now: testNow());
    LocalSlot day(int m, int d, [int y = 2026]) => LocalSlot(y, m, d, 14, 5);
    expect(when.overdue(day(12, 26)), 'Overdue since Saturday');
    expect(when.overdue(day(12, 21)), 'Overdue since Monday');
    expect(when.overdue(day(12, 20)), 'Overdue since 20\u00A0December');
    expect(
      when.overdue(day(12, 12, 2025)),
      'Overdue since 12\u00A0December\u00A02025',
    );
    expect(when.planned(day(12, 28)), 'Monday, 2:05\u00A0pm');
    expect(when.planned(day(1, 2, 2027)), 'Saturday, 2:05\u00A0pm');
    expect(
      when.planned(day(1, 3, 2027)),
      'Sunday 3\u00A0January, 2:05\u00A0pm',
    );
    expect(when.time(0, 0), '12:00\u00A0am');
    expect(when.time(12, 0), '12:00\u00A0pm');
    expect(When(now: testNow(), clock24: true).time(9, 5), '09:05');
  });
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/memory_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/core/widgets/rs_buttons.dart';
import 'package:resow/core/widgets/rs_tap.dart';

import '../widgets/harness.dart';

const suggested = LocalSlot(2027, 1, 2, 14, 0);

void main() {
  setUpAll(loadFonts);

  late MemoryRecords records;
  setUp(() => records = MemoryRecords.sample(now: testNow));

  Finder note(int i) => find.byType(EditableText).at(i);
  Finder named(String label) =>
      find.byWidgetPredicate((w) => w is RsTap && w.label == label);

  Future<void> open(WidgetTester tester) async {
    setScreen(tester);
    await pumpApp(tester, records: records);
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
  }

  /// Taps the switch, then the button in the sheet that asks.
  Future<void> notAtHome(WidgetTester tester) async {
    await tester.tap(find.text('Not at home'));
    await tester.pumpAndSettle();
    expect(find.text('Log as not at home?'), findsOneWidget);
    await tester.tap(find.widgetWithText(RsButton, 'Not at home'));
    await tester.pumpAndSettle();
  }

  /// Lets the toast's timer finish, so the test ends cleanly.
  Future<void> tidy(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
  }

  for (final font in FontChoice.values) {
    for (final width in [390.0, 320.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('fits: ${font.name}, $width wide, ${scale * 100} %', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          setScreen(tester, width: width, height: 1600, scale: scale);
          await pumpApp(tester, font: font, records: records, at: '/log/mary');
          await tester.enterText(
            note(0),
            'Read Psalm 37 together. She asked about her mother.',
          );
          await tester.pumpAndSettle();
          expectTextFits(tester, reason: 'form');
          await expectReachable(tester);

          await tester.tap(find.text('Next visit'));
          await tester.pumpAndSettle();
          await expectReachable(tester);
          expect(tester.takeException(), isNull);
          await tester.tap(find.text('Another day or time'));
          await tester.pumpAndSettle();
          expectTextFits(tester, reason: 'calendar');
          // Days may be narrower than 48 only under 360.
          if (width >= 360) await expectReachable(tester);
          await tester.tap(find.text('Time'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          handle.dispose();
        });
      }
    }
  }

  testWidgets('save stores the words and the suggestion, once', (tester) async {
    records.delay = const Duration(milliseconds: 100);
    await open(tester);
    await tester.enterText(note(0), 'Read Psalm 37.');
    await tester.enterText(note(1), 'Why do we grow old?');
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Not at home'));
    expect(find.text('Saved'), findsNothing, reason: 'not stored yet');
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Grace Achieng'), findsOneWidget);
    expect(find.text('Mary Wanjiru'), findsNothing);
    expect(records.visitCount, 1);
    final visit = records.lastVisit('mary')!;
    expect(visit.outcome, VisitOutcome.met);
    expect(visit.discussed, 'Read Psalm 37.');
    expect(visit.nextTopic, 'Why do we grow old?');
    expect(visit.next, suggested);
    expect(records.draftOf('mary'), isNull);
    await tidy(tester);
    expect(find.text('Saved'), findsNothing);
    expect(records.draftOf('mary'), isNull, reason: 'no draft comes back');
  });

  testWidgets('not at home asks first, and no answer changes nothing', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Not at home'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This counts as today\u2019s visit. Plans for later days stay.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.enterText(note(0), 'She was leaving.');
    await tester.pump(const Duration(seconds: 1));
    for (final leave in [
      () => tester.tap(find.text('Cancel')),
      () => tester.tapAt(const Offset(10, 10)),
      () => tester.binding.handlePopRoute(),
    ]) {
      await tester.tap(find.text('Not at home'));
      await tester.pumpAndSettle();
      expect(find.textContaining('stays here as a draft'), findsOneWidget);
      await leave();
      await tester.pumpAndSettle();
      expect(find.text('Log as not at home?'), findsNothing);
      expect(find.text('She was leaving.'), findsOneWidget);
      expect(records.visitCount, 0);
    }
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(records.lastVisit('mary')!.outcome, VisitOutcome.met);
    await tidy(tester);
  });

  testWidgets('the not at home question fits', (tester) async {
    setScreen(tester, width: 320, height: 1600, scale: 2);
    for (final font in FontChoice.values) {
      await pumpApp(tester, font: font, records: records, at: '/log/mary');
      await tester.enterText(note(0), 'Words');
      await tester.tap(find.text('Not at home'));
      await tester.pumpAndSettle();
      await expectReachable(tester);
      expect(tester.takeException(), isNull);
      // Lets the draft be written.
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('not at home saves once answered, and Undo puts it all back', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(note(0), 'She was leaving.');
    await notAtHome(tester);
    expect(records.lastVisit('mary')!.outcome, VisitOutcome.notHome);
    expect(records.lastVisit('mary')!.discussed, '');
    expect(find.text('Not at home'), findsOneWidget);
    expect(find.text('Mary Wanjiru'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(records.visitCount, 0);
    // Back where the slip was made, with the words still there.
    expect(find.text('She was leaving.'), findsOneWidget);
    await tester.tap(named('Close and keep a draft'));
    await tester.pumpAndSettle();
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(find.text('2:00\u00A0pm'), findsOneWidget);
    await tidy(tester);
  });

  testWidgets('closing and the back gesture keep a draft', (tester) async {
    await open(tester);
    await tester.enterText(note(0), 'First words');
    await tester.tap(named('Close and keep a draft'));
    await tester.pumpAndSettle();
    expect(records.draftOf('mary')!.discussed, 'First words');
    await tester.tap(find.text('Log visit'));
    await tester.pumpAndSettle();
    expect(find.text('First words'), findsOneWidget);
    await tester.enterText(note(1), 'More');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Log visit'), findsOneWidget);
    expect(records.draftOf('mary')!.nextTopic, 'More');
    expect(records.draftOf('mary')!.discussed, 'First words');
  });

  testWidgets('typing is stored while it goes on, for when the app is killed', (
    tester,
  ) async {
    await open(tester);
    for (var i = 1; i <= 10; i++) {
      await tester.enterText(note(0), 'word ' * i);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(records.draftOf('mary')!.discussed.length, greaterThan(30));
    await tester.enterText(note(0), 'last');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(records.draftOf('mary')!.discussed, 'last');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  });

  testWidgets('a failed save keeps the words and can be tried again', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(note(0), 'Keep me');
    records.failWith = SaveProblem.storageFull;
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This did not save because the phone is full. Your words are still '
        'here. Free some space, then try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Keep me'), findsOneWidget);
    records.failWith = SaveProblem.unknown;
    await notAtHome(tester);
    expect(
      find.text('This did not save. Your words are still here. Try again.'),
      findsOneWidget,
    );
    records.failWith = null;
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(records.lastVisit('mary')!.discussed, 'Keep me');
    await tidy(tester);
  });

  testWidgets('a draft that cannot be stored is not thrown away silently', (
    tester,
  ) async {
    await open(tester);
    records.failWith = SaveProblem.unknown;
    await tester.enterText(note(0), 'Keep me');
    await tester.tap(named('Close and keep a draft'));
    await tester.pumpAndSettle();
    expect(find.text('Keep me'), findsOneWidget);
    expect(find.textContaining('This did not save.'), findsOneWidget);
    await tester.tap(named('Close and keep a draft'));
    await tester.pumpAndSettle();
    expect(find.text('Log visit'), findsOneWidget);
  });

  testWidgets('next visit: decide later', (tester) async {
    await open(tester);
    await tester.tap(find.text('Next visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Decide later'));
    await tester.pumpAndSettle();
    expect(find.text('Decide later'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(records.draftOf('mary')!.decideLater, isTrue);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(records.lastVisit('mary')!.next, isNull);
    await tidy(tester);
  });

  testWidgets('next visit: another day and time', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await tester.tap(find.text('Next visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Another day or time'));
    await tester.pumpAndSettle();
    expect(find.text('January'), findsOneWidget);
    expect(
      find.semantics.byLabel('Saturday 2 January 2027'),
      isSemantics(isSelected: true, isButton: true),
    );
    await tester.tap(named('December'));
    await tester.pumpAndSettle();
    expect(find.text('December'), findsOneWidget);
    // Yesterday is off, today is not.
    expect(
      tester.widget<RsTap>(named('Saturday 26 December 2026')).onTap,
      isNull,
    );
    expect(
      tester.widget<RsTap>(named('Sunday 27 December 2026')).onTap,
      isNotNull,
    );
    expect(find.semantics.byLabel('November'), findsNothing);
    await tester.tap(named('January'));
    await tester.pumpAndSettle();
    await tester.tap(named('Tuesday 12 January 2027'));
    await tester.tap(find.text('Time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2:30\u00A0pm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    const words = 'Tuesday 12\u00A0January, 2:30\u00A0pm';
    expect(find.text(words), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(records.draftOf('mary')!.next, const LocalSlot(2027, 1, 12, 14, 30));

    // The sheet now offers both the suggestion and the chosen day.
    await tester.tap(find.text('Next visit'));
    await tester.pumpAndSettle();
    expect(find.text(words), findsNWidgets(2));
    await tester.tap(find.text('Saturday, 2:00\u00A0pm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(records.lastVisit('mary')!.next, suggested);
    await tidy(tester);
    handle.dispose();
  });

  testWidgets('spoken labels', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    for (final label in [
      'Close and keep a draft',
      'Hold to record a voice note',
      'Save',
    ]) {
      expect(find.semantics.byLabel(label), findsOne, reason: label);
    }
    expect(
      find.semantics.byLabel('What you talked about'),
      isSemantics(isTextField: true, label: 'What you talked about'),
    );
    expect(
      tester.getSemantics(find.text('Met')),
      isSemantics(label: 'Met', isButton: true, isSelected: true),
    );
    await tester.tap(named('Hold to record a voice note'));
    await tester.pumpAndSettle();
    expect(find.text('Voice notes come later'), findsOneWidget);
    await tidy(tester);
    handle.dispose();
  });

  testWidgets('someone who no longer exists', (tester) async {
    setScreen(tester);
    await pumpApp(tester, records: records, at: '/log/gone');
    expect(
      find.text('This person is no longer in your records.'),
      findsOneWidget,
    );
    await tester.tap(named('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Mary Wanjiru'), findsOneWidget);
  });
}

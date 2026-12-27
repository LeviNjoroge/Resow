import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/data/plans.dart';
import 'package:resow/core/reminders/reminders.dart';
import 'package:resow/core/routing/routes.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/core/widgets/rs_month.dart';
import 'package:resow/features/schedule/wheel.dart';

import '../widgets/fake_reminders.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';

const _today = LocalSlot(2026, 12, 27, 14, 0);

Future<Map<String, String>> _people(DriftRecords records) async {
  final ids = <String, String>{};
  for (final (name, emoji, slot) in [
    ('Peter Otieno', '🌻', const LocalSlot(2026, 12, 22, 17, 0)),
    ('Mary Wanjiru', '🌿', _today),
    ('Mama Njeri at the fruit stall', '🥭', const LocalSlot(2027, 1, 2, 10, 0)),
    ('Anna Chebet', '🍀', null),
  ]) {
    final id = await records.addPerson(
      PersonDetails(name: name, avatar: (kind: AvatarKind.emoji, value: emoji)),
    );
    ids[name] = id;
    if (slot != null) await records.planVisit(id, slot);
  }
  return ids;
}

Future<void> _pioneer(DriftRecords records) async {
  await _people(records);
  await records.savePioneerKind(PioneerKind.regular);
  await records.saveMinistryTime(
    '2026-12-20',
    const MinistryTime(28 * 60 + 30),
  );
  await records.saveMinistryTime(
    '2026-12-27',
    const MinistryTime(150, 'Market'),
  );
}

Finder _day(int day) =>
    find.descendant(of: find.byType(RsMonth), matching: find.text('$day'));

void main() {
  setUpAll(loadFonts);

  for (final font in FontChoice.values) {
    testWidgets('everything fits at 320 px and 200 %: ${font.name}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      setScreen(tester, width: 320, scale: 2);
      late Map<String, String> ids;
      final records = await pumpReal(
        tester,
        at: Routes.schedule,
        font: font,
        overrides: [reminderDeviceProvider.overrideWithValue(FakeReminders())],
        seed: (records) async {
          ids = await _people(records);
          await _pioneer(records);
        },
      );
      for (final route in [
        Routes.schedule,
        Routes.plan,
        Routes.planFor(ids['Mary Wanjiru']!),
        Routes.hours('2026-12-27'),
        Routes.summary,
        Routes.pioneer,
      ]) {
        goTo(tester, route);
        await tester.pumpAndSettle();
        expectTextFits(tester, reason: route);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
      await closeReal(tester, records);
    });
  }

  testWidgets('today is chosen, with its visits underneath', (tester) async {
    final handle = tester.ensureSemantics();
    setScreen(tester);
    final records = await pumpReal(tester, at: Routes.schedule, seed: _people);
    expect(find.text('December'), findsOneWidget);
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(find.text('2:00\u00A0pm'), findsOneWidget);
    expect(
      find.semantics.byLabel('Tuesday 22 December 2026, has visits'),
      findsOne,
    );
    expect(find.text('hours'), findsNothing);
    await tester.tap(_day(22));
    await tester.pumpAndSettle();
    expect(find.text('Peter Otieno'), findsOneWidget);
    expect(find.text('Mary Wanjiru'), findsNothing);

    await tester.tap(find.bySemanticsLabel('January'));
    await tester.pumpAndSettle();
    expect(find.text('January'), findsOneWidget);
    await tester.tap(_day(2));
    await tester.pumpAndSettle();
    expect(find.text('Mama Njeri at the fruit stall'), findsOneWidget);
    handle.dispose();
    await closeReal(tester, records);
  });

  testWidgets('the last day of a long month is kept inside a short one', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    setScreen(tester);
    final records = await pumpReal(
      tester,
      at: Routes.schedule,
      now: () => DateTime(2027, 1, 31, 9),
    );
    await tester.tap(find.bySemanticsLabel('February'));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Sunday 28 February 2027'), findsOne);
    expect(tester.widget<RsMonth>(find.byType(RsMonth)).chosen.day, 28);
    handle.dispose();
    await closeReal(tester, records);
  });

  testWidgets('a visit is planned: who, when, and back to the month', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    setScreen(tester);
    late Map<String, String> ids;
    final records = await pumpReal(
      tester,
      at: Routes.schedule,
      seed: (records) async => ids = await _people(records),
    );
    await tester.tap(find.bySemanticsLabel('Plan a visit'));
    await tester.pumpAndSettle();
    expect(find.text('Overdue since Tuesday'), findsOneWidget);
    expect(find.text('Today, 2:00\u00A0pm'), findsOneWidget);
    // The next to visit is first, and people without a plan come last.
    expect(
      tester.getTopLeft(find.text('Peter Otieno')).dy,
      lessThan(tester.getTopLeft(find.text('Mary Wanjiru')).dy),
    );
    await tester.tap(find.text('Anna Chebet'));
    await tester.pumpAndSettle();
    expect(find.text('Remind me'), findsNothing, reason: 'no device here');
    expect(find.text('Cancel visit'), findsNothing);
    await tester.tap(_day(30));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(RsMonth), findsOneWidget);
    expect(find.text('Visit planned'), findsOneWidget);
    expect((await records.openPlan(ids['Anna Chebet']!))!.slot.day, 30);
    handle.dispose();
    await closeReal(tester, records);
  });

  testWidgets('a planned visit is cancelled only after asking', (tester) async {
    setScreen(tester);
    late Map<String, String> ids;
    final records = await pumpReal(
      tester,
      seed: (records) async => ids = await _people(records),
    );
    goTo(tester, Routes.planFor(ids['Mary Wanjiru']!));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(await records.openPlan(ids['Mary Wanjiru']!), isNotNull);
    await tester.tap(find.text('Cancel visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel visit').last);
    await tester.pumpAndSettle();
    expect(await records.openPlan(ids['Mary Wanjiru']!), isNull);
    expect(find.text('Visit cancelled'), findsOneWidget);
    await closeReal(tester, records);
  });

  testWidgets('a visit that does not save says so and stays', (tester) async {
    setScreen(tester);
    late Map<String, String> ids;
    final records = await pumpReal(
      tester,
      seed: (records) async => ids = await _people(records),
    );
    goTo(tester, Routes.planFor(ids['Mary Wanjiru']!));
    await tester.pumpAndSettle();
    // Deleted meanwhile, for example from another screen.
    await records.deletePerson(ids['Mary Wanjiru']!);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('This did not save. Try again.'), findsOneWidget);
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    await closeReal(tester, records);
  });

  testWidgets('hours: the meter, adding time and a note', (tester) async {
    final handle = tester.ensureSemantics();
    setScreen(tester);
    final records = await pumpReal(tester, at: Routes.schedule, seed: _pioneer);
    expect(find.text('31 of 50 hours'), findsOneWidget);
    expect(find.text('2\u00A0hours 30\u00A0minutes'), findsOneWidget);
    await tester.tap(find.text('31 of 50 hours'));
    await tester.pumpAndSettle();
    expect(find.text('27 December'), findsOneWidget);
    expect(find.text('2\u00A0hours'), findsOneWidget);
    expect(find.text('30\u00A0minutes'), findsOneWidget);

    // Dragging, tapping a neighbour and a screen reader all work.
    await tester.drag(find.byType(Wheel).first, const Offset(0, -48));
    await tester.pumpAndSettle();
    expect(find.text('3\u00A0hours'), findsOneWidget);
    await tester.tap(find.text('45'));
    await tester.pumpAndSettle();
    expect(find.text('45\u00A0minutes'), findsOneWidget);
    tester.semantics.increase(find.semantics.byLabel('Hours'));
    await tester.pumpAndSettle();
    expect(find.text('4\u00A0hours'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('33.25 of 50 hours'), findsOneWidget);
    final time = (await records.ministryTime('2026-12-27'))!;
    expect((time.minutes, time.note), (285, 'Market'));
    handle.dispose();
    await closeReal(tester, records);
  });

  testWidgets('pioneer mode is off until chosen, and the goal is typed', (
    tester,
  ) async {
    setScreen(tester);
    final records = await pumpReal(tester, at: Routes.pioneer);
    expect(find.text('Goal'), findsNothing);
    await tester.tap(find.text('Regular'));
    await tester.pumpAndSettle();
    expect(find.text('50\u00A0hours a month'), findsOneWidget);
    await tester.tap(find.text('Campaign'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not set'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Type a whole number of hours.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), '15');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('15\u00A0hours a month'), findsOneWidget);
    await closeReal(tester, records);
  });

  testWidgets('the summary is copied as text', (tester) async {
    setScreen(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    final records = await pumpReal(
      tester,
      at: Routes.summary,
      seed: (records) async {
        await _pioneer(records);
        final id = await records.addPerson(const PersonDetails(name: 'James'));
        await records.logVisit(
          NewVisit(personId: id, outcome: VisitOutcome.met),
        );
      },
    );
    expect(find.text('December'), findsOneWidget);
    await tester.tap(find.text('Copy as text'));
    await tester.pumpAndSettle();
    expect(copied, 'December 2026\nVisits: 1\nBible studies: 0\nHours: 31');
    expect(find.text('Copied'), findsOneWidget);
    await tester.tap(find.text('Last month'));
    await tester.pumpAndSettle();
    expect(find.text('November'), findsOneWidget);
    await closeReal(tester, records);
  });

  testWidgets('without pioneer mode there are no hours', (tester) async {
    setScreen(tester);
    final records = await pumpReal(tester, at: Routes.summary, seed: _people);
    expect(find.text('Visits'), findsOneWidget);
    expect(find.text('Hours'), findsNothing);
    await closeReal(tester, records);
  });
}

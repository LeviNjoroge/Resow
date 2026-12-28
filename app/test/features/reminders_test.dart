import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/reminders/reminders.dart';
import 'package:resow/core/routing/routes.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/core/widgets/rs_month.dart';

import '../widgets/fake_reminders.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';

const _today = LocalSlot(2026, 12, 27, 14, 0);
const _saturday = LocalSlot(2027, 1, 2, 10, 0);

void main() {
  setUpAll(loadFonts);

  late FakeReminders phone;
  late String mary;

  Future<DriftRecords> open(
    WidgetTester tester, {
    String at = '/',
    LocalSlot? slot = _today,
    bool on = false,
    bool names = true,
    FontChoice font = FontChoice.modern,
  }) => pumpReal(
    tester,
    at: at,
    font: font,
    overrides: [reminderDeviceProvider.overrideWithValue(phone)],
    seed: (records) async {
      mary = await records.addPerson(const PersonDetails(name: 'Mary Wanjiru'));
      if (slot != null) await records.planVisit(mary, slot);
      if (names) await records.saveReminderChoice(showNames: true);
      if (on) {
        phone.state = ReminderPermission.allowed;
        await records.saveReminderChoice(wanted: true, asked: true);
      }
    },
  );

  setUp(() => phone = FakeReminders());

  for (final font in FontChoice.values) {
    testWidgets('fits at 320 px and 200 %: ${font.name}', (tester) async {
      setScreen(tester, width: 320, scale: 2);
      for (final state in RemindersState.values) {
        phone = FakeReminders(available: state != RemindersState.unavailable);
        final on = state == RemindersState.on;
        final records = await open(
          tester,
          at: Routes.reminders,
          on: on,
          font: font,
        );
        if (state == RemindersState.blocked) {
          await tester.tap(find.text('Turn on'));
          await tester.pumpAndSettle();
          expectTextFits(tester, reason: 'the question');
          phone.answer = false;
          await tester.ensureVisible(find.text('Turn on').last);
          await tester.tap(find.text('Turn on').last);
          await tester.pumpAndSettle();
        }
        expectTextFits(tester, reason: state.name);
        await expectReachable(tester);
        await closeReal(tester, records);
      }
    });
  }

  testWidgets('planning the first visit explains, then asks the phone', (
    tester,
  ) async {
    setScreen(tester);
    final records = await open(tester, at: Routes.schedule, slot: null);
    await tester.tap(find.bySemanticsLabel('Plan a visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mary Wanjiru'));
    await tester.pumpAndSettle();
    expect(find.text('1\u00A0day and 1\u00A0hour before'), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.byType(RsMonth), matching: find.text('31')),
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Get a reminder'), findsOneWidget);
    expect(
      find.text(
        'Resow can remind you before a visit. Reminders may show a name, '
        'which you can hide in More.',
      ),
      findsOneWidget,
    );
    expect(phone.asked, 0, reason: 'nothing before the explanation');
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    expect(phone.asked, 1);
    expect(phone.waiting, hasLength(3));
    expect(phone.waiting.first.title, 'Time to resow with Mary');
    await closeReal(tester, records);
  });

  testWidgets('"Not now" is remembered, also after Log visit', (tester) async {
    setScreen(tester);
    final records = await open(tester);
    Future<void> logVisit() async {
      goTo(tester, '/');
      await tester.pumpAndSettle();
      goTo(tester, Routes.logVisit(mary));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    await logVisit();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(phone.asked, 0);
    await logVisit();
    expect(find.text('Get a reminder'), findsNothing);
    await closeReal(tester, records);
  });

  testWidgets('reminders follow every change to a plan', (tester) async {
    setScreen(tester);
    final records = await open(tester, slot: _saturday, on: true);
    Future<List<ReminderOpens>> after(Future<void> change) async {
      await change;
      await tester.pumpAndSettle();
      return [for (final r in phone.waiting) r.opens];
    }

    expect(phone.waiting, hasLength(3));
    final first = phone.waiting.first.at;
    expect(first, DateTime(2027, 1, 1, 10));

    await after(records.planVisit(mary, _today));
    // One hour before is this very moment, so only the nudge is left.
    expect(phone.waiting.single.opens, ReminderOpens.logVisit);

    expect(await after(records.planVisit(mary, _saturday, before: [])), [
      ReminderOpens.logVisit,
    ]);
    await after(records.planVisit(mary, _saturday));
    await after(records.saveReminderChoice(showNames: false));
    expect(phone.waiting.first.title, 'You have a visit planned');
    await after(records.saveReminderChoice(before: [30]));
    expect(phone.waiting, hasLength(2));

    expect(await after(records.markDoNotReturn(mary)), isEmpty);
    await records.undoDoNotReturn(mary);
    await after(records.planVisit(mary, _saturday));
    expect(phone.waiting, isNotEmpty);
    expect(await after(records.markDoNotCall(mary)), isEmpty);
    await closeReal(tester, records);
  });

  testWidgets('a logged visit gets no nudge', (tester) async {
    setScreen(tester);
    final records = await open(tester, on: true);
    expect(phone.waiting.single.title, 'Did you visit Mary?');
    await records.logVisit(
      NewVisit(personId: mary, outcome: VisitOutcome.notHome),
    );
    await tester.pumpAndSettle();
    expect(phone.waiting, isEmpty);
    await closeReal(tester, records);
  });

  testWidgets('names stay out of reminders until they are asked for', (
    tester,
  ) async {
    setScreen(tester);
    final records = await open(tester, slot: _saturday, on: true, names: false);
    expect(phone.waiting, hasLength(3));
    for (final reminder in phone.waiting) {
      expect('${reminder.title} ${reminder.body}', isNot(contains('Mary')));
    }
    await closeReal(tester, records);
  });

  testWidgets('one failed sync does not stop the next', (tester) async {
    setScreen(tester);
    final records = await open(tester, slot: null, on: true);
    phone.failSync = true;
    await records.planVisit(mary, _saturday);
    await tester.pumpAndSettle();
    expect(phone.waiting, isEmpty);
    phone.failSync = false;
    await records.planVisit(mary, _saturday, before: [60]);
    await tester.pumpAndSettle();
    expect(phone.waiting, hasLength(2));
    await closeReal(tester, records);
  });

  testWidgets('tapping a reminder opens the person or Log visit', (
    tester,
  ) async {
    setScreen(tester);
    final records = await open(tester, on: true);
    phone.taps.add(phone.waiting.single.payload);
    await tester.pumpAndSettle();
    expect(find.text('What you talked about'), findsOneWidget);
    phone.taps.add('not ours');
    await tester.pumpAndSettle();
    expect(find.text('What you talked about'), findsOneWidget);
    expect(routeOfReminder('a/1|2|3|person|x'), Routes.person('x'));
    expect(routeOfReminder('a/1|2|3|today|x'), Routes.today);
    expect(routeOfReminder(''), isNull);
    await closeReal(tester, records);
  });

  testWidgets('choices on the Reminders page', (tester) async {
    setScreen(tester);
    final records = await open(
      tester,
      at: Routes.reminders,
      slot: _saturday,
      on: true,
    );
    expect(find.text('1\u00A0hour after'), findsOneWidget);
    await tester.tap(find.text('1\u00A0hour before'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add another'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3\u00A0hours before'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask me to log a visit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2\u00A0hours after'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Names in reminders'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hidden'));
    await tester.pumpAndSettle();
    final choices = await records.watchReminderChoices().first;
    expect(choices.before, [1440, 180]);
    expect(choices.nudgeAfter, 120);
    expect(choices.showNames, isFalse);

    await tester.tap(find.text('Turn off'));
    await tester.pumpAndSettle();
    expect(phone.waiting, isEmpty);
    expect(find.text('Reminders are off'), findsOneWidget);
    await closeReal(tester, records);
  });

  testWidgets('a phone that refuses is said in words', (tester) async {
    setScreen(tester);
    phone.answer = false;
    final records = await open(tester, at: Routes.reminders);
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turn on').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Allow notifications for Resow in your phone’s settings.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Open settings'));
    expect(phone.openedSettings, 1);
    await closeReal(tester, records);
  });

  testWidgets('a failure to turn on can be tried again', (tester) async {
    setScreen(tester);
    phone.answer = null;
    final records = await open(tester, at: Routes.reminders);
    await tester.tap(find.text('Turn on'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turn on').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Reminders could not be turned on. Try again later.'),
      findsOneWidget,
    );
    expect(find.text('Turn on'), findsOneWidget);
    await closeReal(tester, records);
  });
}

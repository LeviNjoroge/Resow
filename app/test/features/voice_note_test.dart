import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';

import 'package:resow/features/log_visit/voice_button.dart';

import '../widgets/devices.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';

const _mic = 'Hold to record a voice note';

void main() {
  setUpAll(loadFonts);

  late FakeDevice device;
  late DriftRecords records;
  late String mary;
  setUp(() => device = FakeDevice()..allowed = true);

  Future<void> open(WidgetTester tester, {bool tap = false}) async {
    setScreen(tester);
    records = await pumpReal(
      tester,
      sample: true,
      overrides: [
        ...device.overrides,
        if (tap) tapToRecordProvider.overrideWithValue(true),
      ],
    );
    mary = await idOf(records, 'Mary');
    await tester.tapText('Not now');
    await tester.tapText('Log visit');
  }

  Future<TestGesture> hold(WidgetTester tester) async {
    final finger = await tester.startGesture(tester.getCenter(named(_mic)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    return finger;
  }

  Future<void> tidy(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    await closeReal(tester, records);
  }

  Future<int> kept() async =>
      (await records.watchDraftRecordings(mary).first).length;

  testWidgets('hold, speak, let go, and Save keeps it with the visit', (
    tester,
  ) async {
    await open(tester);
    final finger = await hold(tester);
    expect(device.recording, isTrue);
    expect(find.text('Recording, 0:00'), findsOneWidget);
    expect(find.text('Let go to save.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 12));
    expect(find.text('Recording, 0:12'), findsOneWidget);
    await finger.up();
    await tester.pumpAndSettle();
    expect(device.recording, isFalse);
    expect(find.text('Let go to save.'), findsNothing);
    expect(find.text('0:12'), findsOneWidget);

    await tester.tapText('Save');
    final visit = (await records.watchPerson(mary).first)!.visits.first;
    final note = (await records.watchVoiceNotes(mary).first).single;
    expect(note.visitId, visit.id);
    expect(await records.readMedia(note.media), [1, 2, 3]);
    expect(await kept(), 0);
    await tidy(tester);
  });

  testWidgets('asks for the microphone once, after saying why', (tester) async {
    device.allowed = false;
    await open(tester);
    final finger = await hold(tester);
    await tester.pumpAndSettle();
    await finger.up();
    expect(device.asked, 0);
    expect(find.text('Record a voice note'), findsOneWidget);
    expect(
      find.text(
        'Resow records only while you hold the button. Recordings stay on '
        'this phone.',
      ),
      findsOneWidget,
    );
    await tester.tapText('Continue');
    expect(device.asked, 1);
    expect(device.recording, isFalse);
    expect(find.text('Hold the microphone to record.'), findsOneWidget);
    await tidy(tester);
  });

  testWidgets('says so when the microphone is refused', (tester) async {
    device
      ..allowed = false
      ..saysYes = false;
    await open(tester);
    await tester.tapNamed(_mic);
    await tester.tapText('Continue');
    expect(
      find.text(
        'The microphone is off for Resow. You can allow it in settings.',
      ),
      findsOneWidget,
    );
    await tidy(tester);
  });

  testWidgets('a tap records nothing while the policy says hold', (
    tester,
  ) async {
    await open(tester);
    await tester.tapNamed(_mic);
    expect(find.text('Start recording'), findsNothing);
    expect(find.text('Hold the microphone to record.'), findsOneWidget);
    expect(device.recording, isFalse);
    await tidy(tester);
  });

  testWidgets('a tap offers start and stop, for who cannot hold', (
    tester,
  ) async {
    await open(tester, tap: true);
    await tester.tapNamed(_mic);
    expect(device.recording, isFalse);
    await tester.tapText('Start recording');
    expect(device.recording, isTrue);
    await tester.tapText('Do not keep');
    expect(await kept(), 0);

    await tester.tapNamed(_mic);
    await tester.tapText('Start recording');
    await tester.tapText('Stop and keep');
    expect(await kept(), 1);
    await tidy(tester);
  });

  testWidgets('stops at five minutes and keeps it', (tester) async {
    await open(tester);
    final finger = await hold(tester);
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(device.recording, isFalse);
    expect(await kept(), 1);
    await finger.up();
    await tidy(tester);
  });

  testWidgets('stops when the app is left', (tester) async {
    await open(tester);
    final finger = await hold(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(device.recording, isFalse);
    expect(await kept(), 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await finger.up();
    await tidy(tester);
  });

  testWidgets('a slip of the finger records nothing', (tester) async {
    device.recorded = const Duration(milliseconds: 400);
    await open(tester);
    final finger = await hold(tester);
    await finger.up();
    await tester.pumpAndSettle();
    expect(await kept(), 0);
    expect(find.text('Hold the microphone while you speak.'), findsOneWidget);
    await tidy(tester);
  });

  testWidgets('a microphone that does not start says so', (tester) async {
    device.failsToStart = true;
    await open(tester);
    final finger = await hold(tester);
    await tester.pumpAndSettle();
    await finger.up();
    expect(
      find.text('The microphone did not start. Try again.'),
      findsOneWidget,
    );
    await tidy(tester);
  });

  testWidgets('waits like typed words when the page is closed, and through a '
      'miss', (tester) async {
    await open(tester);
    final finger = await hold(tester);
    await finger.up();
    await tester.pumpAndSettle();
    await tester.tapNamed('Close and keep a draft');
    await tester.tapText('Log visit');
    expect(find.text('Voice note'), findsOneWidget);

    await tester.tapText('Not at home');
    expect(
      find.textContaining('What you wrote or recorded stays here as a draft.'),
      findsOneWidget,
    );
    await tester.tapText('Not at home');
    expect(await kept(), 1);
    expect(
      (await records.watchPerson(mary).first)!.visits.first.outcome,
      VisitOutcome.notHome,
    );
    await tidy(tester);
  });

  testWidgets('can be heard and deleted before Save', (tester) async {
    await open(tester);
    final finger = await hold(tester);
    await finger.up();
    await tester.pumpAndSettle();
    await tester.tapText('Voice note');
    await tester.tapText('Play');
    expect(device.playing, [1, 2, 3]);
    await tester.tapText('Delete recording');
    await tester.tapText('Delete');
    expect(find.text('Voice note'), findsNothing);
    expect(await kept(), 0);
    await tidy(tester);
  });

  testWidgets('one that cannot be stored is kept in sight', (tester) async {
    await open(tester);
    await records.close();
    final finger = await hold(tester);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text('0:12, not stored yet'), findsOneWidget);
    expect(
      find.text('This did not save. Your words are still here. Try again.'),
      findsOneWidget,
    );
    await tidy(tester);
  });
}

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/safety.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/core/widgets/rs_tab_bar.dart';
import 'package:resow/features/web_app/web_host.dart';
import 'package:resow/features/welcome/first_run.dart';
import 'package:resow/features/welcome/nudges.dart';

import '../widgets/harness.dart';
import '../widgets/real_app.dart';
import 'safety_support.dart';

void main() {
  setUpAll(loadFonts);

  List<Override> fresh([FakeWeb? web]) => [
    firstRunProvider.overrideWithValue(FirstRun(done: false)),
    if (web != null) webHostProvider.overrideWithValue(web),
  ];

  testWidgets('Welcome comes first, and once', (tester) async {
    setScreen(tester);
    await pumpApp(tester, at: '/people', overrides: fresh());
    expect(find.text('Remember the people you visit'), findsOneWidget);
    expect(
      find.text('Your records stay on this phone. No account needed.'),
      findsOneWidget,
    );
    await tester.tap(find.text('privacy policy'));
    await tester.pumpAndSettle();
    expect(find.text('Resow privacy policy'), findsOneWidget);
    // Nothing else is open yet.
    expect(find.byType(RsTabBar), findsNothing);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(find.byType(RsTabBar), findsOneWidget);
  });

  testWidgets('a browser offers to install, then says where records are', (
    tester,
  ) async {
    setScreen(tester);
    final web = FakeWeb();
    await pumpApp(tester, overrides: fresh(web));
    expect(find.text('Install Resow'), findsOneWidget);
    expect(find.text('Install'), findsNothing);
    expect(find.textContaining('In your browser’s menu'), findsOneWidget);
    web.canInstall.value = true;
    await tester.pumpAndSettle();
    await tester.tap(find.text('Install'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Your records stay in this browser.'),
      findsOneWidget,
    );
  });

  testWidgets('an iPhone has to install first', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      at: '/welcome',
      overrides: fresh(FakeWeb(isIphone: true)),
    );
    expect(find.text('Add Resow to your Home Screen'), findsOneWidget);
    expect(find.text('Start'), findsNothing);
    expect(find.text('Not now'), findsNothing);
  });

  testWidgets('it all fits at 320 wide with large text', (tester) async {
    final handle = tester.ensureSemantics();
    for (final web in [
      null,
      FakeWeb(isInstalled: true),
      FakeWeb(),
      FakeWeb(canInstall: true),
      FakeWeb(isIphone: true),
    ]) {
      await expectFits(
        tester,
        (FontChoice font) => pumpApp(tester, font: font, overrides: fresh(web)),
        reason: 'first start',
      );
    }
    handle.dispose();
  });

  group('suggestions', () {
    final now = DateTime(2026, 12, 27, 13);
    bool due(int people, {DateTime? last, bool web = false}) => backupIsDue(
      SafetyView(people: people, lastBackup: last),
      web: web,
      now: now,
    );

    test('come at the right time', () {
      DateTime ago(int days) => now.subtract(Duration(days: days));
      expect(due(4), isFalse);
      expect(due(5), isTrue);
      expect(due(5, last: ago(29)), isFalse);
      expect(due(5, last: ago(30)), isTrue);
      expect(due(0, web: true), isFalse);
      expect(due(1, web: true), isTrue);
      expect(due(1, web: true, last: ago(13)), isFalse);
      expect(due(1, web: true, last: ago(14)), isTrue);
    });

    testWidgets('a backup is suggested once', (tester) async {
      setScreen(tester);
      final records = await pumpReal(
        tester,
        seed: (records) => addPeople(records, 5),
        overrides: [nudgesOnProvider.overrideWithValue(true)],
      );
      expect(find.text('Save a backup'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.text('Save a backup'), findsNothing);
      // The question about a lock waits for another day.
      expect(find.text('Set a lock'), findsNothing);
      final safety = await records.watchSafety().first;
      expect(safety.askedBackup, isNotNull);
      expect(safety.lastBackup, isNull);
      await closeReal(tester, records);
    });

    testWidgets('a new version waits for the reader', (tester) async {
      setScreen(tester);
      final web = FakeWeb(isInstalled: true);
      await pumpApp(
        tester,
        overrides: [webHostProvider.overrideWithValue(web)],
      );
      web.updateReady.value = true;
      await tester.pumpAndSettle();
      expect(find.text('A new version is ready'), findsOneWidget);
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(find.text('Close Resow, then open it again'), findsOneWidget);
    });
  });
}

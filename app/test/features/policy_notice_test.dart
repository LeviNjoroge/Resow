import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/memory_records.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/features/lock/app_lock.dart';
import 'package:resow/features/lock/lock_device.dart';
import 'package:resow/features/lock/lock_record.dart';
import 'package:resow/features/more/policy.dart';
import 'package:resow/features/web_app/web_host.dart';
import 'package:resow/features/welcome/first_run.dart';
import 'package:resow/features/welcome/nudges.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/harness.dart';
import '../widgets/real_app.dart';
import 'safety_support.dart';

const _title = 'Our privacy policy has changed';

/// What this device keeps between two starts.
class _Prefs extends Fake implements SharedPreferencesWithCache {
  _Prefs([Map<String, Object> kept = const {}, this.full = false])
    : kept = {...kept};

  final Map<String, Object> kept;
  final bool full;

  @override
  String? getString(String key) => kept[key] as String?;
  @override
  bool? getBool(String key) => kept[key] as bool?;
  @override
  Future<void> setString(String key, String value) async => _put(key, value);
  @override
  Future<void> setBool(String key, bool value) async => _put(key, value);

  void _put(String key, Object value) {
    if (full) throw StateError('full');
    kept[key] = value;
  }
}

class _NoNetwork extends HttpOverrides {
  int asked = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    asked++;
    return super.createHttpClient(context);
  }
}

void main() {
  setUpAll(loadFonts);
  // A document read in one test does not answer in the next.
  setUp(rootBundle.clear);

  /// Started in 1.0.0, which wrote down nothing about the policy.
  _Prefs from100() => _Prefs({firstRunKey: true});

  /// As `main` does it. [now] is the policy in the version that starts.
  List<Override> start(_Prefs prefs, {String now = policyNow}) => [
    firstRunProvider.overrideWithValue(FirstRun.saved(prefs)),
    policySeenProvider.overrideWithValue(PolicySeen.saved(prefs, now: now)),
  ];

  Future<void> tap(WidgetTester tester, String words) async {
    await tester.tap(find.text(words));
    await tester.pumpAndSettle();
  }

  test('policyNow stands for the policy in this version', () {
    final now = sha256
        .convert(File('assets/legal/privacy-policy.md').readAsBytesSync())
        .toString();
    expect(
      policyNow,
      now,
      reason:
          'The privacy policy changed, so people are told once. Set policyNow '
          "in lib/features/more/policy.dart to '$now'.",
    );
  });

  group('who has to be told', () {
    test('from 1.0.0 only when the words are others', () {
      expect(
        PolicySeen.saved(from100(), now: policyOfFirstVersion).changed,
        isFalse,
      );
      expect(PolicySeen.saved(from100(), now: 'other').changed, isTrue);
    });

    test('not someone who has not started, whatever is written down', () {
      expect(PolicySeen.saved(_Prefs(), now: 'other').changed, isFalse);
      final read = _Prefs({policyKey: 'old'});
      expect(PolicySeen.saved(read, now: 'other').changed, isFalse);
    });

    test(
      'someone new has this version written down, before the rest',
      () async {
        final prefs = _Prefs();
        FirstRun.saved(prefs).finish();
        await pumpEventQueue();
        expect(prefs.kept, {policyKey: policyNow, firstRunKey: true});
        expect(prefs.kept.keys.first, policyKey);
      },
    );

    test(
      'a phone that is full never turns someone new into an old one',
      () async {
        final prefs = _Prefs({}, true);
        FirstRun.saved(prefs).finish();
        await pumpEventQueue();
        expect(prefs.kept, isEmpty);
      },
    );

    test('importing a backup later does not swallow it', () async {
      final prefs = from100();
      final policy = PolicySeen.saved(prefs, now: 'other');
      FirstRun.saved(prefs).finish(); // As the import page does.
      await pumpEventQueue();
      expect(policy.changed, isTrue);
      expect(PolicySeen.saved(prefs, now: 'other').changed, isTrue);
    });
  });

  testWidgets('someone new sees nothing, now or at the next start', (
    tester,
  ) async {
    setScreen(tester);
    final prefs = _Prefs();
    await pumpApp(tester, overrides: start(prefs));
    expect(find.text('Start'), findsOneWidget);
    expect(find.text(_title), findsNothing);
    await tap(tester, 'Start');
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(find.text(_title), findsNothing);
    await pumpApp(tester, overrides: start(prefs));
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('from 1.0.0 with the same words nothing shows', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      overrides: start(from100(), now: policyOfFirstVersion),
    );
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('from 1.0.0 with other words it shows, until dismissed', (
    tester,
  ) async {
    setScreen(tester);
    final prefs = from100();
    await pumpApp(tester, overrides: start(prefs, now: 'second'));
    expect(find.text(_title), findsOneWidget);
    expect(prefs.kept[policyKey], isNull, reason: 'not answered yet');
    await tap(tester, 'Close');
    expect(find.text(_title), findsNothing);
    expect(prefs.kept[policyKey], 'second');

    // Not again: on another tab and back, or at the next start.
    await tap(tester, 'Studies');
    await tap(tester, 'Today');
    expect(find.text(_title), findsNothing);
    await pumpApp(tester, overrides: start(prefs, now: 'second'));
    expect(find.text(_title), findsNothing);

    // A later change is news again.
    await pumpApp(tester, overrides: start(prefs, now: 'third'));
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('tapping outside and Back dismiss it too', (tester) async {
    setScreen(tester);
    for (final leave in [
      () => tester.tapAt(const Offset(195, 60)),
      () => tester.binding.handlePopRoute(),
    ]) {
      final prefs = from100();
      await pumpApp(tester, overrides: start(prefs, now: 'second'));
      expect(find.text(_title), findsOneWidget);
      await leave();
      await tester.pumpAndSettle();
      expect(find.text(_title), findsNothing);
      expect(prefs.kept[policyKey], 'second');
    }
  });

  testWidgets('"Read it" opens the policy and ends it, without the network', (
    tester,
  ) async {
    final network = _NoNetwork();
    final before = HttpOverrides.current;
    HttpOverrides.global = network;
    addTearDown(() => HttpOverrides.global = before);
    setScreen(tester);
    final prefs = from100();
    await pumpApp(tester, overrides: start(prefs, now: 'second'));
    await tap(tester, 'Read it');
    expect(find.text('Resow privacy policy'), findsOneWidget);
    expect(prefs.kept[policyKey], 'second');
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(find.text(_title), findsNothing);
    expect(network.asked, 0);
  });

  testWidgets('reading the policy under About ends it as well', (tester) async {
    setScreen(tester);
    final prefs = from100();
    await pumpApp(
      tester,
      at: '/more/about/terms',
      overrides: start(prefs, now: 'second'),
    );
    expect(prefs.kept[policyKey], isNull);
    goTo(tester, '/more/about/privacy');
    await tester.pumpAndSettle();
    expect(prefs.kept[policyKey], 'second');
    goTo(tester, '/');
    await tester.pumpAndSettle();
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('it waits for Today', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      at: '/people',
      overrides: start(from100(), now: 'second'),
    );
    expect(find.text(_title), findsNothing);
    await tap(tester, 'Today');
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('it waits behind the lock', (tester) async {
    setScreen(tester);
    final salt = Uint8List.fromList(List.filled(16, 7));
    final record = LockRecord(
      kind: LockKind.pin,
      salt: salt,
      hash: await quickHash('2580', salt),
    );
    final vault = MemoryLockVault(record.toJson());
    final prefs = from100();
    final overrides = [
      quickPins,
      lockVaultProvider.overrideWithValue(vault),
      lockStartProvider.overrideWithValue(await readLock(vault)),
      hideScreenProvider.overrideWithValue((_) async {}),
    ];
    Future<void> unlock() async {
      for (final digit in '2580'.split('')) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    // The policy itself, opened by its address, is not read behind it either.
    await pumpApp(
      tester,
      at: '/more/about/privacy',
      overrides: [
        ...start(prefs, now: 'second'),
        ...overrides,
      ],
    );
    expect(prefs.kept[policyKey], isNull);
    await unlock();
    expect(prefs.kept[policyKey], 'second');

    prefs.kept.remove(policyKey);
    await pumpApp(
      tester,
      overrides: [
        ...start(prefs, now: 'second'),
        ...overrides,
      ],
    );
    expect(find.text(_title, skipOffstage: false), findsNothing);
    await unlock();
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('never with another question, and before them', (tester) async {
    setScreen(tester);
    // Both a backup and a lock are due.
    final prefs = from100();
    Future<void> open(String now, {required bool nudges}) async {
      final records = await pumpReal(
        tester,
        seed: (records) => addPeople(records, 5),
        overrides: [
          ...start(prefs, now: now),
          nudgesOnProvider.overrideWithValue(nudges),
        ],
      );
      addTearDown(records.close);
    }

    const backup = 'Save a backup', lock = 'You have a few studies here now';
    for (final nudges in [true, false]) {
      final now = 'words $nudges';
      await open(now, nudges: nudges);
      expect(find.text(_title), findsOneWidget);
      expect(find.text(backup), findsNothing);
      expect(find.text(lock), findsNothing);
      await tap(tester, 'Close');
      expect(find.text(backup), findsNothing);
      expect(find.text(lock), findsNothing);
      // They come the next time Resow is opened.
      await open(now, nudges: nudges);
      expect(find.text(_title), findsNothing);
      expect(find.text(nudges ? backup : lock), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('it shows in the web app', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      overrides: [
        ...start(from100(), now: 'second'),
        webHostProvider.overrideWithValue(FakeWeb(isInstalled: true)),
      ],
    );
    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('a backup carries nothing about it', (tester) async {
    final records = await pumpReal(
      tester,
      seed: (records) => records.addPerson(const PersonDetails(name: 'Ann')),
      overrides: start(from100(), now: 'second'),
    );
    await tap(tester, 'Close');
    expect(await records.readSetting(policyKey), isNull);
    final content = await tester.runAsync(() => records.collectBackup());
    expect(content!.settings, isEmpty);
    await closeReal(tester, records);
  });

  testWidgets('a screen reader gets the title and both answers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    setScreen(tester);
    await pumpApp(tester, overrides: start(from100(), now: 'second'));
    expect(
      tester.getSemantics(find.text(_title)),
      isSemantics(label: _title, isHeader: true),
    );
    for (final answer in ['Read it', 'Close']) {
      expect(
        tester.getSemantics(find.text(answer)),
        isSemantics(label: answer, isButton: true, hasTapAction: true),
      );
    }
    // The page below is out of reach until it is answered.
    expect(find.semantics.byLabel(RegExp('Mary')), findsNothing);
    handle.dispose();
  });

  testWidgets('it fits a small phone with large text, in all fonts', (
    tester,
  ) async {
    // Something of the page below would touch the sheet over it, so there the
    // whole check needs an empty page on a longer phone.
    Future<void> show(FontChoice font) async {
      await pumpApp(
        tester,
        records: MemoryRecords(now: testNow),
        font: font,
        overrides: start(from100(), now: 'second'),
      );
      expect(find.text(_title), findsOneWidget);
    }

    await expectFits(tester, show, reason: 'policy notice', height: 1400);
    setScreen(tester, width: 320, height: 640, scale: 2);
    for (final font in FontChoice.values) {
      await show(font);
      await expectReachable(tester);
      for (final words in [_title, 'Read it', 'Close']) {
        final place = tester.getRect(find.text(words));
        expect(place.top, greaterThanOrEqualTo(0), reason: font.name);
        expect(place.bottom, lessThanOrEqualTo(640), reason: font.name);
      }
    }
  });
}

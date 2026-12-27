import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/crypto/slow_key.dart';
import 'package:resow/features/lock/app_lock.dart';
import 'package:resow/features/lock/lock_device.dart';
import 'package:resow/features/lock/lock_record.dart';
import 'package:resow/features/web_app/web_host.dart';

import '../widgets/harness.dart';
import 'safety_support.dart';

class FakeFinger implements Fingerprint {
  bool has = true;
  bool passes = true;

  @override
  Future<bool> available() async => has;
  @override
  Future<bool> check() async => passes;
}

Future<LockRecord> lockWith(String pin, {LockKind kind = LockKind.pin}) async {
  final salt = Uint8List.fromList(List.filled(16, 7));
  return LockRecord(kind: kind, salt: salt, hash: await quickHash(pin, salt));
}

void main() {
  setUpAll(loadFonts);

  late MemoryLockVault vault;
  late DateTime now;
  late FakeFinger finger;
  late List<bool> hidden;

  setUp(() {
    vault = MemoryLockVault();
    now = testNow();
    finger = FakeFinger();
    hidden = [];
  });

  Future<List<Override>> locked([LockRecord? record]) async {
    if (record != null) vault.record = record.toJson();
    return [
      quickPins,
      lockVaultProvider.overrideWithValue(vault),
      lockStartProvider.overrideWithValue(await readLock(vault)),
      fingerprintProvider.overrideWithValue(finger),
      hideScreenProvider.overrideWithValue((hide) async => hidden.add(hide)),
    ];
  }

  Future<void> type(WidgetTester tester, String pin) async {
    for (final digit in pin.split('')) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> leaveFor(WidgetTester tester, Duration time) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    now = now.add(time);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('starts locked, shows nothing, and opens with the PIN', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    setScreen(tester);
    await pumpApp(
      tester,
      now: () => now,
      overrides: await locked(await lockWith('2580')),
    );
    expect(hidden, [true]);
    expect(find.text('Mary Wanjiru'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Mary')), findsNothing);
    await type(tester, '1111');
    expect(find.text('That is not the PIN. Try again.'), findsOneWidget);
    await type(tester, '2580');
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(vault.record, isNot(contains('2580')));
    handle.dispose();
  });

  testWidgets('Back does not get behind the lock', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      at: '/more/help',
      now: () => now,
      overrides: await locked(await lockWith('2580')),
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await type(tester, '2580');
    expect(find.text('Help'), findsOneWidget);
  });

  testWidgets('wrong tries wait longer, also after a restart', (tester) async {
    setScreen(tester);
    Future<void> start([LockRecord? record]) async =>
        pumpApp(tester, now: () => now, overrides: await locked(record));
    await start(await lockWith('2580'));
    for (var i = 0; i < 5; i++) {
      await type(tester, '1111');
    }
    expect(find.textContaining('Too many tries.'), findsOneWidget);
    expect(find.text('Forgotten PIN'), findsOneWidget);

    await start();
    await type(tester, '2580');
    expect(find.textContaining('Too many tries.'), findsOneWidget);

    now = now.subtract(const Duration(days: 1)); // The clock is turned back.
    await type(tester, '2580');
    expect(find.textContaining('Too many tries.'), findsOneWidget);

    now = now.add(const Duration(days: 1, seconds: 31));
    await tester.pump(const Duration(seconds: 1));
    await type(tester, '1111');
    expect(
      find.text('Too many tries. Try again in 1\u00A0minute.'),
      findsOneWidget,
    );
    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 1));
    await type(tester, '2580');
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    expect(LockRecord.fromJson(vault.record!).wrong, 0);
  });

  testWidgets('locks after a minute away and keeps what was typed', (
    tester,
  ) async {
    setScreen(tester);
    await pumpApp(
      tester,
      at: '/log/mary',
      now: () => now,
      overrides: await locked(await lockWith('2580')),
    );
    await type(tester, '2580');
    await tester.enterText(find.byType(EditableText).first, 'Read Psalm 37.');
    await leaveFor(tester, const Duration(seconds: 59));
    expect(find.text('Enter your PIN'), findsNothing);
    await leaveFor(tester, const Duration(minutes: 1));
    expect(find.text('Enter your PIN'), findsOneWidget);
    expect(find.text('Read Psalm 37.'), findsNothing);
    await type(tester, '2580');
    expect(find.text('Read Psalm 37.'), findsOneWidget);
  });

  testWidgets('a keyboard works too', (tester) async {
    setScreen(tester);
    await pumpApp(tester, overrides: await locked(await lockWith('2580')));
    for (final key in [
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit8,
      LogicalKeyboardKey.digit0,
    ]) {
      await tester.sendKeyEvent(key);
    }
    await tester.pumpAndSettle();
    expect(find.text('Mary Wanjiru'), findsOneWidget);
  });

  testWidgets('a fingerprint opens it, and the PIN still does', (tester) async {
    setScreen(tester);
    finger.passes = false;
    await pumpApp(
      tester,
      overrides: await locked(
        await lockWith('2580', kind: LockKind.fingerprint),
      ),
    );
    expect(find.text('Enter your PIN'), findsOneWidget);
    finger.passes = true;
    await tester.tap(find.text('Use fingerprint'));
    await tester.pumpAndSettle();
    expect(find.text('Mary Wanjiru'), findsOneWidget);
  });

  testWidgets('set, change and turn off', (tester) async {
    setScreen(tester);
    await pumpApp(tester, at: '/more/lock', overrides: await locked());
    expect(find.text('Change PIN'), findsNothing);
    await tester.tap(find.text('PIN'));
    await tester.pumpAndSettle();
    await type(tester, '2580');
    expect(find.text('Type it again'), findsOneWidget);
    await type(tester, '2581');
    expect(find.textContaining('were different'), findsOneWidget);
    await type(tester, '2580');
    await type(tester, '2580');
    expect(find.text('Change PIN'), findsOneWidget);
    expect(hidden.last, true);

    await tester.tap(find.text('Lock after'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5\u00A0minutes'));
    await tester.pumpAndSettle();
    expect(
      LockRecord.fromJson(vault.record!).after,
      const Duration(minutes: 5),
    );

    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    await type(tester, '0000');
    expect(vault.record, isNotNull);
    await type(tester, '2580');
    expect(vault.record, isNull);
    expect(hidden.last, false);
    expect(find.text('Change PIN'), findsNothing);
  });

  testWidgets('no answer from the phone keeps it locked', (tester) async {
    setScreen(tester);
    vault.record = 'not a lock';
    await pumpApp(tester, overrides: await locked());
    expect(find.text('Resow is locked'), findsOneWidget);
    expect(find.text('Mary Wanjiru'), findsNothing);
    vault.record = (await lockWith('2580')).toJson();
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    await type(tester, '2580');
    expect(find.text('Mary Wanjiru'), findsOneWidget);
  });

  testWidgets('the web says that a lock only hides the screen', (tester) async {
    setScreen(tester);
    await pumpApp(
      tester,
      at: '/more/lock',
      overrides: [
        ...await locked(),
        webHostProvider.overrideWithValue(FakeWeb()),
      ],
    );
    expect(find.text('Fingerprint'), findsNothing);
    expect(find.textContaining('only hides the screen'), findsOneWidget);
  });

  testWidgets('it fits at 320 wide with large text', (tester) async {
    final handle = tester.ensureSemantics();
    final record = (await lockWith(
      '2580',
      kind: LockKind.fingerprint,
    )).copyWith(wrong: 6, wrongAt: testNow().millisecondsSinceEpoch);
    finger.passes = false;
    final overrides = await locked(record);
    await expectFits(
      tester,
      (font) => pumpApp(tester, font: font, overrides: overrides),
      reason: 'locked',
    );
    vault.record = null;
    final off = await locked();
    await expectFits(
      tester,
      (font) => pumpApp(tester, at: '/more/lock', font: font, overrides: off),
      reason: 'App lock',
    );
    handle.dispose();
  });

  test('a PIN is hashed with Argon2id', () async {
    final salt = Uint8List.fromList(List.generate(16, (i) => i));
    final one = await slowKey('2580', salt: salt, cost: KeyCost.pin);
    expect(one, hasLength(32));
    expect(
      sameHash(one, await slowKey('2580', salt: salt, cost: KeyCost.pin)),
      isTrue,
    );
    expect(
      sameHash(one, await slowKey('2581', salt: salt, cost: KeyCost.pin)),
      isFalse,
    );
  });
}

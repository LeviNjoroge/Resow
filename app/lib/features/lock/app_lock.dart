import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../records.dart';
import 'lock_device.dart';
import 'lock_record.dart';

/// What `main` found before the first frame.
typedef LockStart = ({LockRecord? record, bool unreadable});

Future<LockStart> readLock(LockVault vault) async {
  try {
    final text = await vault.read().timeout(const Duration(seconds: 5));
    return (
      record: text == null ? null : LockRecord.fromJson(text),
      unreadable: false,
    );
  } on Object {
    // Never treat "cannot tell" as "no lock".
    return (record: null, unreadable: true);
  }
}

final lockStartProvider = Provider<LockStart>(
  (ref) => (record: null, unreadable: false),
);

@immutable
class AppLockState {
  const AppLockState({
    this.record,
    required this.locked,
    this.unreadable = false,
  });

  final LockRecord? record;
  final bool locked;

  /// The phone's secure storage did not answer.
  final bool unreadable;

  LockKind get kind => record?.kind ?? LockKind.off;
}

enum PinAnswer { right, wrong, wait, failed }

final appLockProvider = NotifierProvider<AppLock, AppLockState>(AppLock.new);

class AppLock extends Notifier<AppLockState> {
  DateTime? _leftAt;

  @override
  AppLockState build() {
    final start = ref.watch(lockStartProvider);
    final on = start.record != null || start.unreadable;
    if (on) unawaited(ref.read(hideScreenProvider)(true));
    return AppLockState(
      record: start.record,
      locked: on,
      unreadable: start.unreadable,
    );
  }

  DateTime _now() => ref.read(clockProvider)();

  LockVault get _vault => ref.read(lockVaultProvider);

  Future<void> _keep(LockRecord? record, {required bool locked}) async {
    await _vault.write(record?.toJson());
    state = AppLockState(record: record, locked: locked);
    await ref.read(hideScreenProvider)(record != null);
  }

  Future<void> readAgain() async {
    final start = await readLock(_vault);
    state = AppLockState(
      record: start.record,
      locked: start.record != null || start.unreadable,
      unreadable: start.unreadable,
    );
  }

  // ---------------------------------------------------- Leaving and return

  void left() {
    _leftAt ??= _now();
    // So that nothing is behind the lock when the app comes back.
    if (state.record?.after == Duration.zero) lock();
  }

  void returned() {
    final left = _leftAt;
    _leftAt = null;
    final record = state.record;
    if (left == null || record == null) return;
    final away = _now().difference(left);
    if (away.isNegative || away >= record.after) lock();
  }

  void lock() {
    if (state.record == null || state.locked) return;
    state = AppLockState(record: state.record, locked: true);
  }

  // --------------------------------------------------------------- The PIN

  Duration waitLeft() => state.record?.waitLeft(_now()) ?? Duration.zero;

  /// Counts the try before checking it, so that closing the app in between
  /// gives nothing away.
  Future<PinAnswer> tryPin(String pin) async {
    final record = state.record;
    if (record == null) return PinAnswer.right;
    if (waitLeft() > Duration.zero) return PinAnswer.wait;
    final wasLocked = state.locked;
    try {
      final counted = record.copyWith(
        wrong: record.wrong + 1,
        wrongAt: _now().millisecondsSinceEpoch,
      );
      await _keep(counted, locked: wasLocked);
      final hash = await ref.read(pinHasherProvider)(pin, record.salt);
      if (!sameHash(hash, record.hash)) {
        return waitLeft() > Duration.zero ? PinAnswer.wait : PinAnswer.wrong;
      }
      await _keep(counted.copyWith(wrong: 0), locked: false);
      return PinAnswer.right;
    } on Object {
      return PinAnswer.failed;
    }
  }

  Future<bool> tryFingerprint() async {
    final record = state.record;
    if (record?.kind != LockKind.fingerprint) return false;
    if (!await ref.read(fingerprintProvider).check()) return false;
    state = AppLockState(record: record, locked: false);
    return true;
  }

  // -------------------------------------------------------------- Settings

  Future<void> setPin(String pin, LockKind kind) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List.generate(16, (_) => random.nextInt(256)),
    );
    final hash = await ref.read(pinHasherProvider)(pin, salt);
    final old = state.record;
    await _keep(
      LockRecord(
        kind: kind,
        salt: salt,
        hash: hash,
        after: old?.after ?? const Duration(minutes: 1),
      ),
      locked: false,
    );
  }

  Future<void> setKind(LockKind kind) =>
      _keep(state.record!.copyWith(kind: kind), locked: false);

  Future<void> setAfter(Duration after) =>
      _keep(state.record!.copyWith(after: after), locked: false);

  Future<void> turnOff() => _keep(null, locked: false);
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/crypto/slow_key.dart';

/// Where the lock is kept. Null removes it.
abstract interface class LockVault {
  Future<String?> read();
  Future<void> write(String? record);
}

final lockVaultProvider = Provider<LockVault>((ref) => MemoryLockVault());

class MemoryLockVault implements LockVault {
  MemoryLockVault([this.record]);

  String? record;

  @override
  Future<String?> read() async => record;

  @override
  Future<void> write(String? record) async => this.record = record;
}

/// Android's secure storage, in a space of its own.
class PhoneLockVault implements LockVault {
  const PhoneLockVault();

  static const _name = 'app_lock';
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      // An answer of "no lock" to a read error would open the app.
      resetOnError: false,
      storageNamespace: 'resow_lock',
    ),
  );

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String? record) => record == null
      ? _storage.delete(key: _name)
      : _storage.write(key: _name, value: record);
}

/// The browser has no secure storage. The screens say that the lock only hides
/// the app there.
class BrowserLockVault implements LockVault {
  const BrowserLockVault(this._prefs);

  static const key = 'app_lock';

  /// Null when this browser keeps nothing.
  final SharedPreferencesWithCache? _prefs;

  @override
  Future<String?> read() async => _prefs?.getString(key);

  @override
  Future<void> write(String? record) => switch (_prefs) {
    null => throw StateError('This browser keeps nothing.'),
    final prefs =>
      record == null ? prefs.remove(key) : prefs.setString(key, record),
  };
}

/// Turns a PIN into a hash that takes a moment to make.
typedef PinHasher = Future<Uint8List> Function(String pin, Uint8List salt);

final pinHasherProvider = Provider<PinHasher>(
  (ref) =>
      (pin, salt) => slowKey(pin, salt: salt, cost: KeyCost.pin),
);

/// Takes as long for a near miss as for a wild guess.
bool sameHash(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  var different = 0;
  for (var i = 0; i < a.length; i++) {
    different |= a[i] ^ b[i];
  }
  return different == 0;
}

abstract interface class Fingerprint {
  /// Whether this phone has a fingerprint or face to check.
  Future<bool> available();

  /// The phone does the check. Resow only learns yes or no.
  Future<bool> check();
}

final fingerprintProvider = Provider<Fingerprint>(
  (ref) => const PhoneFingerprint(),
);

class PhoneFingerprint implements Fingerprint {
  const PhoneFingerprint();

  @override
  Future<bool> available() async {
    if (kIsWeb) return false;
    try {
      return (await LocalAuthentication().getAvailableBiometrics()).isNotEmpty;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> check() async {
    try {
      return await LocalAuthentication().authenticate(
        localizedReason: 'Unlock Resow',
        biometricOnly: true,
      );
    } on Object {
      // Closed, too many tries or no hardware: the PIN still works.
      return false;
    }
  }
}

/// Keeps the screen out of the app switcher, screenshots and recordings. See
/// MainActivity.kt.
final hideScreenProvider = Provider<Future<void> Function(bool hidden)>(
  (ref) => (hidden) async {
    if (kIsWeb) return;
    try {
      await const MethodChannel('resow/screen').invokeMethod('hide', hidden);
    } on MissingPluginException {
      // Not on Android.
    }
  },
);

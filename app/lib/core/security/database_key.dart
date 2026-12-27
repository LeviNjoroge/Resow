import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the key to the records is kept. A test can use a fake one.
abstract interface class KeyVault {
  /// Null when there is no key. Throws when the vault cannot answer.
  Future<String?> read();
  Future<void> write(String key);
}

/// Android's secure storage, protected by the phone's keystore.
class PhoneKeyVault implements KeyVault {
  const PhoneKeyVault();

  static const _name = 'records_key';
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      // The default is true, which would answer a read error by erasing the
      // key, and every record with it.
      resetOnError: false,
      // A space of its own, so that clearing other secrets cannot touch it.
      storageNamespace: 'resow_records',
    ),
  );

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String key) => _storage.write(key: _name, value: key);
}

/// A random 256-bit key, as 64 hexadecimal digits.
String newDatabaseKey() {
  final random = Random.secure();
  return List.generate(
    32,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

bool isDatabaseKey(String key) => RegExp(r'^[0-9a-f]{64}$').hasMatch(key);

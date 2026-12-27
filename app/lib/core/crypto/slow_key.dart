import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';

/// What one guess costs with Argon2id: memory in KiB, and passes over it.
@immutable
class KeyCost {
  const KeyCost({required this.memory, required this.passes});

  /// For a backup file, which someone may attack at their leisure. RFC 9106
  /// section 4 suggests these for devices with little memory. Measured in
  /// docs/decisions/0009-backup-and-lock.md.
  static const backup = KeyCost(memory: 65536, passes: 3);

  /// For the PIN, which is checked at every unlock.
  static const pin = KeyCost(memory: 19456, passes: 2);

  final int memory;
  final int passes;
}

/// A 256-bit key from words that a person can remember. On a phone it is made
/// away from the screen's own thread. A browser has no second one to use, so
/// there the work is cut into short pieces.
Future<Uint8List> slowKey(
  String words, {
  required Uint8List salt,
  required KeyCost cost,
}) => compute(_derive, (words, salt, cost.memory, cost.passes));

Future<Uint8List> _derive((String, Uint8List, int, int) input) async {
  final (words, salt, memory, passes) = input;
  final key = await DartArgon2id(
    memory: memory,
    iterations: passes,
    parallelism: 1,
    hashLength: 32,
    maxIsolates: 0,
    // About 10 ms of work in a browser before the screen gets a turn.
    blocksPerProcessingChunk: kIsWeb ? 1000 : 0,
  ).deriveKeyFromPassword(password: words, nonce: salt);
  return Uint8List.fromList(await key.extractBytes());
}

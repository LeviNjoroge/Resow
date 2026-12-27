import 'dart:math';
import 'dart:typed_data';

final _random = Random.secure();

/// From the operating system, or from the browser's own cryptography.
Uint8List randomBytes(int length) =>
    Uint8List.fromList(List.generate(length, (_) => _random.nextInt(256)));

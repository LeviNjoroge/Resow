import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/crypto/backup_file.dart';
import 'package:resow/core/crypto/random.dart';
import 'package:resow/core/crypto/slow_key.dart';

Uint8List bytes(String hex) => Uint8List.fromList([
  for (var i = 0; i < hex.length; i += 2)
    int.parse(hex.substring(i, i + 2), radix: 16),
]);

String hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// Quick to make. What the numbers mean is the same.
const quick = KeyCost(memory: 1024, passes: 1);

Matcher fails(BackupFileProblem problem) => throwsA(
  isA<BackupFileException>().having((e) => e.problem, 'problem', problem),
);

void main() {
  final words = utf8.encode('Mary Wanjiru, blue gate');

  test('Argon2id gives the published answer', () async {
    // From the tests of the reference implementation, P-H-C/phc-winner-argon2.
    final key = await slowKey(
      'password',
      salt: utf8.encode('somesalt'),
      cost: const KeyCost(memory: 65536, passes: 2),
    );
    expect(
      hex(key),
      '09316115d5cf24ed5a15a31a3ba326e5cf32edc24702987c02b6566f61913cf7',
    );
  });

  test('XChaCha20-Poly1305 gives the published answer', () async {
    // draft-irtf-cfrg-xchacha-03, appendix A.3.1.
    final box = await DartXchacha20.poly1305Aead().encrypt(
      ascii.encode(
        "Ladies and Gentlemen of the class of '99: If I could offer you only "
        'one tip for the future, sunscreen would be it.',
      ),
      secretKey: SecretKeyData([for (var i = 0x80; i < 0xa0; i++) i]),
      nonce: [for (var i = 0x40; i < 0x58; i++) i],
      aad: bytes('50515253c0c1c2c3c4c5c6c7'),
    );
    expect(
      hex(box.cipherText),
      'bd6d179d3e83d43b9576579493c0e939572a1700252bfaccbed2902c21396cbb'
      '731c7f1b0b4aa6440bf3a82f4eda7e39ae64c6708c54c216cb96b72e1213b452'
      '2f8c9ba40db5d945b11b69b982c1bb9e3f3fac2bc369488f76b2383565d3fff9'
      '21f9664c97637da9768812f615c68b13b52e',
    );
    expect(hex(box.mac.bytes), 'c0875924c1c7987947deafd8780acf49');
  });

  test('opens again with the same words, and only with them', () async {
    final file = await lockBackup(words, 'a long passphrase', cost: quick);
    expect(await unlockBackup(file, 'a long passphrase'), words);
    expect(latin1.decode(file), isNot(contains('Mary')));
    await expectLater(
      unlockBackup(file, 'a long passphrasE'),
      fails(BackupFileProblem.wrongPassphrase),
    );
    final again = await lockBackup(words, 'a long passphrase', cost: quick);
    expect(again, isNot(file));
  });

  test('sizes around the end of a chunk', () async {
    const chunk = 256 * 1024;
    for (final size in [0, 1, chunk - 1, chunk, chunk + 1, chunk * 34 + 5]) {
      final content = Uint8List(size);
      for (var i = 0; i < size; i += 997) {
        content[i] = i & 0xff;
      }
      final steps = <double>[];
      final file = await lockBackup(
        content,
        'p',
        cost: quick,
        onProgress: steps.add,
      );
      expect(await unlockBackup(file, 'p'), content, reason: '$size');
      expect(steps.last, 1);
    }
  });

  test('a changed byte anywhere is noticed', () async {
    final file = await lockBackup(words, 'p', cost: quick);
    for (var i = 0; i < file.length; i++) {
      final changed = Uint8List.fromList(file)..[i] ^= 1;
      await expectLater(
        unlockBackup(changed, 'p'),
        throwsA(isA<BackupFileException>()),
        reason: 'byte $i',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('a file that was cut off, or put together again, is refused', () async {
    const locked = 256 * 1024 + 16;
    final file = await lockBackup(
      randomBytes(256 * 1024 * 3),
      'p',
      cost: quick,
    );
    const start = 60 + 32;
    expect(file, hasLength(start + locked * 3));
    for (final length in [
      file.length - 1,
      start + locked * 2,
      start + locked * 2 + 5,
      start + locked,
      start + 16,
    ]) {
      await expectLater(
        unlockBackup(file.sublist(0, length), 'p'),
        fails(BackupFileProblem.damaged),
        reason: '$length',
      );
    }
    final swapped = Uint8List.fromList([
      ...file.sublist(0, start),
      ...file.sublist(start + locked, start + locked * 2),
      ...file.sublist(start, start + locked),
      ...file.sublist(start + locked * 2),
    ]);
    await expectLater(
      unlockBackup(swapped, 'p'),
      fails(BackupFileProblem.damaged),
    );
  });

  test('a hostile header is refused before any work', () async {
    final file = await lockBackup(words, 'p', cost: quick);
    Uint8List with32(int at, int value) {
      final copy = Uint8List.fromList(file);
      ByteData.sublistView(copy).setUint32(at, value);
      return copy;
    }

    final clock = Stopwatch()..start();
    for (final bad in [
      with32(12, 0xffffffff), // Memory.
      with32(12, 0),
      with32(16, 0xffffffff), // Passes.
      with32(16, 0),
      with32(20, 9), // Lanes.
      with32(56, 0xffffffff), // Chunk size.
      with32(56, 0),
      Uint8List.fromList(file)..[10] = 9,
      Uint8List.fromList(file)..[11] = 9,
      file.sublist(0, 70),
    ]) {
      await expectLater(
        unlockBackup(bad, 'p'),
        fails(BackupFileProblem.damaged),
      );
    }
    expect(clock.elapsed, lessThan(const Duration(seconds: 1)));

    await expectLater(
      unlockBackup(Uint8List.fromList(file)..[9] = 2, 'p'),
      fails(BackupFileProblem.newerVersion),
    );
    await expectLater(
      unlockBackup(utf8.encode('Not a backup at all.'), 'p'),
      fails(BackupFileProblem.notABackup),
    );
    await expectLater(
      unlockBackup(Uint8List(0), 'p'),
      fails(BackupFileProblem.notABackup),
    );
  });

  test('a file made by other software from the description opens', () async {
    // See test/data/backup_v1.py. If this fails, old backups no longer open.
    final file = File('test/data/backup_v1.resow').readAsBytesSync();
    final content = await unlockBackup(file, 'correct horse battery staple');
    expect(utf8.decode(content), 'Made without Resow. ' * 20000);
  });
}

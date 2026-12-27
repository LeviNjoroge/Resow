import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';

import 'random.dart';

// The locked package. Described in docs/decisions/0010-sharing.md.

const _version = 1;
const _nonceSize = 24;
const _tagSize = 16;
const _smallest = 4 * 1024;

/// The server refuses anything larger once it is written as text.
const _largest = 1024 * 1024;

/// Too many notes for one link.
class PackageTooLarge implements Exception {
  const PackageTooLarge();
}

/// Altered, cut off, or locked with another key.
class PackageLocked implements Exception {
  const PackageLocked();
}

/// Locks [content] with a [key] made for this one link. [kind] is locked in
/// with it, so a server cannot pass a hand over off as a share.
Future<String> lockPackage(
  Uint8List content, {
  required Uint8List key,
  required String kind,
}) => compute(_lock, (content, key, kind));

Future<Uint8List> openPackage(
  String package, {
  required Uint8List key,
  required String kind,
}) => compute(_open, (package, key, kind));

final _cipher = DartXchacha20.poly1305Aead();

List<int> _context(String kind) => utf8.encode('resow-share/$_version/$kind');

Future<String> _lock((Uint8List, Uint8List, String) input) async {
  final (content, key, kind) = input;
  // The size of a package says how much is written about someone, so it is
  // rounded up to the next of a few sizes.
  var size = _smallest;
  while (size < content.length + 4) {
    size *= 2;
  }
  if (size > _largest) throw const PackageTooLarge();
  final padded = Uint8List(size)..setAll(4, content);
  ByteData.sublistView(padded).setUint32(0, content.length);
  final box = await _cipher.encrypt(
    padded,
    secretKey: SecretKeyData(key),
    nonce: randomBytes(_nonceSize),
    aad: _context(kind),
  );
  return base64.encode([
    _version,
    ...box.nonce,
    ...box.cipherText,
    ...box.mac.bytes,
  ]);
}

Future<Uint8List> _open((String, Uint8List, String) input) async {
  final (package, key, kind) = input;
  try {
    final bytes = base64.decode(package);
    const start = 1 + _nonceSize;
    final end = bytes.length - _tagSize;
    if (bytes[0] != _version || end < start + 4) throw const PackageLocked();
    final padded = Uint8List.fromList(
      await _cipher.decrypt(
        SecretBox(
          bytes.sublist(start, end),
          nonce: bytes.sublist(1, start),
          mac: Mac(bytes.sublist(end)),
        ),
        secretKey: SecretKeyData(key),
        aad: _context(kind),
      ),
    );
    final length = ByteData.sublistView(padded).getUint32(0);
    return padded.sublist(4, 4 + length);
  } on Object {
    throw const PackageLocked();
  }
}

/// The only form of a private word that the server ever sees.
Future<String> hashOf(String word) async {
  final hash = await const DartSha256().hash(utf8.encode(word));
  return hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

/// 256 random bits, safe in a link.
String randomWord() => base64Url.encode(randomBytes(32)).replaceAll('=', '');

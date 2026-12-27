import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';
import 'package:flutter/foundation.dart';

import 'random.dart';
import 'slow_key.dart';

// The locked file. Every number is described in
// docs/decisions/0009-backup-and-lock.md. Never change what version 1 means:
// people keep these files for years.

const _magic = [0x52, 0x45, 0x53, 0x4F, 0x57, 0x42, 0x41, 0x4B]; // RESOWBAK
const _version = 1;
const _headerSize = 60;
const _macSize = 32;
const _tagSize = 16;
const _chunkSize = 256 * 1024;

/// The largest file Resow makes or opens.
const maxBackupSize = 512 * 1024 * 1024;

enum BackupFileProblem {
  /// Some other kind of file.
  notABackup,

  /// Made by a later version of Resow.
  newerVersion,

  /// The words do not fit this file, or its first lines were altered.
  wrongPassphrase,

  /// Cut off or altered.
  damaged,
  tooLarge,
}

class BackupFileException implements Exception {
  const BackupFileException(this.problem);
  final BackupFileProblem problem;
}

/// How far along the work is, from 0 to 1. Making the key comes first and
/// cannot be measured.
typedef OnProgress = void Function(double done);

/// Locks [content] with words that only the reader knows.
Future<Uint8List> lockBackup(
  Uint8List content,
  String passphrase, {
  KeyCost cost = KeyCost.backup,
  OnProgress? onProgress,
}) async {
  final chunks = math.max(1, (content.length / _chunkSize).ceil());
  final size = _headerSize + _macSize + content.length + chunks * _tagSize;
  if (size > maxBackupSize) {
    throw const BackupFileException(BackupFileProblem.tooLarge);
  }
  final header = _Header(
    cost: cost,
    salt: randomBytes(16),
    noncePrefix: randomBytes(16),
    chunkSize: _chunkSize,
  );
  final headerBytes = header.toBytes();
  final (key, mac) = await _keys(passphrase, header, headerBytes);

  final file = Uint8List(size)
    ..setAll(0, headerBytes)
    ..setAll(_headerSize, mac);
  var at = _headerSize + _macSize;
  await _inBatches(chunks, onProgress, (first, count) async {
    final from = first * _chunkSize;
    final part = Uint8List.sublistView(
      content,
      from,
      math.min(from + count * _chunkSize, content.length),
    );
    final locked = await compute(_lockChunks, (
      key,
      headerBytes,
      part,
      first,
      chunks,
    ));
    file.setAll(at, locked);
    at += locked.length;
  });
  return file;
}

/// Opens a file made by [lockBackup]. Throws [BackupFileException] rather than
/// return anything that is not exactly what was locked.
Future<Uint8List> unlockBackup(
  Uint8List file,
  String passphrase, {
  OnProgress? onProgress,
}) async {
  final header = readBackupHeader(file);
  final headerBytes = Uint8List.sublistView(file, 0, _headerSize);
  final (key, mac) = await _keys(passphrase, header, headerBytes);
  final stored = file.sublist(_headerSize, _headerSize + _macSize);
  if (Mac(mac) != Mac(stored)) {
    throw const BackupFileException(BackupFileProblem.wrongPassphrase);
  }

  final body = Uint8List.sublistView(file, _headerSize + _macSize);
  final locked = header.chunkSize + _tagSize;
  final chunks = (body.length / locked).ceil();
  final size = body.length - chunks * _tagSize;
  if (chunks == 0 || size < (chunks - 1) * header.chunkSize) {
    throw const BackupFileException(BackupFileProblem.damaged);
  }
  final content = Uint8List(size);
  await _inBatches(chunks, onProgress, (first, count) async {
    final from = first * locked;
    final part = Uint8List.sublistView(
      body,
      from,
      math.min(from + count * locked, body.length),
    );
    final opened = await compute(_openChunks, (
      key,
      headerBytes,
      part,
      first,
      chunks,
    ));
    if (opened == null) {
      throw const BackupFileException(BackupFileProblem.damaged);
    }
    content.setAll(first * header.chunkSize, opened);
  });
  return content;
}

/// Checks a file before any slow work. Sizes and costs from a file are never
/// trusted: a hostile one could ask for all the memory there is.
@visibleForTesting
BackupHeader readBackupHeader(Uint8List file) {
  if (file.length > maxBackupSize) {
    throw const BackupFileException(BackupFileProblem.tooLarge);
  }
  if (file.length < 10 || !listEquals(file.sublist(0, 8), _magic)) {
    throw const BackupFileException(BackupFileProblem.notABackup);
  }
  final view = ByteData.sublistView(file);
  final version = view.getUint16(8);
  if (version > _version) {
    throw const BackupFileException(BackupFileProblem.newerVersion);
  }
  if (version == 0 || file.length < _headerSize + _macSize + _tagSize) {
    throw const BackupFileException(BackupFileProblem.damaged);
  }
  final header = _Header(
    cost: KeyCost(memory: view.getUint32(12), passes: view.getUint32(16)),
    salt: file.sublist(24, 40),
    noncePrefix: file.sublist(40, 56),
    chunkSize: view.getUint32(56),
  );
  final fine =
      view.getUint8(10) == _argon2id &&
      view.getUint8(11) == _xchacha &&
      header.cost.memory >= 1024 &&
      header.cost.memory <= 256 * 1024 &&
      header.cost.passes >= 1 &&
      header.cost.passes <= 10 &&
      view.getUint32(20) == 1 &&
      header.chunkSize >= 4096 &&
      header.chunkSize <= 16 * 1024 * 1024;
  if (!fine) throw const BackupFileException(BackupFileProblem.damaged);
  return header;
}

const _argon2id = 1;
const _xchacha = 1;

typedef BackupHeader = _Header;

class _Header {
  const _Header({
    required this.cost,
    required this.salt,
    required this.noncePrefix,
    required this.chunkSize,
  });

  final KeyCost cost;
  final Uint8List salt;
  final Uint8List noncePrefix;
  final int chunkSize;

  Uint8List toBytes() {
    final bytes = Uint8List(_headerSize)
      ..setAll(0, _magic)
      ..setAll(24, salt)
      ..setAll(40, noncePrefix);
    ByteData.sublistView(bytes)
      ..setUint16(8, _version)
      ..setUint8(10, _argon2id)
      ..setUint8(11, _xchacha)
      ..setUint32(12, cost.memory)
      ..setUint32(16, cost.passes)
      ..setUint32(20, 1)
      ..setUint32(56, chunkSize);
    return bytes;
  }
}

/// The key for the content, and the proof that the words and header are right.
Future<(Uint8List, Uint8List)> _keys(
  String passphrase,
  _Header header,
  Uint8List headerBytes,
) async {
  final both = await slowKey(
    passphrase,
    salt: header.salt,
    cost: header.cost,
    length: 64,
  );
  final mac = await const DartHmac(DartSha256())
      .calculateMac(headerBytes, secretKey: SecretKeyData(both.sublist(32)));
  return (both.sublist(0, 32), Uint8List.fromList(mac.bytes));
}

/// Runs [work] over all chunks, a few at a time, so that progress shows. On a
/// phone each batch runs away from the screen's own thread. In a browser the
/// screen gets a turn between batches.
Future<void> _inBatches(
  int chunks,
  OnProgress? onProgress,
  Future<void> Function(int first, int count) work,
) async {
  const batch = kIsWeb ? 1 : 32;
  for (var first = 0; first < chunks; first += batch) {
    onProgress?.call(first / chunks);
    if (kIsWeb) await Future<void>.delayed(Duration.zero);
    await work(first, math.min(batch, chunks - first));
  }
  onProgress?.call(1);
}

typedef _Chunks = (
  Uint8List key,
  Uint8List header,
  Uint8List part,
  int first,
  int total,
);

final _cipher = DartXchacha20.poly1305Aead();

/// The random part, the chunk's number, then whether it is the last one. So
/// chunks cannot be reordered, repeated or left out, and a file cannot be cut
/// short unnoticed.
Uint8List _nonce(Uint8List header, int index, int total) {
  final nonce = Uint8List(24)..setAll(0, header.sublist(40, 56));
  ByteData.sublistView(nonce).setUint32(19, index);
  nonce[23] = index == total - 1 ? 1 : 0;
  return nonce;
}

Future<Uint8List> _lockChunks(_Chunks input) async {
  final (key, header, part, first, total) = input;
  final size = ByteData.sublistView(header).getUint32(56);
  final out = BytesBuilder(copy: false);
  for (var i = 0; i == 0 || i * size < part.length; i++) {
    final box = await _cipher.encrypt(
      Uint8List.sublistView(
        part,
        i * size,
        math.min((i + 1) * size, part.length),
      ),
      secretKey: SecretKeyData(key),
      nonce: _nonce(header, first + i, total),
      aad: header,
    );
    out
      ..add(box.cipherText)
      ..add(box.mac.bytes);
  }
  return out.takeBytes();
}

/// Null when any of it is not what was locked.
Future<Uint8List?> _openChunks(_Chunks input) async {
  final (key, header, part, first, total) = input;
  final size = ByteData.sublistView(header).getUint32(56) + _tagSize;
  final out = BytesBuilder(copy: false);
  for (var i = 0; i * size < part.length; i++) {
    final end = math.min((i + 1) * size, part.length);
    try {
      out.add(
        await _cipher.decrypt(
          SecretBox(
            Uint8List.sublistView(part, i * size, end - _tagSize),
            nonce: _nonce(header, first + i, total),
            mac: Mac(Uint8List.sublistView(part, end - _tagSize, end)),
          ),
          secretKey: SecretKeyData(key),
          aad: header,
        ),
      );
    } on SecretBoxAuthenticationError {
      return null;
    }
  }
  return out.takeBytes();
}

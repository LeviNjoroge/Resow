import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

enum LockKind {
  off('Off'),
  pin('PIN'),
  fingerprint('Fingerprint');

  const LockKind(this.words);
  final String words;
}

/// Everything kept about the lock. The PIN itself is not: only a salted, slow
/// hash of it.
class LockRecord {
  const LockRecord({
    required this.kind,
    required this.salt,
    required this.hash,
    this.after = const Duration(minutes: 1),
    this.wrong = 0,
    this.wrongAt = 0,
  });

  factory LockRecord.fromJson(String text) {
    final json = jsonDecode(text) as Map<String, Object?>;
    return LockRecord(
      kind: LockKind.values.byName(json['kind']! as String),
      salt: base64.decode(json['salt']! as String),
      hash: base64.decode(json['hash']! as String),
      after: Duration(seconds: json['after']! as int),
      wrong: json['wrong']! as int,
      wrongAt: json['wrong_at']! as int,
    );
  }

  final LockKind kind;
  final Uint8List salt;
  final Uint8List hash;

  /// How long Resow may be out of sight before it locks.
  final Duration after;

  /// Wrong tries since the last right one, and when the last of them was.
  final int wrong;
  final int wrongAt;

  String toJson() => jsonEncode({
    'kind': kind.name,
    'salt': base64.encode(salt),
    'hash': base64.encode(hash),
    'after': after.inSeconds,
    'wrong': wrong,
    'wrong_at': wrongAt,
  });

  LockRecord copyWith({
    LockKind? kind,
    Duration? after,
    int? wrong,
    int? wrongAt,
  }) => LockRecord(
    kind: kind ?? this.kind,
    salt: salt,
    hash: hash,
    after: after ?? this.after,
    wrong: wrong ?? this.wrong,
    wrongAt: wrongAt ?? this.wrongAt,
  );

  static const _waits = [30, 60, 5 * 60, 15 * 60, 60 * 60];

  /// The first four slips are free. After that each one waits longer.
  Duration get _wait => wrong < 5
      ? Duration.zero
      : Duration(seconds: _waits[math.min(wrong - 5, _waits.length - 1)]);

  /// How long until another try. Turning the clock back never shortens it.
  Duration waitLeft(DateTime now) {
    final passed = now.millisecondsSinceEpoch - wrongAt;
    if (passed < 0) return _wait;
    final left = _wait - Duration(milliseconds: passed);
    return left.isNegative ? Duration.zero : left;
  }
}

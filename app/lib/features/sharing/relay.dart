import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/backend.dart';
import '../../core/data/sharing.dart';

enum RelayProblem {
  offline,

  /// Expired, cancelled, used or unknown. The server never says which.
  notAvailable,
  tooMany,
  tooLarge,
  failed,
}

class RelayException implements Exception {
  const RelayException(this.problem);
  final RelayProblem problem;
}

/// Passes locked packages from one device to another. It gets hashes and
/// packages it cannot open, and nothing else.
abstract interface class Relay {
  Future<({String id, DateTime expiresAt})> create({
    required String lookupHash,
    required String manageHash,
    required ShareKind kind,
    required String package,
  });

  /// Reserves the package for ten minutes.
  Future<({ShareKind kind, String package})> claim(
    String lookupHash,
    String claimHash,
  );

  /// Erases the package, once it is saved here.
  Future<void> confirm(String lookupHash, String claimHash);

  Future<void> cancel(String id, String manageHash);
}

/// Null when this build has no server. Sharing then says so and does nothing.
final relayProvider = Provider<Relay?>((ref) {
  if (!hasBackend) return null;
  final client = http.Client();
  ref.onDispose(client.close);
  return HttpRelay(client, base: supabaseUrl, key: supabaseKey);
});

class HttpRelay implements Relay {
  HttpRelay(this._client, {required this.base, required this.key});

  final http.Client _client;
  final String base;
  final String key;

  static const _patience = Duration(seconds: 20);

  @override
  Future<({String id, DateTime expiresAt})> create({
    required String lookupHash,
    required String manageHash,
    required ShareKind kind,
    required String package,
  }) async {
    final json = await _call('create-share', {
      'lookup_hash': lookupHash,
      'manage_hash': manageHash,
      'kind': kind.wire,
      'package': package,
    });
    return _expect(
      () => (
        id: json['id']! as String,
        expiresAt: DateTime.parse(json['expires_at']! as String),
      ),
    );
  }

  @override
  Future<({ShareKind kind, String package})> claim(
    String lookupHash,
    String claimHash,
  ) async {
    final json = await _call('claim-share', {
      'lookup_hash': lookupHash,
      'claim_hash': claimHash,
    });
    return _expect(
      () => (
        kind: ShareKind.values.firstWhere((k) => k.wire == json['kind']),
        package: json['package']! as String,
      ),
    );
  }

  @override
  Future<void> confirm(String lookupHash, String claimHash) => _call(
    'confirm-share',
    {'lookup_hash': lookupHash, 'claim_hash': claimHash},
  );

  @override
  Future<void> cancel(String id, String manageHash) =>
      _call('cancel-share', {'id': id, 'manage_hash': manageHash});

  T _expect<T>(T Function() read) {
    try {
      return read();
    } on Object {
      throw const RelayException(RelayProblem.failed);
    }
  }

  Future<Map<String, Object?>> _call(
    String name,
    Map<String, String> fields,
  ) async {
    final http.Response answer;
    try {
      answer = await _client
          .post(
            Uri.parse('$base/functions/v1/$name'),
            headers: {'apikey': key, 'Content-Type': 'application/json'},
            body: jsonEncode(fields),
          )
          .timeout(_patience);
    } on Object {
      // No connection, or one too slow to use. The detail could hold a hash.
      throw const RelayException(RelayProblem.offline);
    }
    if (answer.statusCode ~/ 100 == 2) {
      return _expect(() => jsonDecode(answer.body) as Map<String, Object?>);
    }
    throw RelayException(switch (answer.statusCode) {
      404 when answer.body.contains('not_available') =>
        RelayProblem.notAvailable,
      413 => RelayProblem.tooLarge,
      429 => RelayProblem.tooMany,
      _ => RelayProblem.failed,
    });
  }
}

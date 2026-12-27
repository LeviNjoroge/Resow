import 'package:resow/core/crypto/random.dart';
import 'package:resow/core/crypto/share_box.dart';
import 'package:resow/core/data/sharing.dart';
import 'package:resow/features/sharing/relay.dart';
import 'package:resow/features/sharing/share_link.dart';

/// Behaves like the four functions in supabase/functions, in memory.
class FakeRelay implements Relay {
  FakeRelay(this.now);

  DateTime Function() now;
  bool offline = false;

  /// Everything the server was ever told, for "it learned nothing" checks.
  final heard = <String>[];
  final rows = <String, _Row>{};

  Future<void> _hear(List<String> words) async {
    if (offline) throw const RelayException(RelayProblem.offline);
    heard.addAll(words);
  }

  Never _refuse() => throw const RelayException(RelayProblem.notAvailable);

  @override
  Future<({String id, DateTime expiresAt})> create({
    required String lookupHash,
    required String manageHash,
    required ShareKind kind,
    required String package,
  }) async {
    await _hear([lookupHash, manageHash, kind.wire, package]);
    if (package.length > 1400000) {
      throw const RelayException(RelayProblem.tooLarge);
    }
    final row = _Row(
      'id-${rows.length}',
      manageHash,
      kind,
      now().add(const Duration(days: 7)),
      package,
    );
    rows[lookupHash] = row;
    return (id: row.id, expiresAt: row.expiresAt);
  }

  @override
  Future<({ShareKind kind, String package})> claim(
    String lookupHash,
    String claimHash,
  ) async {
    await _hear([lookupHash, claimHash]);
    final row = rows[lookupHash];
    if (row?.package == null || !row!.expiresAt.isAfter(now())) _refuse();
    final free =
        row.claimUntil == null ||
        row.claimUntil!.isBefore(now()) ||
        row.claim == claimHash;
    if (!free) _refuse();
    row
      ..claim = claimHash
      ..claimUntil = now().add(const Duration(minutes: 10));
    return (kind: row.kind, package: row.package!);
  }

  @override
  Future<void> confirm(String lookupHash, String claimHash) async {
    await _hear([lookupHash, claimHash]);
    final row = rows[lookupHash];
    if (row?.package == null || row!.claim != claimHash) _refuse();
    row.package = null;
  }

  @override
  Future<void> cancel(String id, String manageHash) async {
    await _hear([id, manageHash]);
    final row = rows.values.where((r) => r.id == id).firstOrNull;
    if (row?.package == null || row!.manageHash != manageHash) _refuse();
    row.package = null;
  }
}

class _Row {
  _Row(this.id, this.manageHash, this.kind, this.expiresAt, this.package);

  final String id;
  final String manageHash;
  final ShareKind kind;
  final DateTime expiresAt;
  String? package;
  String? claim;
  DateTime? claimUntil;
}

/// Puts [package] on the server as another phone would, and returns the link.
Future<String> makeLink(FakeRelay relay, SharePackage package) async {
  final link = ShareLink(token: randomWord(), key: randomBytes(32));
  await relay.create(
    lookupHash: await hashOf(link.token),
    manageHash: 'm',
    kind: package.kind,
    package: await lockPackage(
      encodePackage(package),
      key: link.key,
      kind: package.kind.wire,
    ),
  );
  return link.address;
}

/// Button words that are wider than 280 at twice the text size.
const longButtons = {
  'I do not have Resow yet',
  'Change the number',
  'Cancel earlier link',
};

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/crypto/random.dart';
import '../../core/crypto/share_box.dart';
import '../../core/data/drift_records.dart';
import '../../core/data/sharing.dart';
import '../records.dart';
import 'relay.dart';
import 'share_link.dart';

/// Why a link could not be opened, when this phone knows more than the server.
enum LinkProblem { mine, usedHere, unreadable }

class LinkException implements Exception {
  const LinkException(this.problem);
  final LinkProblem problem;
}

/// A link that was just made. Only in memory: it holds the key.
typedef MadeLink = ({String address, String serverId, String manageToken});

/// Someone's package, opened but not saved.
class OpenedPackage {
  const OpenedPackage(this.package, this._lookup, this._claim);
  final SharePackage package;
  final String _lookup;
  final String _claim;
}

final sharingProvider = Provider<Sharing?>((ref) {
  final relay = ref.watch(relayProvider);
  return relay == null
      ? null
      : Sharing(relay, () => ref.read(localRecordsProvider.future));
});

/// Makes links and opens them. Nothing leaves this device unless it is locked
/// first.
class Sharing {
  Sharing(this._relay, this._records);

  final Relay _relay;
  final Future<DriftRecords> Function() _records;

  Future<MadeLink> send(SharePackage package) async {
    final records = await _records();
    final link = ShareLink(token: randomWord(), key: randomBytes(32));
    final manage = randomWord();
    final lookup = await hashOf(link.token);
    final made = await _relay.create(
      lookupHash: lookup,
      manageHash: await hashOf(manage),
      kind: package.kind,
      package: await lockPackage(
        encodePackage(package),
        key: link.key,
        kind: package.kind.wire,
      ),
    );
    await records.rememberShare(
      serverId: made.id,
      manageToken: manage,
      personIds: [for (final person in package.people) person.id],
      expiresAt: made.expiresAt,
    );
    await records.rememberLink(lookup, made: true);
    return (address: link.address, serverId: made.id, manageToken: manage);
  }

  /// Done when the link no longer works, whoever stopped it.
  Future<void> cancel(String serverId, String manageToken) async {
    try {
      await _relay.cancel(serverId, await hashOf(manageToken));
    } on RelayException catch (error) {
      if (error.problem != RelayProblem.notAvailable) rethrow;
    }
    await (await _records()).forgetShare(serverId);
  }

  /// Fetches and unlocks a package. [claim] is a word of this one attempt, so
  /// that it can be repeated.
  Future<OpenedPackage> open(ShareLink link, String claim) async {
    final records = await _records();
    final lookup = await hashOf(link.token);
    switch (await records.seenLink(lookup)) {
      case 'made':
        throw const LinkException(LinkProblem.mine);
      case 'collected':
        throw const LinkException(LinkProblem.usedHere);
    }
    final claimHash = await hashOf(claim);
    final found = await _relay.claim(lookup, claimHash);
    try {
      final content = await openPackage(
        found.package,
        key: link.key,
        kind: found.kind.wire,
      );
      return OpenedPackage(
        decodePackage(content, found.kind),
        lookup,
        claimHash,
      );
    } on Object {
      throw const LinkException(LinkProblem.unreadable);
    }
  }

  /// Call it once the package is saved here. The server's copy is erased now,
  /// or the next time there is a connection.
  Future<void> collected(OpenedPackage opened) async {
    final records = await _records();
    await records.rememberLink(opened._lookup, made: false);
    await records.confirmLater(opened._lookup, opened._claim);
    unawaited(confirmSaved());
  }

  Future<void> confirmSaved() async {
    try {
      final records = await _records();
      for (final MapEntry(:key, :value)
          in (await records.toConfirm()).entries) {
        try {
          await _relay.confirm(key, value);
        } on RelayException catch (error) {
          // It has expired, so there is nothing left to erase.
          if (error.problem != RelayProblem.notAvailable) return;
        }
        await records.confirmed(key);
      }
    } on Object {
      // Tried again the next time Resow opens. The package expires anyway.
    }
  }
}

/// What to say when something did not work. Never says more than is known.
String sharingWords(Object error) => switch (error) {
  RelayException(problem: RelayProblem.offline) =>
    'You’re offline. Your choices are saved. Try again when you’re connected.',
  RelayException(problem: RelayProblem.tooMany) =>
    'Too many tries. Wait a while and try again.',
  RelayException(problem: RelayProblem.tooLarge) || PackageTooLarge() =>
    'There are too many notes for one link. Leave out some notes or people, '
        'then try again.',
  _ => 'That did not work. Nothing has changed. Try again.',
};

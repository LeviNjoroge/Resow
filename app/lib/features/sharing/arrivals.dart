import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/routing/routes.dart';
import 'share_link.dart';

/// Links from other apps, on Android. Set in `main`.
final incomingLinksProvider = Provider<Stream<Uri>>(
  (ref) => const Stream.empty(),
);

/// The shared link on its way to the Accept screen. In memory only: it holds
/// the key to what it carries.
class Arrivals {
  Object? _next;

  bool get waiting => _next != null;

  void put(String text) {
    try {
      _next = ShareLink.parse(text);
    } on BadShareLink catch (problem) {
      _next = problem;
    }
  }

  /// The link, once. Throws [BadShareLink] when part of it was missing.
  ShareLink? take() {
    final next = _next;
    _next = null;
    if (next is BadShareLink) throw next;
    return next as ShareLink?;
  }

  /// Takes a link out of the address, so that no history remembers it.
  String? redirect(Uri address) {
    final path = address.path;
    if (!path.startsWith('/s/') || path == Routes.openShared) return null;
    put('https://$shareHost$address');
    return Routes.openShared;
  }
}

final arrivalsProvider = Provider<Arrivals>((ref) => Arrivals());

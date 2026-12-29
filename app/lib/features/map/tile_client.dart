import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart';
import 'package:http/retry.dart';

/// Makes the connection for the map's pictures. Tests put their own here.
final tileInternetProvider = Provider<Client Function()>((ref) => Client.new);

/// After this long without an answer a picture counts as slow.
const tilePatience = Duration(seconds: 6);

/// Fetches the map picture and only says whether that works. `flutter_map`
/// would otherwise print the address of every tile that failed, which tells
/// where the reader was looking and holds the provider's key.
class TileClient extends BaseClient {
  TileClient(this.onWork, {this.onSlow, Client? inner})
    : _inner = inner ?? RetryClient(Client(), retries: 1);

  final Client _inner;
  final void Function(bool works) onWork;

  /// A picture has not come for [tilePatience]. It may still come.
  final void Function()? onSlow;

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    final slow = onSlow == null ? null : Timer(tilePatience, onSlow!);
    try {
      final response = await _inner.send(request);
      // 304: the picture we kept is still right.
      onWork(response.statusCode == 200 || response.statusCode == 304);
      return response;
    } on RequestAbortedException {
      // The map moved on before the tile came.
      rethrow;
    } on Object {
      onWork(false);
      rethrow;
    } finally {
      slow?.cancel();
    }
  }

  @override
  void close() => _inner.close();
}

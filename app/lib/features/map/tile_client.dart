import 'package:http/http.dart';
import 'package:http/retry.dart';

/// Fetches the map picture and only says whether that works. `flutter_map`
/// would otherwise print the address of every tile that failed, which tells
/// where the reader was looking and holds the provider's key.
class TileClient extends BaseClient {
  TileClient(this.onWork, {Client? inner})
    : _inner = inner ?? RetryClient(Client(), retries: 1);

  final Client _inner;
  final void Function(bool works) onWork;

  @override
  Future<StreamedResponse> send(BaseRequest request) async {
    try {
      final response = await _inner.send(request);
      onWork(response.statusCode == 200);
      return response;
    } on RequestAbortedException {
      // The map moved on before the tile came.
      rethrow;
    } on Object {
      onWork(false);
      rethrow;
    }
  }

  @override
  void close() => _inner.close();
}

import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// A browser hands over the picture itself and leaves no copy.
Future<void> forgetFile(String path) async => web.URL.revokeObjectURL(path);

/// Reads a finished recording out of the browser's memory and frees it.
/// Answers with the bytes and a file ending.
Future<(Uint8List, String)> takeRecording(String address) async {
  try {
    final blob = await (await web.window.fetch(address.toJS).toDart)
        .blob()
        .toDart;
    final bytes = (await blob.arrayBuffer().toDart).toDart.asUint8List();
    final ending = switch (blob.type.toLowerCase()) {
      final type when type.contains('webm') => 'webm',
      final type when type.contains('mp4') => 'm4a',
      final type when type.contains('ogg') || type.contains('opus') => 'ogg',
      final type when type.contains('aac') => 'aac',
      _ => 'wav',
    };
    return (bytes, ending);
  } finally {
    web.URL.revokeObjectURL(address);
  }
}

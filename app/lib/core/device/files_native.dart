import 'dart:io';
import 'dart:typed_data';

/// Deletes the plain copy that the picture chooser leaves behind, and the
/// folder made for it.
Future<void> forgetFile(String path) async {
  try {
    final file = File(path);
    await file.delete();
    await file.parent.delete(); // Refused unless it is empty.
  } on FileSystemException {
    // Already gone, or the folder is in use.
  }
}

/// Only a browser keeps a recording behind an address.
Future<(Uint8List, String)> takeRecording(String address) =>
    throw UnsupportedError('Recordings are streamed here');

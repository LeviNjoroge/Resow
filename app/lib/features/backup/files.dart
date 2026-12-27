import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/crypto/backup_file.dart';

typedef PickedFile = ({String name, Future<Uint8List> Function() read});

/// Files outside the app, chosen by the reader each time.
abstract interface class Files {
  bool get canSend;

  /// False when the reader changed their mind.
  Future<bool> save(String name, Uint8List bytes);

  /// To another app, such as mail or a drive.
  Future<bool> send(String name, Uint8List bytes);
  Future<PickedFile?> pick();
}

final filesProvider = Provider<Files>((ref) => const DeviceFiles());

class DeviceFiles implements Files {
  const DeviceFiles();

  static const _kind = 'application/octet-stream';

  /// A browser downloads the file, and the reader sends it from there.
  @override
  bool get canSend => !kIsWeb;

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    final place = await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: _kind,
    );
    // A browser never says where it put a download.
    return kIsWeb || place != null;
  }

  @override
  Future<bool> send(String name, Uint8List bytes) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: _kind)],
        fileNameOverrides: [name],
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }

  @override
  Future<PickedFile?> pick() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    return (
      name: file.name,
      read: () async {
        // Checked before it fills the memory.
        if ((await file.length() ?? 0) > maxBackupSize) {
          throw const BackupFileException(BackupFileProblem.tooLarge);
        }
        return file.readAsBytes();
      },
    );
  }
}

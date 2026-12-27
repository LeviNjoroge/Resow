import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../security/database_key.dart';
import '../data_errors.dart';
import 'database.dart';

/// Opens the encrypted records in the app's private folder.
Future<ResowDatabase> openDatabase() async {
  final folder = await getApplicationSupportDirectory();
  return openEncrypted(
    File(p.join(folder.path, 'records', 'resow.db')),
    const PhoneKeyVault(),
  );
}

// One at a time, so that two starts can never each make a key.
Future<void> _last = Future.value();

Future<ResowDatabase> openEncrypted(File file, KeyVault vault) {
  final result = _last.then((_) => _open(file, vault));
  _last = result.then((_) {}, onError: (_) {});
  return result;
}

Future<ResowDatabase> _open(File file, KeyVault vault) async {
  ResowDatabase? db;
  try {
    if (_isPlain(file)) {
      throw const RecordsUnavailable(OpenProblem.notEncrypted);
    }
    final key = await _key(vault, hasRecords: _hasRecords(file));
    await file.parent.create(recursive: true);

    db = ResowDatabase(
      NativeDatabase.createInBackground(file, setup: _setup(key)),
    );
    // Opens the file and runs any migration now, so a problem shows here.
    await db.customSelect('SELECT 1').get();
    if (_isPlain(file)) {
      throw const RecordsUnavailable(OpenProblem.notEncrypted);
    }
    return db;
  } catch (error) {
    try {
      await db?.close();
    } catch (_) {}
    throw recordsUnavailable(error);
  }
}

/// Reads the key, or makes one if this phone has no records yet.
Future<String> _key(KeyVault vault, {required bool hasRecords}) async {
  try {
    final saved = await vault.read();
    if (saved != null) {
      if (isDatabaseKey(saved)) return saved;
      throw const RecordsUnavailable(OpenProblem.keyUnavailable);
    }
    if (hasRecords) throw const RecordsUnavailable(OpenProblem.keyMissing);

    final made = newDatabaseKey();
    await vault.write(made);
    if (await vault.read() == made) return made;
  } on RecordsUnavailable {
    rethrow;
  } catch (_) {
    // Fall through: the details could name the key.
  }
  throw const RecordsUnavailable(OpenProblem.keyUnavailable);
}

/// SQLite makes an empty file before its first write. That holds no records.
bool _hasRecords(File file) => [
  file,
  File('${file.path}-wal'),
  File('${file.path}-journal'),
].any((f) => f.existsSync() && f.lengthSync() > 0);

/// An unencrypted SQLite file starts with these words.
bool _isPlain(File file) {
  if (!file.existsSync()) return false;
  final reader = file.openSync();
  try {
    return latin1.decode(reader.readSync(16)) == 'SQLite format 3\x00';
  } finally {
    reader.closeSync();
  }
}

// Runs in the database's own isolate, before drift touches the file.
void Function(Database) _setup(String key) => (db) {
  try {
    // Only the encrypted build knows this pragma. Plain SQLite returns nothing
    // and would ignore the key, so stop before anything is written.
    if (db.select('PRAGMA cipher').isEmpty) {
      throw const RecordsUnavailable(OpenProblem.notEncrypted);
    }
    db
      ..execute("PRAGMA cipher = 'chacha20'")
      // Already random, so it is used as it is, without slow stretching.
      ..execute("PRAGMA key = 'raw:hex:$key'")
      // Fails here if the key does not fit.
      ..select('SELECT count(*) FROM sqlite_master')
      ..execute('PRAGMA busy_timeout = 5000')
      ..execute('PRAGMA journal_mode = WAL')
      // Wait for the disk on every save. The faster setting can lose the last
      // visit if the battery dies.
      ..execute('PRAGMA synchronous = FULL')
      ..execute('PRAGMA temp_store = MEMORY');
  } catch (error) {
    // Database errors quote the statement, and one of these holds the key.
    throw recordsUnavailable(error);
  }
};

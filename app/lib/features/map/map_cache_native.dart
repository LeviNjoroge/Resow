import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../core/security/database_key.dart';
import 'map_cache.dart';

MapCache makeMapCache() => EncryptedMapCache(_file, const _MapKeyVault());

Future<File> _file() async =>
    File(p.join((await getApplicationCacheDirectory()).path, 'map', 'map.db'));

/// Deletes the whole map when nobody opened it for [mapKept]. While it is in
/// use, opening it drops the old parts.
Future<void> forgetOldMap() async {
  try {
    await forgetMapOlderThan(await _file(), DateTime.now().subtract(mapKept));
  } on Object {
    // Tried again the next time the app starts.
  }
}

Future<void> forgetMapOlderThan(File file, DateTime limit) async {
  final files = _all(file).where((f) => f.existsSync());
  if (files.every((f) => f.lastModifiedSync().isBefore(limit))) _delete(file);
}

/// Apart from the key to the records, so nothing here can touch that one.
class _MapKeyVault implements KeyVault {
  const _MapKeyVault();

  static const _name = 'map_key';
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(storageNamespace: 'resow_map'),
  );

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String key) => _storage.write(key: _name, value: key);
}

/// Pictures of the map show where people live, so they are encrypted with the
/// same cipher as the records, and under a key of their own. They can always be
/// fetched again: when anything is wrong with them they are thrown away.
class EncryptedMapCache implements MapCache {
  EncryptedMapCache(
    this._where,
    this._vault, {
    this.now = DateTime.now,
    this.room = mapRoom,
  });

  final Future<File> Function() _where;
  final KeyVault _vault;
  final DateTime Function() now;
  final int room;

  Future<Database?>? _opening;
  Database? _db;
  var _closed = false;
  var _added = 0;

  @override
  bool get isSupported => true;

  Future<Database?> _ready() => _opening ??= _open();

  Future<Database?> _open() async {
    try {
      final file = await _where();
      var key = await _vault.read();
      if (key == null || !isDatabaseKey(key)) {
        _delete(file);
        key = newDatabaseKey();
        await _vault.write(key);
        if (await _vault.read() != key) return null;
      }
      if (_closed) return null;
      await file.parent.create(recursive: true);
      try {
        _db = _openFile(file, key);
      } on SqliteException {
        // Damaged, or from another key.
        _delete(file);
        _db = _openFile(file, key);
      }
      _tidy(_db!);
      return _db;
    } on Object {
      // The map then works without it. The details could name the key.
      return null;
    }
  }

  static Database _openFile(File file, String key) {
    final db = sqlite3.open(file.path);
    try {
      // Only the encrypted build knows this. Never keep the map in plain sight.
      if (db.select('PRAGMA cipher').isEmpty) throw StateError('no cipher');
      db
        ..execute("PRAGMA cipher = 'chacha20'")
        ..execute("PRAGMA key = 'raw:hex:$key'")
        ..select('SELECT count(*) FROM sqlite_master')
        ..execute('PRAGMA journal_mode = WAL')
        // Losing a picture costs nothing, so never wait for the disk.
        ..execute('PRAGMA synchronous = OFF')
        ..execute('PRAGMA temp_store = MEMORY')
        ..execute(
          'CREATE TABLE IF NOT EXISTS tiles (url TEXT PRIMARY KEY, '
          'picture BLOB NOT NULL, fetched INTEGER NOT NULL, '
          'stale INTEGER NOT NULL, modified INTEGER, etag TEXT) WITHOUT ROWID',
        );
      return db;
    } on Object {
      db.close();
      rethrow;
    }
  }

  /// Drops what is too old, then the oldest until the rest fits.
  void _tidy(Database db) {
    db
      ..execute('DELETE FROM tiles WHERE fetched < ?', [
        now().subtract(mapKept).millisecondsSinceEpoch,
      ])
      ..execute(
        'DELETE FROM tiles WHERE url IN (SELECT url FROM (SELECT url, '
        'sum(length(picture)) OVER (ORDER BY fetched DESC, url) AS used '
        'FROM tiles) WHERE used > ?)',
        [room],
      );
  }

  @override
  Future<CachedMapTile?> getTile(String url) async {
    try {
      final db = await _ready();
      if (db == null || _closed) return null;
      final rows = db.select('SELECT * FROM tiles WHERE url = ?', [url]);
      if (rows.isEmpty) return null;
      final row = rows.single;
      final modified = row['modified'] as int?;
      return (
        bytes: row['picture'] as Uint8List,
        metadata: CachedMapTileMetadata(
          staleAt: _date(row['stale'] as int),
          lastModified: modified == null ? null : _date(modified),
          etag: row['etag'] as String?,
        ),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<void> putTile({
    required String url,
    required CachedMapTileMetadata metadata,
    Uint8List? bytes,
  }) async {
    try {
      final db = await _ready();
      if (db == null || _closed) return;
      final facts = [
        now().millisecondsSinceEpoch,
        metadata.staleAt.millisecondsSinceEpoch,
        metadata.lastModified?.millisecondsSinceEpoch,
        metadata.etag,
      ];
      if (bytes == null) {
        // The server said that the picture we have is still right.
        db.execute(
          'UPDATE tiles SET fetched = ?, stale = ?, '
          'modified = coalesce(?, modified), etag = coalesce(?, etag) '
          'WHERE url = ?',
          [...facts, url],
        );
      } else {
        db.execute(
          'INSERT OR REPLACE INTO tiles '
          '(fetched, stale, modified, etag, url, picture) '
          'VALUES (?, ?, ?, ?, ?, ?)',
          [...facts, url, bytes],
        );
        if (++_added % 200 == 0) _tidy(db);
      }
    } on Object {
      // Full or damaged: the picture is on screen anyway.
    }
  }

  @override
  void close() {
    _closed = true;
    _db?.close();
    _db = null;
  }

  static DateTime _date(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
}

Iterable<File> _all(File file) =>
    ['', '-wal', '-shm', '-journal'].map((end) => File('${file.path}$end'));

void _delete(File file) {
  for (final f in _all(file)) {
    if (f.existsSync()) f.deleteSync();
  }
}

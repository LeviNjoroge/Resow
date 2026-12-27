import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:resow/features/map/map_cache_native.dart';

import '../data/support.dart';

const _url = 'https://tile.example/17/78410/65669.png';

void main() {
  late Directory folder;
  late File file;
  late FakeVault vault;
  late DateTime today;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('resow_map');
    file = File(p.join(folder.path, 'map', 'map.db'));
    vault = FakeVault();
    today = DateTime.utc(2026, 12, 27, 12);
  });
  tearDown(() => folder.deleteSync(recursive: true));

  EncryptedMapCache open({int room = 1 << 20}) =>
      EncryptedMapCache(() async => file, vault, now: () => today, room: room);

  CachedMapTileMetadata facts([String? etag]) => CachedMapTileMetadata(
    staleAt: today.add(const Duration(days: 7)),
    lastModified: DateTime.utc(2026, 12),
    etag: etag,
  );

  Future<void> put(EncryptedMapCache cache, String url, [int size = 100]) =>
      cache.putTile(url: url, metadata: facts('a'), bytes: Uint8List(size));

  test('keeps a picture, and nothing readable on disk', () async {
    final words = utf8.encode('a picture of Second lane, repeated');
    var cache = open();
    await cache.putTile(url: _url, metadata: facts('a'), bytes: words);
    // Read while still open, so that the write-ahead file counts too.
    for (final f in file.parent.listSync().whereType<File>()) {
      final raw = latin1.decode(f.readAsBytesSync());
      expect(raw, isNot(contains('Second lane')), reason: f.path);
      expect(raw, isNot(contains('78410')), reason: f.path);
      expect(raw, isNot(startsWith('SQLite format 3')), reason: f.path);
    }
    cache.close();

    cache = open();
    final kept = await cache.getTile(_url);
    expect(kept!.bytes, words);
    expect(kept.metadata, facts('a'));
    expect(await cache.getTile('$_url?'), isNull);
    // "Not changed" renews the dates and keeps the picture.
    today = today.add(const Duration(days: 8));
    await cache.putTile(url: _url, metadata: facts());
    final renewed = await cache.getTile(_url);
    expect(renewed!.bytes, words);
    expect(renewed.metadata.staleAt, today.add(const Duration(days: 7)));
    expect(renewed.metadata.etag, 'a');
    cache.close();
  });

  test('forgets after two weeks, and the oldest when full', () async {
    var cache = open(room: 250);
    await put(cache, 'first');
    today = today.add(const Duration(days: 10));
    await put(cache, 'second');
    cache.close();
    today = today.add(const Duration(days: 5));
    cache = open(room: 250);
    expect(await cache.getTile('first'), isNull);
    expect(await cache.getTile('second'), isNotNull);
    today = today.add(const Duration(hours: 1));
    await put(cache, 'third');
    today = today.add(const Duration(hours: 1));
    await put(cache, 'fourth');
    cache.close();
    cache = open(room: 250);
    expect(await cache.getTile('second'), isNull);
    expect(await cache.getTile('third'), isNotNull);
    expect(await cache.getTile('fourth'), isNotNull);
    cache.close();
  });

  test('a map nobody opens is deleted whole', () async {
    final cache = open();
    await put(cache, _url);
    cache.close();
    final now = DateTime.now();
    await forgetMapOlderThan(file, now.subtract(const Duration(days: 14)));
    expect(file.existsSync(), isTrue);
    await forgetMapOlderThan(file, now.add(const Duration(minutes: 1)));
    expect(file.existsSync(), isFalse);
  });

  test('damage or a lost key starts again, and never stops the map', () async {
    var cache = open();
    await put(cache, _url);
    cache.close();

    vault.key = null;
    cache = open();
    expect(await cache.getTile(_url), isNull);
    await put(cache, _url);
    expect(await cache.getTile(_url), isNotNull);
    cache.close();

    file.writeAsBytesSync(List.filled(9000, 7));
    cache = open();
    expect(await cache.getTile(_url), isNull);
    await put(cache, _url);
    expect(await cache.getTile(_url), isNotNull);
    cache.close();

    vault.broken = true;
    cache = open();
    await put(cache, _url);
    expect(await cache.getTile(_url), isNull);
    cache.close();
    // After closing, late answers are ignored.
    await put(cache, _url);
  });
}

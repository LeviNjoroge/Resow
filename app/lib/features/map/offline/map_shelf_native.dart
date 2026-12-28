import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart'
    show Theme, ThemeReader, TileProviders, VectorTileLayer;
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/theme/palette.dart';
import 'county_file.dart';
import 'map_look.dart';
import 'map_shelf.dart';

MapShelf? makeMapShelf(Uri files) =>
    Platform.isAndroid ? FileMapShelf(files) : null;

/// Keeps each county as one file in the app's own folder. They are the same
/// public map for everyone, so they are not encrypted. Which counties are here
/// is no secret from someone who already holds the unlocked phone.
class FileMapShelf implements MapShelf {
  FileMapShelf(this.files, {this.folder, http.Client? client})
    : _client = client ?? http.Client();

  /// The folder on the server, ending in a slash.
  final Uri files;
  final Future<Directory> Function()? folder;
  final http.Client _client;
  final _tiles = ValueNotifier(CountyTiles(const []));

  Future<Directory> _place() async => folder != null
      ? await folder!()
      : Directory(
          p.join((await getApplicationSupportDirectory()).path, 'maps'),
        );

  Future<File> _file(String id) async =>
      File(p.join((await _place()).path, '$id.pmtiles'));

  void _put(Iterable<CountyFile> counties) =>
      _tiles.value = CountyTiles([...counties]);

  @override
  var opened = false;

  @override
  Future<Map<String, int>> open() async {
    try {
      return await _open();
    } finally {
      opened = true;
    }
  }

  Future<Map<String, int>> _open() async {
    final place = await _place();
    await place.create(recursive: true);
    final found = <CountyFile>[];
    await for (final file in place.list()) {
      if (file is! File || p.extension(file.path) != '.pmtiles') continue;
      try {
        found.add(
          await CountyFile.open(p.basenameWithoutExtension(file.path), file),
        );
      } on Object {
        // Damaged. It can be fetched again.
        await file.delete();
      }
    }
    _put(found);
    return {for (final county in found) county.id: county.length};
  }

  @override
  Future<int?> fetch(
    String id, {
    required void Function(double done) onDone,
    required bool Function() cancelled,
  }) async {
    final list = await _client.get(files.resolve('index.json'));
    if (list.statusCode != 200) throw const HttpException('no list');
    final about = ((jsonDecode(list.body) as Map)['maps'] as Map)[id] as Map;
    final bytes = about['bytes'] as int, sha = about['sha256'] as String;

    // Named after what it will be, so a newer map never joins half an old one.
    final file = await _file(id);
    final part = File('${file.path}.${sha.substring(0, 12)}.part');
    await part.parent.create(recursive: true);
    var have = part.existsSync() ? part.lengthSync() : 0;
    if (have > bytes) {
      part.deleteSync();
      have = 0;
    }
    if (have < bytes) {
      final ask = http.Request('GET', files.resolve('$id.pmtiles'));
      if (have > 0) ask.headers['range'] = 'bytes=$have-';
      final answer = await _client
          .send(ask)
          .timeout(const Duration(seconds: 30));
      if (answer.statusCode != 200 && answer.statusCode != 206) {
        throw HttpException('status ${answer.statusCode}');
      }
      if (answer.statusCode == 200) have = 0;
      final sink = part.openWrite(
        mode: have > 0 ? FileMode.append : FileMode.write,
      );
      try {
        await for (final chunk in answer.stream.timeout(
          const Duration(seconds: 30),
        )) {
          if (cancelled()) break;
          sink.add(chunk);
          have += chunk.length;
          if (have > bytes) break;
          onDone(have / bytes);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }
    }
    if (cancelled()) {
      if (part.existsSync()) part.deleteSync();
      return null;
    }
    if (have < bytes) throw const HttpException('cut short');
    if (await compute(_fingerprint, part.path) != sha) {
      part.deleteSync();
      throw const HttpException('damaged');
    }
    await _take(id);
    await part.rename(file.path);
    final county = await CountyFile.open(id, file);
    _put([..._tiles.value.counties, county]);
    return county.length;
  }

  static Future<String> _fingerprint(String path) async {
    final sink = Sha256().newHashSink();
    await for (final chunk in File(path).openRead()) {
      sink.add(chunk);
    }
    sink.close();
    final bytes = (await sink.hash()).bytes;
    return [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();
  }

  /// Off the map first, then closed.
  Future<void> _take(String id) async {
    final counties = _tiles.value.counties;
    final old = counties.where((c) => c.id == id).toList();
    if (old.isEmpty) return;
    _put(counties.where((c) => c.id != id));
    for (final county in old) {
      await county.close();
    }
  }

  @override
  Future<void> remove(String id) async {
    await _take(id);
    final file = await _file(id);
    if (file.existsSync()) await file.delete();
  }

  @override
  bool covers(LatLng spot, double zoom) => _tiles.value.covers(spot, zoom);

  @override
  Widget draw({required Palette palette, required bool still}) =>
      ValueListenableBuilder(
        valueListenable: _tiles,
        builder: (context, tiles, _) => tiles.counties.isEmpty
            ? const SizedBox.shrink()
            : VectorTileLayer(
                theme: _themes[palette] ??= const ThemeReader().read(
                  mapLook(palette),
                  id: 'resow ${palette.ground.toARGB32()}',
                ),
                tileProviders: TileProviders({'map': tiles}),
                concurrency: 2,
                diskCacheMaximumSizeInBytes: 0,
                tileFadeDuration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 150),
                labelFadeDuration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 150),
              ),
      );

  final _themes = <Palette, Theme>{};

  static bool _isWifi(List<ConnectivityResult> now) =>
      now.contains(ConnectivityResult.wifi) ||
      now.contains(ConnectivityResult.ethernet);

  @override
  Future<bool> hasWifi() async =>
      _isWifi(await Connectivity().checkConnectivity());

  @override
  Stream<bool> get onWifi =>
      Connectivity().onConnectivityChanged.map(_isWifi).distinct();

  @override
  void close() {
    _client.close();
    for (final county in _tiles.value.counties) {
      county.close();
    }
  }
}

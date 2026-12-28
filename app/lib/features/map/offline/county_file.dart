import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart';
import 'package:latlong2/latlong.dart';

/// Reads one county's map from its file, a PMTiles archive.
class CountyFile {
  CountyFile._(this.id, this.length, this._file, this._header, this._pieces);

  final String id;
  final int length;
  final RandomAccessFile _file;
  final PmTilesHeader _header;
  final PmTilesDirectory _pieces;
  Future<void> _turn = Future.value();
  var _closed = false;

  int get deepest => _header.maxZoom;

  static Future<CountyFile> open(String id, File from) async {
    final file = await from.open();
    try {
      Future<Uint8List> read(int start, int length) async {
        await file.setPosition(start);
        final bytes = await file.read(length);
        if (bytes.length < length) throw const PmTilesException('cut short');
        return bytes;
      }

      final header = PmTilesHeader.parse(await read(0, PmTilesHeader.length));
      if (header.internalCompression != PmTilesCompression.gzip ||
          header.tileCompression != PmTilesCompression.gzip) {
        throw const PmTilesException('not gzip');
      }
      Future<PmTilesDirectory> list(int start, int length) async =>
          PmTilesDirectory.decode(
            Uint8List.fromList(gzip.decode(await read(start, length))),
          );

      // A county has a few thousand pieces, so the whole list is kept in
      // memory. The map can then tell at once what is here.
      final all = <PmTilesEntry>[];
      Future<void> gather(PmTilesDirectory from, int depth) async {
        for (final entry in from.entries) {
          if (!entry.isLeaf) {
            all.add(entry);
          } else if (depth < 3) {
            await gather(
              await list(
                header.leafDirectoriesOffset + entry.offset,
                entry.length,
              ),
              depth + 1,
            );
          }
        }
      }

      await gather(
        await list(header.rootDirectoryOffset, header.rootDirectoryLength),
        0,
      );
      final length = await file.length();
      return CountyFile._(id, length, file, header, PmTilesDirectory(all));
    } on Object {
      await file.close();
      rethrow;
    }
  }

  PmTilesEntry? find(int z, int x, int y) => _pieces.find(zxyToTileId(z, x, y));

  Future<Uint8List?> read(PmTilesEntry piece) {
    final job = _turn.then((_) async {
      if (_closed) return null;
      await _file.setPosition(_header.tileDataOffset + piece.offset);
      return _file.read(piece.length);
    });
    _turn = job.then((_) {}, onError: (_) {});
    return job;
  }

  Future<void> close() async {
    _closed = true;
    await _turn;
    await _file.close();
  }
}

/// Several counties as one map. A piece on a border is whole in both files, so
/// it does not matter which one gives it.
class CountyTiles extends VectorTileProvider {
  CountyTiles(this.counties)
    : cacheKey = [for (final c in counties) '${c.id}:${c.length}'].join(',');

  final List<CountyFile> counties;

  @override
  final String cacheKey;
  @override
  int get minimumZoom => 0;
  @override
  int get maximumZoom =>
      counties.fold(0, (deepest, c) => math.max(deepest, c.deepest));

  /// It is on the phone already.
  @override
  bool get cacheBytesToDisk => false;

  @override
  Future<TileResponse> load(
    TileKey tile, {
    CancellationToken? cancellation,
  }) async {
    try {
      for (final county in counties) {
        final piece = county.find(tile.z, tile.x, tile.y);
        if (piece == null) continue;
        if (cancellation?.isCancelled ?? false) break;
        final bytes = await county.read(piece);
        if (bytes != null) return TileResponseData(bytes);
      }
      return cancellation?.isCancelled ?? false
          ? const TileResponseCancelled()
          : const TileResponseNotFound();
    } on Object catch (error) {
      return TileResponseError(error);
    }
  }

  bool covers(LatLng spot, double zoom) {
    if (counties.isEmpty) return false;
    // The map draws pieces twice as wide as OpenStreetMap's pictures.
    final z = (zoom.floor() - 1).clamp(0, maximumZoom);
    final wide = 1 << z;
    final lat = spot.latitudeInRad;
    final x = ((spot.longitude + 180) / 360 * wide).floor();
    final y =
        ((1 - math.log(math.tan(lat) + 1 / math.cos(lat)) / math.pi) / 2 * wide)
            .floor();
    if (x < 0 || x >= wide || y < 0 || y >= wide) return false;
    return counties.any((c) => c.find(z, x, y) != null);
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the map picture comes from. Chosen when the app is built, because no
/// provider has been decided on: see docs/decisions/0007-map.md.
///
///   --dart-define MAP_TILES=https://…/{z}/{x}/{y}{r}.png?key=…
///   --dart-define MAP_CREDIT='© … © OpenStreetMap contributors'
///   --dart-define MAP_TILES_DARK=…   (optional)
class MapSource {
  const MapSource({required this.tiles, required this.credit, this.darkTiles});

  final String tiles;
  final String credit;
  final String? darkTiles;
}

const _tiles = String.fromEnvironment('MAP_TILES');
const _dark = String.fromEnvironment('MAP_TILES_DARK');
const _credit = String.fromEnvironment('MAP_CREDIT');

/// Null without both an address and a credit, and then the map asks nobody for
/// anything. Every provider requires the credit, so tiles never show alone.
final mapSourceProvider = Provider<MapSource?>(
  (ref) => _tiles == '' || _credit == ''
      ? null
      : const MapSource(
          tiles: _tiles,
          credit: _credit,
          darkTiles: _dark == '' ? null : _dark,
        ),
);

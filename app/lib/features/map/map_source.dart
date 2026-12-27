import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the map picture comes from: see docs/decisions/0007-map.md.
///
/// OpenStreetMap's own server, unless the app is built with another one:
///
///   --dart-define MAP_TILES=https://…/{z}/{x}/{y}{r}.png?key=…
///   --dart-define MAP_CREDIT='© … © OpenStreetMap contributors'
///   --dart-define MAP_TILES_DARK=…   (optional)
class MapSource {
  const MapSource({
    required this.tiles,
    required this.credit,
    this.darkTiles,
    this.creditPage,
  });

  static const openStreetMap = MapSource(
    tiles: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    credit: '© OpenStreetMap contributors',
    creditPage: 'https://www.openstreetmap.org/copyright',
  );

  final String tiles;
  final String credit;

  /// Without it, the ordinary map is darkened on the phone.
  final String? darkTiles;

  /// What the credit opens.
  final String? creditPage;
}

const _tiles = String.fromEnvironment('MAP_TILES');
const _dark = String.fromEnvironment('MAP_TILES_DARK');
const _credit = String.fromEnvironment('MAP_CREDIT');

/// Null for another server without a credit, and then the map asks nobody for
/// anything. Every provider requires the credit, so tiles never show alone.
final mapSourceProvider = Provider<MapSource?>(
  (ref) => switch ((_tiles, _credit)) {
    ('', _) => MapSource.openStreetMap,
    (_, '') => null,
    _ => const MapSource(
      tiles: _tiles,
      credit: _credit,
      darkTiles: _dark == '' ? null : _dark,
    ),
  },
);

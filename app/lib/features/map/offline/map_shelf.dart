import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/palette.dart';

/// The piece of the map that holds [spot] when the world is 2^[z] pieces wide.
({int x, int y}) tileAt(LatLng spot, int z) {
  final wide = 1 << z;
  final lat = spot.latitudeInRad;
  final down = (1 - math.log(math.tan(lat) + 1 / math.cos(lat)) / math.pi) / 2;
  return (
    x: ((spot.longitude + 180) / 360 * wide).floor(),
    y: (down * wide).floor(),
  );
}

/// The county maps kept on this phone.
abstract interface class MapShelf {
  /// The maps that are here, with their size.
  Future<Map<String, int>> open();

  /// Fetches one and answers with its size, or null when it was cancelled.
  Future<int?> fetch(
    String id, {
    required void Function(double done) onDone,
    required bool Function() cancelled,
  });

  Future<void> remove(String id);

  /// Whether the kept maps can draw this spot at this zoom.
  bool covers(LatLng spot, double zoom);

  /// Draws them, for the children of a map.
  Widget draw({required Palette palette, required bool still});

  Future<bool> hasWifi();
  Stream<bool> get onWifi;

  void close();
}

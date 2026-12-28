import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/palette.dart';

/// The county maps kept on this phone.
abstract interface class MapShelf {
  /// The maps that are here, with their size.
  Future<Map<String, int>> open();

  /// Whether [open] has answered. Until then nobody knows what is missing.
  bool get opened;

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

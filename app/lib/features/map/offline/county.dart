import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One county whose map can be kept on the phone.
class County {
  County({
    required this.id,
    required this.name,
    required this.megabytes,
    required this.edge,
  });

  factory County.fromJson(Map<String, Object?> json) => County(
    id: json['id']! as String,
    name: json['name']! as String,
    megabytes: json['mb']! as int,
    edge: [
      for (final ring in json['edge']! as List) (ring as List).cast<int>(),
    ],
  );

  final String id;
  final String name;

  /// About how large the download is.
  final int megabytes;

  /// Rings of latitude, longitude, latitude, longitude… in thousandths of a
  /// degree, so good to about 100 metres.
  final List<List<int>> edge;

  bool holds(double latitude, double longitude) {
    final y = latitude * 1000, x = longitude * 1000;
    var inside = false;
    for (final ring in edge) {
      for (var i = 0, j = ring.length - 2; i < ring.length; j = i, i += 2) {
        final (yi, xi, yj, xj) = (ring[i], ring[i + 1], ring[j], ring[j + 1]);
        if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) {
          inside = !inside;
        }
      }
    }
    return inside;
  }
}

/// For the trial, where only some of the maps are on the server.
const _only = String.fromEnvironment('MAP_COUNTIES');

/// Kenya's counties by name. Made by tool/maps/borders.py.
final countiesProvider = FutureProvider<List<County>>((ref) async {
  final file = await rootBundle.load('assets/maps/counties.json');
  final words = utf8.decode(Uint8List.sublistView(file));
  return [
    for (final row in jsonDecode(words) as List)
      if (_only.isEmpty || _only.split(',').contains((row as Map)['id']))
        County.fromJson((row as Map).cast()),
  ];
});

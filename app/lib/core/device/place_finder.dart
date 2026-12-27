import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class Place {
  const Place(this.latitude, this.longitude, {this.metres = 0});

  final double latitude;
  final double longitude;

  /// How far off this may be.
  final double metres;

  /// Good enough to tell one gate from the next street.
  bool get exact => metres <= 50;
}

/// Where the reader is. Never asked for in the background.
abstract interface class PlaceFinder {
  /// Whether the reader already said yes. Asks nothing.
  Future<bool> allowed();

  /// Shows the system's question if it has to. Call it only after our own.
  Future<bool> ask();

  /// Follows the reader while someone listens. Ends with an error when the
  /// place cannot be found.
  Stream<Place> follow();
}

final placeFinderProvider = Provider<PlaceFinder>((ref) => const _Device());

class _Device implements PlaceFinder {
  const _Device();

  static bool _yes(LocationPermission answer) =>
      answer == LocationPermission.whileInUse ||
      answer == LocationPermission.always;

  @override
  Future<bool> allowed() async {
    try {
      return _yes(await Geolocator.checkPermission());
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> ask() async {
    try {
      return _yes(await Geolocator.requestPermission());
    } on Object {
      return false;
    }
  }

  @override
  Stream<Place> follow() => Geolocator.getPositionStream(
    locationSettings: defaultTargetPlatform == TargetPlatform.android && !kIsWeb
        ? AndroidSettings(
            distanceFilter: 5,
            intervalDuration: const Duration(seconds: 5),
          )
        : const LocationSettings(distanceFilter: 5),
  ).map((p) => Place(p.latitude, p.longitude, metres: p.accuracy));
}

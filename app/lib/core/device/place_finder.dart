import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class Place {
  const Place(
    this.latitude,
    this.longitude, {
    this.metres = 0,
    this.sure = true,
  });

  final double latitude;
  final double longitude;

  /// How far off this may be.
  final double metres;

  /// False for a quick first answer, which a better one follows.
  final bool sure;

  /// Good enough to tell one gate from the next street.
  bool get exact => sure && metres <= 50;
}

/// Where the reader is. Never asked for in the background.
abstract interface class PlaceFinder {
  /// Whether the reader already said yes. Asks nothing.
  Future<bool> allowed();

  /// Shows the system's question if it has to. Call it only after our own.
  Future<bool> ask();

  /// Follows the reader while someone listens. Starts with a recent place when
  /// the device has one, because an exact one can take many seconds. Ends with
  /// an error when the place cannot be found.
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
    // A browser asks when it is first followed. Its answer would only come with
    // a whole position, which would then be looked for a second time.
    if (kIsWeb) return true;
    try {
      return _yes(await Geolocator.requestPermission());
    } on Object {
      return false;
    }
  }

  /// How old a first answer may be.
  static const _recent = Duration(minutes: 10);

  static Place _place(Position p, {bool sure = true}) =>
      Place(p.latitude, p.longitude, metres: p.accuracy, sure: sure);

  Future<Place?> _quick() async {
    try {
      if (!await allowed()) return null;
      if (kIsWeb) {
        final place = await Geolocator.getCurrentPosition(
          locationSettings: WebSettings(
            accuracy: LocationAccuracy.low,
            maximumAge: _recent,
          ),
        );
        return _place(place, sure: false);
      }
      final place = await Geolocator.getLastKnownPosition();
      if (place == null) return null;
      final age = DateTime.now().difference(place.timestamp);
      return age > _recent ? null : _place(place, sure: false);
    } on Object {
      return null;
    }
  }

  @override
  Stream<Place> follow() {
    StreamSubscription<Position>? exact;
    var waiting = true;
    late final StreamController<Place> places;
    places = StreamController(
      onListen: () {
        exact = Geolocator.getPositionStream(locationSettings: _settings)
            .listen(
              (p) {
                waiting = false;
                places.add(_place(p));
              },
              onError: (Object error) {
                waiting = false;
                places.addError(error);
              },
              onDone: () {
                waiting = false;
                unawaited(places.close());
              },
            );
        unawaited(
          _quick().then((place) {
            if (waiting && place != null) places.add(place);
          }),
        );
      },
      onCancel: () {
        waiting = false;
        return exact?.cancel();
      },
    );
    return places.stream;
  }

  static LocationSettings get _settings => switch (defaultTargetPlatform) {
    _ when kIsWeb => WebSettings(
      distanceFilter: 5,
      maximumAge: const Duration(seconds: 10),
    ),
    TargetPlatform.android => AndroidSettings(
      distanceFilter: 5,
      intervalDuration: const Duration(seconds: 2),
    ),
    _ => const LocationSettings(distanceFilter: 5),
  };
}

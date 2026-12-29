// The real app with the real records, plus invented people the first time it
// opens, so that every screen has something to show. Never shipped.
//
//   flutter build apk -t dev/trial.dart -P trial=true
//   flutter build web -t dev/trial.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:latlong2/latlong.dart';
import 'package:resow/core/data/database/open_native.dart'
    if (dart.library.js_interop) 'package:resow/core/data/database/open_web.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/open_records.dart';
import 'package:resow/core/theme/palette.dart';
import 'package:resow/features/map/offline/map_shelf.dart';
import 'package:resow/features/map/offline/offline_maps.dart';
import 'package:resow/start.dart';

import 'sample_people.dart';

Future<LocalRecords> _open() async {
  DateTime? sampleTime;
  final db = await openDatabase();
  final records = DriftRecords(
    db,
    now: () => sampleTime ?? DateTime.now(),
    timeZone: phoneTimeZone,
  );
  final lifecycle = AppLifecycleListener(onResume: records.checkDay);
  records.onClose(lifecycle.dispose);
  if ((await records.watchPeople().first).isEmpty) {
    await addSamplePeople(
      records,
      db,
      now: DateTime.now(),
      setClock: (time) => sampleTime = time,
    );
    sampleTime = null;
  }
  return records;
}

/// Lets a browser show the questions and pages about offline maps, which only
/// Android has, to film them. It downloads nothing and draws nothing.
class _FilmShelf implements MapShelf {
  final _kept = <String, int>{};

  @override
  Future<Map<String, int>> open() async => {..._kept};

  @override
  Future<int?> fetch(
    String id, {
    required void Function(double done) onDone,
    required bool Function() cancelled,
  }) async {
    for (var i = 1; i <= 20; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 90));
      if (cancelled()) return null;
      onDone(i / 20);
    }
    return _kept[id] = 19000000;
  }

  @override
  Future<void> remove(String id) async => _kept.remove(id);
  @override
  bool covers(LatLng spot, double zoom) => false;
  @override
  Widget draw({required Palette palette, required bool still}) =>
      const SizedBox.shrink();
  @override
  Future<bool> hasWifi() async => false;
  @override
  Stream<bool> get onWifi => const Stream.empty();
  @override
  void close() {}
}

void main() => startResow(
  _open,
  instead: [if (kIsWeb) mapShelfProvider.overrideWith((ref) => _FilmShelf())],
);

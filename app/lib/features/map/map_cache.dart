import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'map_cache_native.dart'
    if (dart.library.js_interop) 'map_cache_web.dart';

/// Recently viewed parts of the map. OpenStreetMap asks apps to keep them for
/// a week and not to fetch them again each time.
final mapCacheProvider = Provider<MapCachingProvider>((ref) {
  final cache = makeMapCache();
  ref.onDispose(cache.close);
  return cache;
});

/// For how long a part of the map is kept after it was fetched.
const mapKept = Duration(days: 14);

/// The most that is kept, in bytes of pictures.
const mapRoom = 40 * 1024 * 1024;

abstract interface class MapCache implements MapCachingProvider {
  void close();
}

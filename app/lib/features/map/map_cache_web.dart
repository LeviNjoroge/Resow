import 'package:flutter_map/flutter_map.dart';

import 'map_cache.dart';

/// The browser already keeps pictures for as long as the server says.
MapCache makeMapCache() => const _BrowserCache();

Future<void> forgetOldMap() async {}

class _BrowserCache with DisabledMapCachingProvider implements MapCache {
  const _BrowserCache();

  @override
  void close() {}
}

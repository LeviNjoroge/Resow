import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/drift_records.dart';
import '../../records.dart';
import 'map_shelf.dart';
import 'map_shelf_native.dart'
    if (dart.library.js_interop) 'map_shelf_web.dart';

/// Where the county maps are fetched from: see docs/decisions/0007-map.md.
const _files = String.fromEnvironment(
  'MAP_FILES',
  defaultValue:
      'https://github.com/LeviNjoroge/Resow/releases/download/maps-1/',
);

/// Null where maps cannot be kept, as in a browser. Nothing about them then
/// shows.
final mapShelfProvider = Provider<MapShelf?>((ref) {
  final shelf = makeMapShelf(Uri.parse(_files));
  if (shelf != null) ref.onDispose(shelf.close);
  return shelf;
});

/// Goes on with what waits for Wi-Fi, whatever screen shows. Without anything
/// waiting it opens no map when Resow starts.
final waitingMapsProvider = FutureProvider<void>((ref) async {
  if (ref.watch(mapShelfProvider) == null) return;
  final records = await ref.watch(localRecordsProvider.future);
  if (await records.readSetting(_waitingKey) case final ids?
      when ids.isNotEmpty) {
    ref.listen(offlineMapsProvider, (_, _) {});
  }
});

enum MapState { none, waiting, coming, kept }

/// One county's map as the reader sees it.
class KeptMap {
  const KeptMap(this.state, {this.done, this.bytes});

  final MapState state;

  /// From 0 to 1 while it is coming.
  final double? done;
  final int? bytes;
}

/// Counties that were asked for and wait for Wi-Fi.
const _waitingKey = 'maps.waiting';

/// Set once the reader said not to ask again.
const _neverKey = 'maps.never';

/// The day of the last "Not now".
const _laterKey = 'maps.later';

final offlineMapsProvider = NotifierProvider<OfflineMaps, Map<String, KeptMap>>(
  OfflineMaps.new,
);

class OfflineMaps extends Notifier<Map<String, KeptMap>> {
  MapShelf? get _shelf => ref.read(mapShelfProvider);
  Future<void> _turn = Future.value();
  final _cancelled = <String>{};

  /// Answers once it is known which maps are here.
  Future<void> get ready => _ready;
  Future<void> _ready = Future.value();

  @override
  Map<String, KeptMap> build() {
    final shelf = ref.watch(mapShelfProvider);
    if (shelf == null) return const {};
    final wifi = shelf.onWifi.listen((on) {
      if (on) unawaited(_fetchWaiting());
    });
    ref.onDispose(wifi.cancel);
    _ready = _start(shelf);
    return const {};
  }

  Future<DriftRecords> get _records => ref.read(localRecordsProvider.future);

  Future<void> _start(MapShelf shelf) async {
    try {
      final kept = await shelf.open();
      final waiting = await _waiting();
      if (!ref.mounted) return;
      state = {
        for (final id in waiting) id: const KeptMap(MapState.waiting),
        ...state,
        for (final MapEntry(key: id, value: bytes) in kept.entries)
          id: KeptMap(MapState.kept, bytes: bytes),
      };
      if (waiting.isNotEmpty && await shelf.hasWifi()) {
        unawaited(_fetchWaiting());
      }
    } on Object {
      // The map then needs internet, as before.
      if (ref.mounted) state = {...state};
    }
  }

  Future<Set<String>> _waiting() async => {
    ...?(await (await _records).readSetting(_waitingKey))
        ?.split(',')
        .where((id) => id.isNotEmpty),
  };

  Future<void> _saveWaiting(Set<String> ids) async =>
      (await _records).saveSetting(_waitingKey, ids.join(','));

  void _show(String id, KeptMap? map) {
    if (!ref.mounted) return;
    state = {
      for (final MapEntry(:key, :value) in state.entries)
        if (key != id) key: value,
      id: ?map,
    };
  }

  Future<void> _fetchWaiting() async {
    for (final MapEntry(key: id, value: map) in {...state}.entries) {
      if (map.state == MapState.waiting) await download(id);
    }
  }

  /// Fetches it on the next Wi-Fi while the app is open.
  Future<void> waitForWifi(String id) async {
    await _saveWaiting({...await _waiting(), id});
    _show(id, const KeptMap(MapState.waiting));
    if (await _shelf?.hasWifi() ?? false) unawaited(download(id));
  }

  /// One at a time. False when it did not arrive; what came is kept, and the
  /// next try goes on from there.
  Future<bool> download(String id) {
    final before = state[id]?.state;
    if (before == MapState.coming || before == MapState.kept) {
      return Future.value(true);
    }
    _cancelled.remove(id);
    _show(id, const KeptMap(MapState.coming, done: 0));
    final job = _turn.then((_) => _download(id, before));
    _turn = job.then((_) {});
    return job;
  }

  Future<bool> _download(String id, MapState? before) async {
    final shelf = _shelf;
    if (shelf == null) return false;
    try {
      var shown = 0.0;
      final bytes = await shelf.fetch(
        id,
        onDone: (done) {
          if (done - shown < 0.01) return;
          shown = done;
          if (!_cancelled.contains(id)) {
            _show(id, KeptMap(MapState.coming, done: done));
          }
        },
        cancelled: () => _cancelled.contains(id) || !ref.mounted,
      );
      if (bytes == null) {
        _show(id, null);
      } else {
        _show(id, KeptMap(MapState.kept, bytes: bytes));
      }
      await _saveWaiting((await _waiting())..remove(id));
      return true;
    } on Object {
      _show(
        id,
        before == MapState.waiting ? const KeptMap(MapState.waiting) : null,
      );
      return false;
    }
  }

  /// Stops it, stops waiting for it, or deletes it.
  Future<void> remove(String id) async {
    if (state[id]?.state == MapState.coming) {
      _cancelled.add(id);
      return _show(id, null);
    }
    await _saveWaiting((await _waiting())..remove(id));
    await _shelf?.remove(id);
    _show(id, null);
  }

  /// Once a day at most, and never again after [neverAsk].
  Future<bool> mayAsk() async {
    if (_shelf == null) return false;
    final records = await _records;
    return await records.readSetting(_neverKey) == null &&
        await records.readSetting(_laterKey) != _today;
  }

  Future<void> askLater() async =>
      (await _records).saveSetting(_laterKey, _today);

  Future<void> neverAsk() async =>
      (await _records).saveSetting(_neverKey, 'yes');

  String get _today =>
      ref.read(clockProvider)().toIso8601String().substring(0, 10);
}

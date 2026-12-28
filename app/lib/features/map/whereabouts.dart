import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/device/place_finder.dart';
import '../records.dart';
import 'map_sheets.dart';

/// How long to wait for a first position before offering to place by hand.
const patience = Duration(seconds: 10);

final whereaboutsProvider = Provider<Whereabouts>((ref) {
  final where = Whereabouts(ref.read(placeFinderProvider));
  ref.onDispose(where.dispose);
  return where;
});

/// Where the reader is, shared by the pages that need it, so that one page can
/// hand the position over to the next without a new search. Followed only while
/// a page holds it and the app is in front.
class Whereabouts extends ChangeNotifier {
  Whereabouts(this._finder) {
    _lifecycle = AppLifecycleListener(
      onShow: () => _wake(true),
      onHide: () => _wake(false),
    );
  }

  final PlaceFinder _finder;
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<Place>? _following;
  var _holders = 0;
  var _awake = true;
  var _saidYes = false;
  var _gone = false;

  /// The present place. Null while nobody follows it, because an old place
  /// would look like the present one.
  Place? get here => _here;
  Place? _here;

  /// The last place known since the app opened. Only for where a map starts.
  /// Never stored.
  Place? get last => _last;
  Place? _last;

  /// Asked for and not found.
  bool get lost => _lost;
  var _lost = false;

  /// Follows from now on if the reader already allowed it. Asks nothing.
  void hold() {
    _holders++;
    unawaited(_sync());
  }

  void release() {
    _holders--;
    // The next page takes hold in the same turn, and then nothing stops.
    scheduleMicrotask(() => unawaited(_sync()));
  }

  Future<bool> allowed() async => _saidYes || await _finder.allowed();

  /// Shows the system's question if it has to. Call it after our own.
  Future<void> begin() async {
    _saidYes = await _finder.ask();
    if (_gone) return;
    _lost = !_saidYes;
    notifyListeners();
    await _sync();
  }

  void _wake(bool awake) {
    _awake = awake;
    unawaited(_sync());
  }

  bool get _may => !_gone && _awake && _holders > 0;

  Future<void> _sync() async {
    if (!_may) {
      if (_following == null) return;
      unawaited(_following?.cancel());
      _following = null;
      _here = null;
      return;
    }
    if (_following != null || !await allowed()) return;
    if (!_may || _following != null) return;
    _lost = false;
    _following = _finder.follow().listen(
      (place) {
        _here = _last = place;
        _lost = false;
        notifyListeners();
      },
      onError: (_) => _stopped(),
      onDone: _stopped,
    );
  }

  void _stopped() {
    unawaited(_following?.cancel());
    _following = null;
    _here = null;
    _saidYes = false;
    _lost = true;
    if (!_gone) notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    _lifecycle.dispose();
    unawaited(_following?.cancel());
    super.dispose();
  }
}

/// What the reader answered to our own question, on this phone only.
const placeAnswer = 'place.answer';

/// Finds the reader, asking in our own words the first time only. Without
/// [again] someone who said "Not now" is left alone.
Future<void> findReader(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  bool again = false,
}) async {
  final where = ref.read(whereaboutsProvider);
  if (await where.allowed()) return again ? where.begin() : null;
  final records = await ref.read(localRecordsProvider.future);
  final answer = await records.readSetting(placeAnswer);
  if (answer == 'no' && !again) return;
  if (answer != 'yes') {
    if (!context.mounted) return;
    final yes = await askForPlace(context, title: title);
    // Not worth a message: we would only ask once more.
    unawaited(
      records
          .saveSetting(placeAnswer, yes ? 'yes' : 'no')
          .then<void>((_) {}, onError: (_) {}),
    );
    if (!yes) return;
  }
  await where.begin();
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/device/place_finder.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import 'map_frame.dart';
import 'map_pin.dart';
import 'whereabouts.dart';

typedef Pin = ({double latitude, double longitude});

/// Opens the map where the reader is and answers with the spot in its middle.
/// Null when closed. [from] is a pin to correct.
Future<Pin?> choosePlace(BuildContext context, {Pin? from}) =>
    Navigator.of(context)
        .push(risingRoute<Pin>(context, (_) => PlacePage(from: from)));

/// Close enough to tell one gate from the next.
const _gate = 18.0;

class PlacePage extends ConsumerStatefulWidget {
  const PlacePage({super.key, this.from});

  final Pin? from;

  @override
  ConsumerState<PlacePage> createState() => _PlacePageState();
}

class _PlacePageState extends ConsumerState<PlacePage> {
  final _map = MapController();
  late final Whereabouts _where = ref.read(whereaboutsProvider);
  Timer? _patience;
  var _ready = false;
  var _late = false;

  /// The spot is the reader's own choice, so the map no longer follows them.
  late var _moved = widget.from != null;

  @override
  void initState() {
    super.initState();
    _where
      ..addListener(_changed)
      ..hold();
    if (!_moved) {
      ref.listenManual(
        pinsProvider,
        (_, _) => _amongPins(),
        fireImmediately: true,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) => _find());
    }
  }

  @override
  void dispose() {
    _patience?.cancel();
    _where
      ..removeListener(_changed)
      ..release();
    _map.dispose();
    super.dispose();
  }

  Future<void> _find({bool again = false}) async {
    if (!mounted) return;
    await findReader(context, ref, title: 'Add location', again: again);
    if (!mounted) return;
    _patience?.cancel();
    // Without permission there is nothing to wait for.
    final may = await _where.allowed();
    if (!mounted) return;
    setState(() => _late = !may);
    if (may) _patience = Timer(patience, () => setState(() => _late = true));
  }

  void _toMe() {
    setState(() => _moved = false);
    if (_where.here == null) {
      unawaited(_find(again: true));
    } else {
      _follow();
    }
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    _follow();
  }

  void _follow() {
    if (!_ready || _moved) return;
    if (_where.here case final here?) _map.move(_at(here), _gate);
  }

  /// Without a position, start among the pins there are, not over an ocean.
  void _amongPins() {
    if (!mounted || !_ready || _moved) return;
    if (_where.here != null || _where.last != null) return;
    if (ref.read(pinsProvider).value?.lastOrNull?.pin case final pin?) {
      _map.move(LatLng(pin.latitude, pin.longitude), 15);
    }
  }

  static LatLng _at(Place place) => LatLng(place.latitude, place.longitude);

  void _choose() {
    final middle = _map.camera.center;
    Navigator.of(context).pop((
      latitude: middle.latitude,
      // The world repeats when it is dragged far to one side.
      longitude: (middle.longitude + 180) % 360 - 180,
    ));
  }

  /// Never a pin on a place nobody chose, nor on a rough first answer that the
  /// exact one is about to correct.
  bool _canChoose(Place? here) =>
      _moved ||
      here != null && (here.sure || here.metres <= 50 || _late || _where.lost);

  String _words(Place? here) => switch (here) {
    _ when _moved => 'Move the map until the pin is right.',
    Place(sure: true, exact: true) => 'You are here.',
    Place(sure: true, :final metres) =>
      'Within about ${metres.round()} metres. Move the map if needed.',
    _ when _late || _where.lost =>
      'Can’t find where you are. Move the map to the spot.',
    _ => 'Finding where you are…',
  };

  @override
  Widget build(BuildContext context) {
    final here = _where.here;
    final known = here ?? _where.last;
    final palette = Look.of(context).palette;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Semantics(
                    header: true,
                    headingLevel: 1,
                    label: 'Add location',
                    child: MapFrame(
                      controller: _map,
                      center: switch (widget.from) {
                        final pin? => LatLng(pin.latitude, pin.longitude),
                        null when known != null => _at(known),
                        null => const LatLng(0, 20),
                      },
                      zoom: known != null || widget.from != null ? _gate : 2,
                      onReady: () {
                        _ready = true;
                        _follow();
                        _amongPins();
                      },
                      onDragged: () {
                        if (!_moved) setState(() => _moved = true);
                      },
                      markers: [
                        if (here != null && here.sure)
                          Marker(
                            point: _at(here),
                            width: 20,
                            height: 20,
                            child: const HereDot(),
                          ),
                      ],
                    ),
                  ),
                ),
                const Positioned.fill(
                  child: IgnorePointer(child: Center(child: HandPin())),
                ),
                Positioned(
                  left: Space.s16,
                  right: Space.s16,
                  top: Space.s16,
                  child: SafeArea(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        MapTool(
                          Glyph.x,
                          name: 'Close',
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        MapTool(
                          Glyph.locate,
                          name: 'Go to where I am',
                          onTap: _toMe,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Large text may need more than half. The map keeps the rest.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.heightOf(context) * 0.5,
            ),
            child: ColoredBox(
              color: palette.surface,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Space.s20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: RsText(_words(here), tone: Tone.soft),
                    ),
                    const SizedBox(height: Space.s12),
                    RsButton(
                      'Add location',
                      wide: true,
                      onTap: _canChoose(here) ? _choose : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

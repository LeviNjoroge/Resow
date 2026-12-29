import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show Client;
import 'package:http/retry.dart';
import 'package:latlong2/latlong.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/plans.dart';
import '../../core/device/outside.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_icon.dart';
import '../../core/widgets/rs_inline_link.dart';
import '../../core/widgets/rs_tap.dart';
import '../records.dart';
import 'map_cache.dart';
import 'map_source.dart';
import 'offline/map_shelf.dart';
import 'offline/offline_maps.dart';
import 'tile_client.dart';

final pinsProvider = StreamProvider.autoDispose<List<PinnedPerson>>((
  ref,
) async* {
  final records = await ref.watch(localRecordsProvider.future);
  yield* records.watchPins();
});

/// The map picture with its credit, for every page that shows a map.
class MapFrame extends ConsumerStatefulWidget {
  const MapFrame({
    super.key,
    required this.controller,
    required this.center,
    required this.zoom,
    this.fit,
    this.onTap,
    this.onReady,
    this.onDragged,
    required this.markers,
  });

  final MapController controller;
  final LatLng center;
  final double zoom;
  final CameraFit? fit;
  final VoidCallback? onTap;
  final VoidCallback? onReady;

  /// The reader moved the map, not the app.
  final VoidCallback? onDragged;
  final List<Marker> markers;

  @override
  ConsumerState<MapFrame> createState() => _MapFrameState();
}

class _MapFrameState extends ConsumerState<MapFrame> {
  var _tilesFail = false;

  void _tilesWork(bool work) {
    if (mounted && _tilesFail == work) setState(() => _tilesFail = !work);
  }

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    final source = ref.watch(mapSourceProvider);
    final dark = palette.ground.computeLuminance() < 0.5;
    final still = MediaQuery.disableAnimationsOf(context);
    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: widget.controller,
            options: MapOptions(
              initialCenter: widget.center,
              initialZoom: widget.zoom,
              initialCameraFit: widget.fit,
              minZoom: 2,
              maxZoom: 19,
              backgroundColor: palette.ground,
              backgroundGridOptions: null,
              interactionOptions: InteractionOptions(
                flags:
                    InteractiveFlag.all &
                    ~InteractiveFlag.rotate &
                    (still ? ~InteractiveFlag.flingAnimation : -1),
              ),
              onMapReady: widget.onReady,
              onTap: (_, _) => widget.onTap?.call(),
              onPositionChanged: (_, byHand) {
                if (byHand) widget.onDragged?.call();
              },
            ),
            children: [
              if (source != null)
                _Picture(source, dark: dark, onWork: _tilesWork),
              MarkerLayer(markers: widget.markers),
            ],
          ),
        ),
        Positioned(
          left: Space.s16,
          right: Space.s16,
          bottom: 10,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _Credit(source, fail: _tilesFail),
          ),
        ),
      ],
    );
  }
}

/// OpenStreetMap as it is. Only while it does not answer, the county maps on
/// this phone take its place, where there are any.
class _Picture extends ConsumerStatefulWidget {
  const _Picture(this.source, {required this.dark, required this.onWork});

  final MapSource source;
  final bool dark;

  /// Whether the reader has a map to look at.
  final ValueChanged<bool> onWork;

  @override
  ConsumerState<_Picture> createState() => _PictureState();
}

class _PictureState extends ConsumerState<_Picture> {
  /// OpenStreetMap did not answer, and there is a map here to use instead.
  var _away = false;

  /// The last picture did not come, whether or not there is a map to use.
  var _failing = false;

  /// Counts the returns, so that the pictures that failed are fetched again.
  var _returns = 0;
  Timer? _again;
  Client? _asking;
  late MapCamera _camera;

  static const _pause = Duration(seconds: 15);

  @override
  void dispose() {
    _again?.cancel();
    _asking?.close();
    super.dispose();
  }

  bool _covers(LatLng spot) =>
      ref.read(mapShelfProvider)?.covers(spot, _camera.zoom) ?? false;

  bool get _coversAll {
    if (_camera.size == MapCamera.kImpossibleSize) return false;
    final seen = _camera.visibleBounds;
    return [
      for (final up in const [0.0, 0.5, 1.0])
        for (final along in const [0.0, 0.5, 1.0])
          LatLng(
            seen.south + (seen.north - seen.south) * up,
            seen.west + (seen.east - seen.west) * along,
          ),
    ].every(_covers);
  }

  void _work(bool work) {
    if (!mounted) return;
    _failing = !work;
    if (!work && _covers(_camera.center)) return _leave();
    // On a weak connection some pictures come and some do not. The map would
    // flicker between the two, so only [_ask] ends it.
    if (!work || !_away) widget.onWork(work);
  }

  void _leave() {
    if (_away || !mounted) return;
    setState(() => _away = true);
    _again = Timer.periodic(_pause, (_) => unawaited(_ask()));
  }

  /// Asks for the one picture in the middle, to learn whether the rest would
  /// come.
  Future<void> _ask() async {
    if (_asking != null || !TickerMode.valuesOf(context).enabled) return;
    final client = _asking = ref.read(tileInternetProvider)();
    var back = false;
    try {
      final z = _camera.zoom.round().clamp(0, 19);
      final (:x, :y) = tileAt(_camera.center, z);
      final address = widget.source.tiles
          .replaceAll('{z}', '$z')
          .replaceAll('{x}', '$x')
          .replaceAll('{y}', '$y')
          .replaceAll('{r}', '');
      final answer = await client
          .get(Uri.parse(address), headers: _whoAsks)
          .timeout(tilePatience);
      back = answer.statusCode == 200;
    } on Object {
      // Still away.
    } finally {
      client.close();
      _asking = null;
    }
    if (!back || !mounted) return;
    _again?.cancel();
    setState(() {
      _away = _failing = false;
      _returns++;
    });
    widget.onWork(true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    final shelf = ref.watch(mapShelfProvider);
    // Looks again when a map arrives or goes.
    if (shelf != null) ref.watch(offlineMapsProvider);
    _camera = MapCamera.of(context);
    // The maps here may open, or come into view, after the pictures failed.
    if (_failing && !_away && _covers(_camera.center)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _leave());
    }
    final whole = _away && _coversAll;
    if (whole) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onWork(true);
      });
    }
    return Stack(
      children: [
        if (!whole)
          _Darkened(
            key: ValueKey(_returns),
            palette: widget.dark && widget.source.darkTiles == null
                ? palette
                : null,
            child: _Online(
              widget.source,
              dark: widget.dark,
              onWork: _work,
              onSlow: () {
                _failing = true;
                if (_covers(_camera.center)) _leave();
              },
            ),
          ),
        if (_away && shelf != null)
          shelf.draw(
            palette: palette,
            still: MediaQuery.disableAnimationsOf(context),
          ),
      ],
    );
  }
}

/// OpenStreetMap blocks apps that do not say who they are. A browser sets this
/// itself.
const _whoAsks = {
  if (!kIsWeb)
    'User-Agent': 'Resow (tech.lensor.resow; +https://resow.lensor.tech)',
};

/// OpenStreetMap's own pictures, fetched as they are looked at.
class _Online extends ConsumerStatefulWidget {
  const _Online(
    this.source, {
    required this.dark,
    required this.onWork,
    required this.onSlow,
  });

  final MapSource source;
  final bool dark;
  final ValueChanged<bool> onWork;
  final VoidCallback onSlow;

  @override
  ConsumerState<_Online> createState() => _OnlineState();
}

class _OnlineState extends ConsumerState<_Online> {
  // An answer may come after the pictures were no longer needed.
  late final _client = TileClient(
    (work) {
      if (mounted) widget.onWork(work);
    },
    onSlow: () {
      if (mounted) widget.onSlow();
    },
    inner: RetryClient(ref.read(tileInternetProvider)(), retries: 1),
  );
  late final _tiles = NetworkTileProvider(
    httpClient: _client,
    silenceExceptions: true,
    cachingProvider: ref.read(mapCacheProvider),
    headers: {..._whoAsks},
  );

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    return TileLayer(
      urlTemplate: widget.dark
          ? source.darkTiles ?? source.tiles
          : source.tiles,
      // Without {r} this would fetch four times as many.
      retinaMode:
          source.tiles.contains('{r}') && RetinaMode.isHighDensity(context),
      userAgentPackageName: 'tech.lensor.resow',
      tileProvider: _tiles,
      tileDisplay: MediaQuery.disableAnimationsOf(context)
          ? const TileDisplay.instantaneous()
          : const TileDisplay.fadeIn(),
    );
  }
}

/// Small words over the map, on the ground colour so they can always be read.
class _Credit extends ConsumerWidget {
  const _Credit(this.source, {required this.fail});

  final MapSource? source;
  final bool fail;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DecoratedBox(
    decoration: BoxDecoration(
      color: Look.of(context).palette.ground.withValues(alpha: 0.86),
      borderRadius: const BorderRadius.all(Radius.circular(6)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.s4),
      child: Wrap(
        spacing: Space.s4,
        children: [
          if (source == null || fail)
            RsText(
              source == null
                  ? 'The map picture is not set up yet'
                  : 'The map picture needs internet.',
              role: TextRole.small,
              tone: Tone.soft,
            ),
          if (source case MapSource(:final credit, creditPage: final page?))
            RsInlineLink(
              credit,
              role: TextRole.small,
              onTap: () =>
                  unawaited(ref.read(openOutsideProvider)(Uri.parse(page))),
            )
          else if (source case MapSource(:final credit))
            RsText(credit, role: TextRole.small, tone: Tone.soft),
        ],
      ),
    ),
  );
}

/// Turns a light map into a dark one: white becomes the ground colour, black
/// comes near the ink. The pins above keep their colours.
class _Darkened extends StatelessWidget {
  const _Darkened({super.key, required this.palette, required this.child});

  /// Null leaves the map as it is.
  final Palette? palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = this.palette;
    if (palette == null) return child;
    List<double> row(double ground, double ink) {
      final reach = (ink - ground) * 0.8;
      return [
        for (final share in const [0.2126, 0.7152, 0.0722]) -share * reach,
        0,
        (ground + reach) * 255,
      ];
    }

    final Palette(:ground, :ink) = palette;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix([
        ...row(ground.r, ink.r),
        ...row(ground.g, ink.g),
        ...row(ground.b, ink.b),
        ...const [0, 0, 0, 1, 0],
      ]),
      child: child,
    );
  }
}

class MapTool extends StatelessWidget {
  const MapTool(
    this.glyph, {
    super.key,
    required this.name,
    required this.onTap,
    this.tone = Tone.ink,
  });

  final Glyph glyph;
  final String name;
  final Tone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    return RsTap(
      onTap: onTap,
      label: name,
      radius: 999,
      align: Alignment.center,
      child: Container(
        width: Space.s48,
        height: Space.s48,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: palette.surface,
          shape: CircleBorder(
            side: BorderSide(
              color: palette.line,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          ),
        ),
        child: RsIcon(glyph, tone: tone),
      ),
    );
  }
}

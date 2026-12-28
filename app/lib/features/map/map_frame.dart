import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final shelf = ref.watch(mapShelfProvider);
    final kept = shelf == null ? null : ref.watch(offlineMapsProvider);
    final online = source == null
        ? null
        : _Darkened(
            palette: dark && source.darkTiles == null ? palette : null,
            child: _Online(source, dark: dark, onWork: _tilesWork),
          );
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
              if (shelf == null)
                ?online
              else ...[
                _WhereNeeded(shelf, kept, child: online),
                shelf.draw(palette: palette, still: still),
              ],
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

/// OpenStreetMap's own pictures, fetched as they are looked at.
class _Online extends ConsumerStatefulWidget {
  const _Online(this.source, {required this.dark, required this.onWork});

  final MapSource source;
  final bool dark;
  final ValueChanged<bool> onWork;

  @override
  ConsumerState<_Online> createState() => _OnlineState();
}

class _OnlineState extends ConsumerState<_Online> {
  late final _client = TileClient((work) {
    // An answer may come after the picture was no longer needed.
    if (mounted) widget.onWork(work);
  });
  late final _tiles = NetworkTileProvider(
    httpClient: _client,
    silenceExceptions: true,
    cachingProvider: ref.read(mapCacheProvider),
    // OpenStreetMap blocks apps that do not say who they are. A browser sets
    // this itself.
    headers: {
      if (!kIsWeb)
        'User-Agent': 'Resow (tech.lensor.resow; +https://resow.lensor.tech)',
    },
  );

  @override
  void dispose() {
    _client.close();
    // Whether the internet works no longer matters to the picture.
    final onWork = widget.onWork;
    WidgetsBinding.instance.addPostFrameCallback((_) => onWork(true));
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

/// Asks the internet for a picture only where the kept maps leave a gap.
class _WhereNeeded extends StatelessWidget {
  const _WhereNeeded(this.shelf, this.kept, {required this.child});

  final MapShelf shelf;

  /// Only so that this looks again when a map arrives or goes.
  final Object? kept;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    if (!shelf.opened || camera.size == MapCamera.kImpossibleSize) {
      return const SizedBox.shrink();
    }
    final seen = camera.visibleBounds;
    final whole = [
      for (final up in const [0.0, 0.5, 1.0])
        for (final along in const [0.0, 0.5, 1.0])
          LatLng(
            seen.south + (seen.north - seen.south) * up,
            seen.west + (seen.east - seen.west) * along,
          ),
    ].every((spot) => shelf.covers(spot, camera.zoom));
    return whole ? const SizedBox.shrink() : child ?? const SizedBox.shrink();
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
  const _Darkened({required this.palette, required this.child});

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

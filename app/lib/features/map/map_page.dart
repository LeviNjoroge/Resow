import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/data/plans.dart';
import '../../core/device/outside.dart';
import '../../core/device/place_finder.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_icon.dart';
import '../../core/widgets/rs_inline_link.dart';
import '../../core/widgets/rs_tap.dart';
import '../../core/widgets/rs_toast.dart';
import '../records.dart';
import '../records_problem.dart';
import '../when.dart';
import 'map_cache.dart';
import 'map_pin.dart';
import 'map_sheets.dart';
import 'map_source.dart';
import 'tile_client.dart';

final _pinsProvider = StreamProvider.autoDispose<List<PinnedPerson>>((
  ref,
) async* {
  final records = await ref.watch(localRecordsProvider.future);
  yield* records.watchPins();
});

/// Close enough to tell houses apart.
const _near = 17.0;

/// How long to wait for a first position before offering to place by hand.
const _patience = Duration(seconds: 15);

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  final _map = MapController();
  late final _client = TileClient(_tilesWork);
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
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<Place>? _following;
  Completer<Place?>? _first;
  Place? _here;

  /// The map is in front of the reader, not behind a tab, a page or the lock.
  var _visible = false;
  var _awake = true;
  var _byHand = false;
  var _busy = false;
  var _tilesFail = false;

  /// Null until someone is tapped: then the next visit of today is shown.
  String? _chosen;
  var _closed = false;

  /// See [_pinsOf].
  Object? _pinsAbout;
  var _pins = const <Marker>[];

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: () => _wake(true),
      onHide: () => _wake(false),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // False in a tab that is not shown and under another page.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    unawaited(_followIfAllowed());
  }

  void _wake(bool awake) {
    _awake = awake;
    unawaited(_followIfAllowed());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_following?.cancel());
    _first?.complete(null);
    _map.dispose();
    _client.close();
    super.dispose();
  }

  bool get _mayFollow => mounted && _visible && _awake;

  /// Starts or stops the position with the map itself.
  Future<void> _followIfAllowed() async {
    if (!_mayFollow) {
      unawaited(_following?.cancel());
      _following = null;
      // An old place would look like the present one on the way back.
      _here = null;
      return;
    }
    if (_following != null) return;
    if (!await ref.read(placeFinderProvider).allowed()) return;
    if (_mayFollow) _follow();
  }

  void _follow() {
    _following ??= ref
        .read(placeFinderProvider)
        .follow()
        .listen(
          (place) {
            _first?.complete(place);
            _first = null;
            if (mounted) setState(() => _here = place);
          },
          onError: (_) => _lost(),
          onDone: _lost,
        );
  }

  void _lost() {
    unawaited(_following?.cancel());
    _following = null;
    _first?.complete(null);
    _first = null;
    if (mounted) setState(() => _here = null);
  }

  /// Where the reader is, after asking in our own words if it is the first
  /// time. Null for no, and when it cannot be found.
  Future<Place?> _find(String title) async {
    final finder = ref.read(placeFinderProvider);
    if (!await finder.allowed()) {
      if (!mounted || !await askForPlace(context, title: title)) return null;
      if (!await finder.ask()) return null;
    }
    if (!mounted) return null;
    _follow();
    if (_here case final here?) return here;
    final first = _first ??= Completer();
    return first.future.timeout(_patience, onTimeout: () => null);
  }

  /// One search at a time.
  Future<void> _once(Future<void> Function() work) async {
    if (_busy) return;
    _busy = true;
    try {
      await work();
    } finally {
      _busy = false;
    }
  }

  Future<void> _showHere() => _once(() async {
    final here = await _find('Show where I am');
    if (!mounted) return;
    if (here == null) {
      _say('Can’t find where you are');
    } else {
      _map.move(LatLng(here.latitude, here.longitude), _near);
    }
  });

  Future<void> _pinHere() => _once(() async {
    final here = await _find('Pin this spot');
    if (!mounted) return;
    if (here != null) _map.move(LatLng(here.latitude, here.longitude), _near);
    if (here == null || !here.exact) {
      setState(() => _byHand = true);
    } else {
      await _whoLivesHere((latitude: here.latitude, longitude: here.longitude));
    }
  });

  Future<void> _pinMiddle() => _once(() async {
    final middle = _map.camera.center;
    final done = await _whoLivesHere((
      latitude: middle.latitude,
      // The world repeats when it is dragged far to one side.
      longitude: (middle.longitude + 180) % 360 - 180,
    ));
    if (done && mounted) setState(() => _byHand = false);
  });

  /// False when nobody was chosen.
  Future<bool> _whoLivesHere(({double latitude, double longitude}) pin) async {
    try {
      final records = await ref.read(localRecordsProvider.future);
      final everyone = await records.watchPeople().first;
      final pinned = {
        for (final person in await records.watchPins().first) person.id,
      };
      if (!mounted) return false;
      final may = everyone.where(
        (p) =>
            p.status == PersonStatus.active ||
            p.status == PersonStatus.doNotReturn,
      );
      final answer = await askWhoLivesHere(context, [
        ...may.where((p) => !pinned.contains(p.id)),
        ...may.where((p) => pinned.contains(p.id)),
      ]);
      if (answer == null || !mounted) return false;
      final person = answer.person;
      if (person == null) {
        unawaited(context.push(Routes.addPerson(pin: pin)));
        return true;
      }
      if (pinned.contains(person.id)) {
        final move = await askFirst(
          context,
          title: 'Move this pin?',
          body: '${person.name} already has a pin somewhere else.',
          yes: 'Move here',
        );
        if (!move) return false;
      }
      await records.setPin(person.id, pin);
      if (!mounted) return true;
      setState(() {
        _chosen = person.id;
        _closed = false;
      });
      _say('Pinned');
      return true;
    } on Object {
      _say('This did not save. Try again.');
      return false;
    }
  }

  void _say(String words) {
    if (mounted) ref.read(toastProvider.notifier).show(Toast(words));
  }

  Future<void> _directions(PinnedPerson person) async {
    final open = ref.read(openOutsideProvider);
    if (!await open(directionsAddress(pin: person.pin))) {
      _say('No map app could open this place');
    }
  }

  PinnedPerson? _inPanel(List<PinnedPerson> pins, DateTime now) {
    if (_closed || _byHand) return null;
    if (_chosen != null) {
      return pins.where((p) => p.id == _chosen).firstOrNull;
    }
    final today = DateTime.utc(now.year, now.month, now.day);
    return pins.where((p) => p.due?.dayUtc == today).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final pins = ref.watch(_pinsProvider);
    final now = ref.read(clockProvider)();
    if (pins.hasError) {
      return const SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: Space.s20),
          child: RecordsProblem(),
        ),
      );
    }
    final people = pins.value;
    // The first view depends on the pins, so wait for them.
    if (people == null) return const SizedBox.expand();
    final when = When.of(context, now);
    final shown = _inPanel(people, now);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _mapWith(people, shown, when)),
          // Large text may need more than half. The map keeps the rest.
          if (_byHand || shown != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.heightOf(context) * 0.5,
              ),
              child: ColoredBox(
                color: Look.of(context).palette.surface,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(Space.s20),
                  child: _byHand
                      ? _ByHand(
                          onPin: () => unawaited(_pinMiddle()),
                          onCancel: () => setState(() => _byHand = false),
                        )
                      : _Preview(
                          person: shown!,
                          line: pinLine(shown, when),
                          onDirections: () => unawaited(_directions(shown)),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _mapWith(List<PinnedPerson> people, PinnedPerson? shown, When when) {
    final look = Look.of(context);
    final palette = look.palette;
    final source = ref.watch(mapSourceProvider);
    final dark = palette.ground.computeLuminance() < 0.5;
    final still = MediaQuery.disableAnimationsOf(context);
    return Stack(
      children: [
        Positioned.fill(
          // The drawing has no title to see. The map itself is one to hear.
          child: Semantics(
            header: true,
            headingLevel: 1,
            label: 'Map',
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: people.length == 1
                    ? _at(people.single)
                    : const LatLng(0, 20),
                initialZoom: people.length == 1 ? _near : 2,
                initialCameraFit: people.length < 2
                    ? null
                    : CameraFit.coordinates(
                        coordinates: [for (final p in people) _at(p)],
                        padding: const EdgeInsets.fromLTRB(48, 48, 80, 64),
                        maxZoom: _near,
                      ),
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
                onTap: (_, _) => setState(() => _closed = true),
              ),
              children: [
                if (source != null)
                  _Darkened(
                    palette: dark && source.darkTiles == null ? palette : null,
                    child: TileLayer(
                      urlTemplate: dark
                          ? source.darkTiles ?? source.tiles
                          : source.tiles,
                      // Without {r} this would fetch four times as many.
                      retinaMode:
                          source.tiles.contains('{r}') &&
                          RetinaMode.isHighDensity(context),
                      userAgentPackageName: 'tech.lensor.resow',
                      tileProvider: _tiles,
                      tileDisplay: still
                          ? const TileDisplay.instantaneous()
                          : const TileDisplay.fadeIn(),
                    ),
                  ),
                MarkerLayer(
                  markers: [
                    if (_here case final here?)
                      Marker(
                        point: LatLng(here.latitude, here.longitude),
                        width: 20,
                        height: 20,
                        child: const HereDot(),
                      ),
                    ..._pinsOf(people, shown, when),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_byHand)
          const Positioned.fill(
            child: IgnorePointer(child: Center(child: HandPin())),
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
        Positioned(
          right: Space.s16,
          top: Space.s16,
          child: SafeArea(
            child: Column(
              children: [
                _MapTool(
                  Glyph.locate,
                  name: 'Show where I am',
                  onTap: () => unawaited(_showHere()),
                ),
                const SizedBox(height: Space.s8),
                _MapTool(
                  Glyph.plus,
                  name: 'Pin this spot',
                  tone: Tone.accent,
                  onTap: () => unawaited(_pinHere()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Made again only when something about them changes: building a few hundred
  /// pins takes a tenth of a second on a slow phone, and this page builds each
  /// time its tab opens or closes.
  List<Marker> _pinsOf(List<PinnedPerson> people, PinnedPerson? shown, When w) {
    final about = (
      people,
      shown?.id,
      w.clock24,
      w.now.year,
      w.now.month,
      w.now.day,
    );
    if (about == _pinsAbout) return _pins;
    _pinsAbout = about;
    return _pins = [
      // The chosen one last, on top of its neighbours.
      for (final person in [...people.where((p) => p.id != shown?.id), ?shown])
        Marker(
          key: ValueKey(person.id),
          point: _at(person),
          width: 54,
          height: 54,
          child: Center(
            child: MapPin(
              person: person,
              line: pinLine(person, w),
              chosen: person.id == shown?.id,
              onTap: () => setState(() {
                _chosen = person.id;
                _closed = false;
              }),
            ),
          ),
        ),
    ];
  }

  static LatLng _at(PinnedPerson person) =>
      LatLng(person.pin.latitude, person.pin.longitude);

  void _tilesWork(bool work) {
    if (mounted && _tilesFail == work) setState(() => _tilesFail = !work);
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

class _MapTool extends StatelessWidget {
  const _MapTool(
    this.glyph, {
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

class _Preview extends StatelessWidget {
  const _Preview({
    required this.person,
    required this.line,
    required this.onDirections,
  });

  final PinnedPerson person;
  final String line;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: Space.s16,
    children: [
      RsTap(
        onTap: () => context.push(Routes.person(person.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RsText(pinName(person)),
            if (line.isNotEmpty) ...[
              const SizedBox(height: Space.s4),
              RsText(line, role: TextRole.small, tone: Tone.soft),
            ],
          ],
        ),
      ),
      if (person.status != PersonStatus.doNotCall)
        RsWordButton('Directions', onTap: onDirections),
    ],
  );
}

class _ByHand extends StatelessWidget {
  const _ByHand({required this.onPin, required this.onCancel});

  final VoidCallback onPin;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    explicitChildNodes: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RsText('Can’t find where you are', role: TextRole.title),
        const SizedBox(height: Space.s8),
        const RsText(
          'Move the map to place the pin yourself.',
          tone: Tone.soft,
        ),
        const SizedBox(height: Space.s20),
        RsButton('Pin here', onTap: onPin),
        const SizedBox(height: Space.s4),
        RsWordButton('Cancel', onTap: onCancel),
      ],
    ),
  );
}

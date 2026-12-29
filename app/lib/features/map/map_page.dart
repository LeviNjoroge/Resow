import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/data/plans.dart';
import '../../core/device/outside.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_tap.dart';
import '../../core/widgets/rs_toast.dart';
import '../records.dart';
import '../records_problem.dart';
import '../when.dart';
import 'map_frame.dart';
import 'map_pin.dart';
import 'map_sheets.dart';
import 'offline/map_offer.dart';
import 'offline/offline_maps.dart';
import 'place_page.dart';
import 'whereabouts.dart';

/// Close enough to tell houses apart.
const _near = 17.0;

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  final _map = MapController();
  late final Whereabouts _where = ref.read(whereaboutsProvider);

  /// The map is in front of the reader, not behind a tab, a page or the lock.
  var _visible = false;
  var _busy = false;

  /// Runs after a tap on "Show where I am", until there is an answer.
  Timer? _patience;
  var _ready = false;

  /// Until the reader was asked about the map of their county. Once each time
  /// the map comes to the front, and then [offerMap] decides.
  var _mayOffer = false;
  Timer? _offerAnyway;

  /// The map opens where the reader is. After that, or once they have moved it
  /// or chosen someone, it stays where they left it.
  var _settled = false;

  /// Null until someone is tapped: then the next visit of today is shown.
  String? _chosen;
  var _closed = false;

  /// See [_pinsOf].
  Object? _pinsAbout;
  var _pins = const <Marker>[];

  @override
  void initState() {
    super.initState();
    _where.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // False in a tab that is not shown and under another page.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible == _visible) return;
    _visible = visible;
    _offerAnyway?.cancel();
    _mayOffer = visible && ref.read(mapShelfProvider) != null;
    if (!visible) return _where.release();
    _where.hold();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_visible) return;
      if (!_settled) {
        await _once(() => findReader(context, ref, title: _showMe));
      }
      await _offer();
    });
  }

  /// The county the reader is in, or without a position the one with most of
  /// their people.
  Future<void> _offer({bool anyway = false}) => _once(() async {
    if (!_mayOffer || !_visible) return;
    bool waits() => _where.here == null && !_where.lost && !anyway;
    // The place may come while the phone is asked.
    if (waits() && await _where.allowed() && waits()) {
      // [_changed] comes back with the place, unless there is none to find.
      _offerAnyway?.cancel();
      _offerAnyway = Timer(patience, () => unawaited(_offer(anyway: true)));
      return;
    }
    if (!mounted) return;
    final records = await ref.read(localRecordsProvider.future);
    final here = _where.here;
    final pins = here != null
        ? [(latitude: here.latitude, longitude: here.longitude)]
        : [for (final person in await records.watchPins().first) person.pin];
    if (!mounted || !_visible) return;
    _offerAnyway?.cancel();
    _mayOffer = false;
    await offerMap(
      GoRouter.of(context),
      ProviderScope.containerOf(context, listen: false),
      pins,
      still: () => mounted && _visible,
    );
  });

  @override
  void dispose() {
    _patience?.cancel();
    _offerAnyway?.cancel();
    _where.removeListener(_changed);
    if (_visible) _where.release();
    _map.dispose();
    super.dispose();
  }

  static const _showMe = 'Show where I am';

  void _changed() {
    if (!mounted || !_visible) return;
    setState(() {});
    if (_patience != null) {
      if (_where.lost) _notFound();
      if (_where.here != null) _patience?.cancel();
    }
    _toReader();
    if (_mayOffer && (_where.here != null || _where.lost)) unawaited(_offer());
  }

  void _toReader() {
    final here = _where.here;
    if (_settled || !_ready || !_visible || here == null) return;
    _settled = here.sure;
    _map.move(LatLng(here.latitude, here.longitude), _near);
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
    _settled = false;
    if (_where.here != null) return _toReader();
    await findReader(context, ref, title: _showMe, again: true);
    if (!mounted) return;
    if (_where.lost) return _notFound();
    if (!await _where.allowed() || _where.here != null) return;
    _patience?.cancel();
    _patience = Timer(patience, _notFound);
  });

  void _notFound() {
    _patience?.cancel();
    _patience = null;
    if (_visible) _say('Can’t find where you are');
  }

  Future<void> _pinHere() => _once(() async {
    final pin = await choosePlace(context);
    if (pin == null || !mounted) return;
    _settled = true;
    _map.move(LatLng(pin.latitude, pin.longitude), _near);
    await _whoLivesHere(pin);
  });

  Future<void> _whoLivesHere(Pin pin) async {
    try {
      final records = await ref.read(localRecordsProvider.future);
      final everyone = await records.watchPeople().first;
      final pinned = {
        for (final person in await records.watchPins().first) person.id,
      };
      if (!mounted) return;
      final may = everyone.where(
        (p) =>
            p.status == PersonStatus.active ||
            p.status == PersonStatus.doNotReturn,
      );
      final answer = await askWhoLivesHere(context, [
        ...may.where((p) => !pinned.contains(p.id)),
        ...may.where((p) => pinned.contains(p.id)),
      ]);
      if (answer == null || !mounted) return;
      final person = answer.person;
      if (person == null) {
        unawaited(context.push(Routes.addPerson(pin: pin)));
        return;
      }
      if (pinned.contains(person.id)) {
        final move = await askFirst(
          context,
          title: 'Move the location?',
          body: '${person.name} already has a location.',
          yes: 'Move here',
        );
        if (!move) return;
      }
      await records.setPin(person.id, pin);
      if (!mounted) return;
      setState(() {
        _chosen = person.id;
        _closed = false;
      });
      _say('Location added');
      unawaited(
        offerMap(
          GoRouter.of(context),
          ProviderScope.containerOf(context, listen: false),
          [pin],
        ),
      );
    } on Object {
      _say('This did not save. Try again.');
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
    if (_closed) return null;
    if (_chosen != null) {
      return pins.where((p) => p.id == _chosen).firstOrNull;
    }
    final today = DateTime.utc(now.year, now.month, now.day);
    return pins.where((p) => p.due?.dayUtc == today).firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final pins = ref.watch(pinsProvider);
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
          if (shown != null)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.heightOf(context) * 0.5,
              ),
              child: ColoredBox(
                color: Look.of(context).palette.surface,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(Space.s20),
                  child: _Preview(
                    person: shown,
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
    // Where the reader is comes first, then the pins there are.
    final start = _settled ? null : _where.here ?? _where.last;
    final here = _where.here;
    return Stack(
      children: [
        Positioned.fill(
          // The drawing has no title to see. The map itself is one to hear.
          child: Semantics(
            header: true,
            headingLevel: 1,
            label: 'Map',
            child: MapFrame(
              controller: _map,
              center: start != null
                  ? LatLng(start.latitude, start.longitude)
                  : people.length == 1
                  ? _at(people.single)
                  : const LatLng(0, 20),
              zoom: start != null || people.length == 1 ? _near : 2,
              fit: start != null || people.length < 2
                  ? null
                  : CameraFit.coordinates(
                      coordinates: [for (final p in people) _at(p)],
                      padding: const EdgeInsets.fromLTRB(48, 48, 80, 64),
                      maxZoom: _near,
                    ),
              onReady: () {
                _ready = true;
                _toReader();
              },
              onDragged: () => _settled = true,
              onTap: () => setState(() => _closed = true),
              markers: [
                if (here != null && here.sure)
                  Marker(
                    point: LatLng(here.latitude, here.longitude),
                    width: 20,
                    height: 20,
                    child: const HereDot(),
                  ),
                ..._pinsOf(people, shown, when),
              ],
            ),
          ),
        ),
        Positioned(
          right: Space.s16,
          top: Space.s16,
          child: SafeArea(
            child: Column(
              children: [
                MapTool(
                  Glyph.locate,
                  name: _showMe,
                  onTap: () => unawaited(_showHere()),
                ),
                const SizedBox(height: Space.s8),
                MapTool(
                  Glyph.plus,
                  name: 'Add location',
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
                _settled = true;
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

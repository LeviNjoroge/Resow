import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/device/outside.dart';
import 'package:resow/core/device/place_finder.dart';
import 'package:resow/core/routing/routes.dart';
import 'package:resow/core/theme/appearance.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/features/map/map_frame.dart';
import 'package:resow/features/map/map_pin.dart';
import 'package:resow/features/map/map_source.dart';
import 'package:resow/features/map/tile_client.dart';
import 'package:resow/features/map/whereabouts.dart';

import '../widgets/devices.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';

/// Counts every attempt to reach the internet.
class _Internet extends HttpOverrides {
  var used = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    used++;
    return super.createHttpClient(context);
  }
}

const _gate = Place(-0.3677, 35.2831, metres: 8);

void main() {
  setUpAll(loadFonts);

  late FakeFinder finder;
  late Map<String, String> ids;
  late List<Uri> opened;

  setUp(() {
    finder = FakeFinder();
    opened = [];
  });

  Future<void> seed(DriftRecords records) async {
    ids = {};
    for (final (name, slot, pin) in [
      ('Peter Otieno', const LocalSlot(2026, 12, 22, 17, 0), (-0.366, 35.281)),
      ('Mary Wanjiru', const LocalSlot(2026, 12, 27, 14, 0), (-0.368, 35.283)),
      ('Mama Njeri', const LocalSlot(2027, 1, 2, 10, 0), (-0.367, 35.285)),
      ('James Mwangi', null, null),
      ('Blue gate', null, (-0.3705, 35.281)),
    ]) {
      final id = await records.addPerson(
        PersonDetails(
          name: name,
          address: name == 'Blue gate' ? 'Second lane' : null,
          pin: pin == null ? null : (latitude: pin.$1, longitude: pin.$2),
        ),
      );
      ids[name] = id;
      if (slot != null) await records.planVisit(id, slot);
    }
    await records.markDoNotCall(ids['Blue gate']!);
  }

  /// Where the middle of the map is.
  LatLng middle(WidgetTester tester) =>
      tester.widget<MapFrame>(find.byType(MapFrame)).controller.camera.center;

  Future<DriftRecords> open(
    WidgetTester tester, {
    bool people = true,
    MapSource? source,
    FontChoice font = FontChoice.modern,
    AppearanceMode mode = AppearanceMode.light,
    // Whoever said "Not now" is not asked when the map opens.
    String? answer = 'no',
  }) => pumpReal(
    tester,
    at: Routes.map,
    font: font,
    mode: mode,
    seed: (records) async {
      if (people) await seed(records);
      await records.saveSetting(placeAnswer, answer);
    },
    overrides: [
      placeFinderProvider.overrideWithValue(finder),
      mapSourceProvider.overrideWithValue(source),
      openOutsideProvider.overrideWithValue((address) async {
        opened.add(address);
        return true;
      }),
    ],
  );

  for (final font in FontChoice.values) {
    testWidgets('fits at 320 px and 200 %: ${font.name}', (tester) async {
      setScreen(tester, width: 320, scale: 2);
      final records = await open(tester, font: font);
      expectTextFits(tester, reason: 'preview');
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.tap(find.bySemanticsLabel('Add location'));
      await tester.pumpAndSettle();
      expectTextFits(tester, reason: 'choosing a place');
      await tester.tap(find.bySemanticsLabel('Go to where I am'));
      await tester.pumpAndSettle();
      // The sheet lies over the map's own words, so only overflow counts here.
      expect(find.text('Continue'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      await closeReal(tester, records);
    });
  }

  testWidgets('pins say who and when, and Do not call says so', (tester) async {
    final handle = tester.ensureSemantics();
    setScreen(tester);
    final records = await open(tester);
    for (final label in [
      'Peter Otieno, Overdue since Tuesday',
      'Mary Wanjiru, Today, 2:00\u00A0pm',
      'Mama Njeri, Saturday, 10:00\u00A0am',
      'Second lane, Do not call',
    ]) {
      expect(find.semantics.byLabel(label), findsOne, reason: label);
    }
    await expectReachable(tester);
    // The next visit of today is previewed.
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Second lane, Do not call'));
    await tester.pumpAndSettle();
    expect(find.text('Do not call'), findsOneWidget);
    expect(find.text('Directions'), findsNothing);
    handle.dispose();
    await closeReal(tester, records);
  });

  testWidgets('nobody is asked for anything until a map is chosen', (
    tester,
  ) async {
    final internet = _Internet();
    await HttpOverrides.runWithHttpOverrides(() async {
      setScreen(tester);
      final records = await open(tester);
      await tester.drag(find.byType(FlutterMap), const Offset(-120, 40));
      await tester.pumpAndSettle();
      expect(find.byType(TileLayer), findsNothing);
      expect(find.text('The map picture is not set up yet'), findsOneWidget);
      expect(find.byType(MapPin), findsWidgets);
      expect(internet.used, 0);
      expect(finder.asked, 0);
      expect(finder.following, 0);
      await closeReal(tester, records);
    }, internet);
  });

  testWidgets('with a map its credit is always there, and nothing is logged', (
    tester,
  ) async {
    setScreen(tester);
    final printed = <String?>[];
    final print = debugPrint;
    debugPrint = (words, {wrapWidth}) => printed.add(words);
    addTearDown(() => debugPrint = print);
    final records = await open(
      tester,
      source: const MapSource(
        tiles: 'https://tiles.example/{z}/{x}/{y}.png?key=secret',
        credit: '© Example',
      ),
    );
    expect(find.byType(TileLayer), findsOneWidget);
    expect(find.textContaining('© Example'), findsOneWidget);
    // Tests have no internet.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.text('The map picture needs internet.'), findsOneWidget);
    expect(find.text('© Example'), findsOneWidget);
    await closeReal(tester, records);
    debugPrint = print;
    expect(printed.join(), isNot(contains('tiles.example')));
  });

  testWidgets('OpenStreetMap is credited, with a link, day and night', (
    tester,
  ) async {
    for (final night in [false, true]) {
      setScreen(tester);
      final records = await open(
        tester,
        source: MapSource.openStreetMap,
        mode: night ? AppearanceMode.dark : AppearanceMode.light,
      );
      final layer = tester.widget<TileLayer>(find.byType(TileLayer));
      expect(
        layer.urlTemplate,
        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      );
      expect(layer.resolvedRetinaMode, RetinaMode.disabled);
      expect(layer.tileProvider.headers['User-Agent'], startsWith('Resow ('));
      expect(
        find.ancestor(
          of: find.byType(TileLayer),
          matching: find.byType(ColorFiltered),
        ),
        night ? findsOneWidget : findsNothing,
      );
      opened.clear();
      await tester.tap(find.text('© OpenStreetMap contributors'));
      expect('${opened.single}', 'https://www.openstreetmap.org/copyright');
      await closeReal(tester, records);
    }
  });

  test('a tile client tells failures from tiles that are not wanted', () async {
    final seen = <bool>[];
    Future<void> get(Future<Response> Function() answer) async {
      final client = TileClient(seen.add, inner: MockClient((_) => answer()));
      try {
        await client.get(Uri.parse('https://tiles.example/1'));
      } on Object {
        // Only what was reported matters.
      }
    }

    await get(() async => Response('', 200));
    await get(() async => Response('', 304));
    await get(() async => Response('', 429));
    await get(() async => throw ClientException('no internet'));
    await get(() async => throw RequestAbortedException());
    expect(seen, [true, true, false, false]);
  });

  testWidgets('directions carry the place and never a name', (tester) async {
    setScreen(tester);
    final records = await open(tester);
    await tester.tap(find.text('Directions'));
    await tester.pumpAndSettle();
    expect(Uri.decodeFull('${opened.single}'), 'geo:0,0?q=-0.368,35.283');
    await closeReal(tester, records);
  });

  testWidgets('our question comes before the system one, and only once', (
    tester,
  ) async {
    setScreen(tester);
    finder.place = _gate;
    final records = await open(tester, answer: null);
    expect(find.byType(HereDot), findsNothing);
    expect(
      find.text(
        'Resow uses your location to save this spot and show where you are '
        'on the map. Only while the app is open.',
      ),
      findsOneWidget,
    );
    expect(finder.asked, 0);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(finder.asked, 1);
    expect(find.byType(HereDot), findsOneWidget);
    expect(middle(tester).latitude, closeTo(-0.3677, 1e-6));

    await tester.tap(find.bySemanticsLabel('Add location'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsNothing);
    expect(find.text('You are here.'), findsOneWidget);
    expect(finder.asked, 1);
    expect(finder.started, 1, reason: 'one search for both pages');
    await tester.tap(find.text('Add location'));
    await tester.pumpAndSettle();
    expect(find.text('Who lives here?'), findsOneWidget);
    await tester.tap(find.text('James Mwangi'));
    await tester.pumpAndSettle();
    final pins = await records.watchPins().first;
    final james = pins.firstWhere((p) => p.name == 'James Mwangi');
    expect(james.pin.latitude, closeTo(-0.3677, 1e-6));
    expect(james.pin.longitude, closeTo(35.2831, 1e-6));
    await closeReal(tester, records);
  });

  testWidgets('someone who said yes is not asked in our words again', (
    tester,
  ) async {
    setScreen(tester);
    finder.place = _gate;
    // A browser can forget its own permission.
    final records = await open(tester, answer: 'yes');
    expect(find.text('Continue'), findsNothing);
    expect(finder.asked, 1);
    expect(find.byType(HereDot), findsOneWidget);
    await closeReal(tester, records);
  });

  testWidgets('a quick place first, then the exact one, until it is moved', (
    tester,
  ) async {
    setScreen(tester);
    finder
      ..yes = true
      ..place = const Place(-0.36, 35.28, metres: 900, sure: false);
    final records = await open(tester);
    await tester.tap(find.bySemanticsLabel('Add location'));
    await tester.pumpAndSettle();
    expect(find.text('Finding where you are…'), findsOneWidget);
    expect(find.byType(HereDot), findsNothing);
    expect(middle(tester).latitude, closeTo(-0.36, 1e-6));
    await tester.tap(find.text('Add location'));
    await tester.pumpAndSettle();
    expect(find.text('Who lives here?'), findsNothing, reason: 'too rough');
    finder.say(_gate);
    await tester.pumpAndSettle();
    expect(find.text('You are here.'), findsOneWidget);
    expect(middle(tester).latitude, closeTo(-0.3677, 1e-6));
    await tester.drag(find.byType(FlutterMap), const Offset(-60, 40));
    await tester.pumpAndSettle();
    final chosen = middle(tester);
    expect(chosen.longitude, greaterThan(35.2831));
    finder.say(const Place(-0.3679, 35.2833, metres: 5));
    await tester.pumpAndSettle();
    expect(middle(tester), chosen, reason: 'their own choice stays');
    await tester.tap(find.bySemanticsLabel('Go to where I am'));
    await tester.pumpAndSettle();
    expect(middle(tester).latitude, closeTo(-0.3679, 1e-6));
    await closeReal(tester, records);
  });

  testWidgets('the position stops with the map', (tester) async {
    setScreen(tester);
    finder
      ..yes = true
      ..place = _gate;
    final records = await open(tester);
    expect(finder.following, 1);
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(finder.following, 0, reason: 'another tab');
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(finder.following, 1);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pumpAndSettle();
    expect(finder.following, 0, reason: 'the app is not shown');
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(finder.following, 1);
    await tester.tap(find.text('Mary Wanjiru'));
    await tester.pumpAndSettle();
    expect(finder.following, 0, reason: 'under a page');
    await closeReal(tester, records);
  });

  testWidgets('refused or lost: the map is moved by hand', (tester) async {
    setScreen(tester);
    for (final yes in [false, true]) {
      finder = FakeFinder(yes: yes, answer: false);
      final records = await open(tester);
      await tester.tap(find.bySemanticsLabel('Add location'));
      await tester.pumpAndSettle();
      expect(
        find.text('Can’t find where you are. Move the map to the spot.'),
        findsOneWidget,
      );
      // Nobody chose this place yet.
      await tester.tap(find.text('Add location'));
      await tester.pumpAndSettle();
      expect(find.text('Who lives here?'), findsNothing);
      await tester.drag(find.byType(FlutterMap), const Offset(-60, 40));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('James Mwangi'));
      await tester.pumpAndSettle();
      expect(
        (await records.watchPins().first).map((p) => p.name),
        contains('James Mwangi'),
      );
      await closeReal(tester, records);
    }
  });

  testWidgets('a place that is far off says so', (tester) async {
    setScreen(tester);
    finder
      ..yes = true
      ..place = const Place(-0.3677, 35.2831, metres: 900);
    final records = await open(tester);
    await tester.tap(find.bySemanticsLabel('Add location'));
    await tester.pumpAndSettle();
    expect(
      find.text('Within about 900 metres. Move the map if needed.'),
      findsOneWidget,
    );
    await closeReal(tester, records);
  });

  testWidgets('a long search ends in words, and may still succeed', (
    tester,
  ) async {
    setScreen(tester);
    finder
      ..yes = true
      ..silent = true;
    final records = await open(tester);
    await tester.tap(find.bySemanticsLabel('Add location'));
    await tester.pumpAndSettle();
    expect(find.text('Finding where you are…'), findsOneWidget);
    await tester.pump(patience);
    await tester.pumpAndSettle();
    expect(find.textContaining('Can’t find where you are'), findsOneWidget);
    finder.say(_gate);
    await tester.pumpAndSettle();
    expect(find.text('You are here.'), findsOneWidget);
    await closeReal(tester, records);
  });

  testWidgets('a pin someone already has is moved only after asking', (
    tester,
  ) async {
    setScreen(tester);
    finder
      ..yes = true
      ..place = _gate;
    final records = await open(tester);
    await tester.tap(find.bySemanticsLabel('Add location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add location'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Peter Otieno'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    final pins = await records.watchPins().first;
    expect(
      pins.firstWhere((p) => p.name == 'Peter Otieno').pin.latitude,
      -0.366,
    );
    await closeReal(tester, records);
  });

  testWidgets('an empty map with nobody on it', (tester) async {
    setScreen(tester);
    final records = await open(tester, people: false);
    expect(find.byType(MapPin), findsNothing);
    expectTextFits(tester, reason: 'empty');
    await closeReal(tester, records);
  });
}

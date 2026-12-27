import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/device/outside.dart';
import 'package:resow/core/device/place_finder.dart';
import 'package:resow/core/routing/routes.dart';
import 'package:resow/core/theme/appearance.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/features/map/map_pin.dart';
import 'package:resow/features/map/map_source.dart';
import 'package:resow/features/map/tile_client.dart';

import '../widgets/harness.dart';
import '../widgets/real_app.dart';

class _Finder implements PlaceFinder {
  _Finder({this.yes = false, this.answer = true, this.place});

  bool yes;
  bool answer;
  Place? place;
  var asked = 0;
  var following = 0;

  @override
  Future<bool> allowed() async => yes;

  @override
  Future<bool> ask() async {
    asked++;
    return yes = answer;
  }

  @override
  Stream<Place> follow() {
    late final StreamController<Place> places;
    places = StreamController(
      onListen: () {
        following++;
        if (place case final place?) {
          places.add(place);
        } else {
          places.addError(StateError('no place'));
        }
      },
      onCancel: () => following--,
    );
    return places.stream;
  }
}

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

  late _Finder finder;
  late Map<String, String> ids;
  late List<Uri> opened;

  setUp(() {
    finder = _Finder();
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

  Future<DriftRecords> open(
    WidgetTester tester, {
    bool people = true,
    MapSource? source,
    FontChoice font = FontChoice.modern,
    AppearanceMode mode = AppearanceMode.light,
  }) => pumpReal(
    tester,
    at: Routes.map,
    font: font,
    mode: mode,
    seed: people ? seed : null,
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
      await tester.tap(find.bySemanticsLabel('Pin this spot'));
      await tester.pumpAndSettle();
      // The sheet lies over the map's own words, so only overflow counts here.
      expect(find.text('Continue'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expectTextFits(tester, reason: 'by hand');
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

  testWidgets('our question comes before the system one', (tester) async {
    setScreen(tester);
    finder.place = _gate;
    final records = await open(tester);
    expect(find.byType(HereDot), findsNothing);
    await tester.tap(find.bySemanticsLabel('Pin this spot'));
    await tester.pumpAndSettle();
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
    expect(find.text('Who lives here?'), findsOneWidget);
    await tester.tap(find.text('James Mwangi'));
    await tester.pumpAndSettle();
    final pins = await records.watchPins().first;
    final james = pins.firstWhere((p) => p.name == 'James Mwangi');
    expect(james.pin, (latitude: -0.3677, longitude: 35.2831));
    expect(find.byType(HereDot), findsOneWidget);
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

  testWidgets('refused, lost or inexact: the pin is placed by hand', (
    tester,
  ) async {
    setScreen(tester);
    for (final (yes, place) in [
      (false, null),
      (true, null),
      (true, const Place(-0.3677, 35.2831, metres: 900)),
    ]) {
      finder = _Finder(yes: yes, answer: false, place: place);
      final records = await open(tester);
      await tester.tap(find.bySemanticsLabel('Pin this spot'));
      await tester.pumpAndSettle();
      if (!yes) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Can’t find where you are'), findsOneWidget);
      await tester.tap(find.text('Pin here'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('James Mwangi'));
      await tester.pumpAndSettle();
      expect(find.text('Pin here'), findsNothing);
      expect(
        (await records.watchPins().first).map((p) => p.name),
        contains('James Mwangi'),
      );
      await closeReal(tester, records);
    }
  });

  testWidgets('a pin someone already has is moved only after asking', (
    tester,
  ) async {
    setScreen(tester);
    finder
      ..yes = true
      ..place = _gate;
    final records = await open(tester);
    await tester.tap(find.bySemanticsLabel('Pin this spot'));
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

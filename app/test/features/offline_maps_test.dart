import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart'
    show ThemeReader, Logger;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/device/place_finder.dart';
import 'package:resow/core/routing/routes.dart';
import 'package:resow/core/theme/palette.dart';
import 'package:resow/core/theme/palettes.g.dart';
import 'package:resow/features/map/map_cache.dart';
import 'package:resow/features/map/map_source.dart';
import 'package:resow/features/map/place_page.dart' show Pin;
import 'package:resow/features/map/tile_client.dart';
import 'package:resow/features/map/offline/county.dart';
import 'package:resow/features/map/offline/map_look.dart';
import 'package:resow/features/map/offline/map_shelf.dart';
import 'package:resow/features/map/offline/map_shelf_native.dart';
import 'package:resow/features/map/offline/offline_maps.dart';

import '../widgets/devices.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';

/// The county maps, drawn.
const _drawn = Key('drawn');

/// Answers at once, without files or internet.
class _FakeShelf implements MapShelf {
  final kept = <String, int>{};
  final fetched = <String>[];
  var wifi = false;
  var broken = false;
  var all = false;

  @override
  Future<Map<String, int>> open() async => {...kept};

  @override
  Future<int?> fetch(
    String id, {
    required void Function(double done) onDone,
    required bool Function() cancelled,
  }) async {
    fetched.add(id);
    onDone(0.5);
    if (broken) throw const HttpException('no internet');
    return kept[id] = 19000000;
  }

  @override
  Future<void> remove(String id) async => kept.remove(id);
  @override
  bool covers(LatLng spot, double zoom) => all;
  @override
  Widget draw({required Palette palette, required bool still}) =>
      const SizedBox(key: _drawn);
  @override
  Future<bool> hasWifi() async => wifi;
  @override
  Stream<bool> get onWifi => const Stream.empty();
  @override
  void close() {}
}

/// The smallest PMTiles archive: one piece, z0.
Uint8List _archive() {
  final list = gzip.encode([1, 0, 1, 3, 1]);
  final head = ByteData(127);
  'PMTiles'.codeUnits.asMap().forEach(head.setUint8);
  head.setUint8(7, 3);
  void u64(int at, int v) => head.setUint64(at, v, Endian.little);
  u64(8, 127);
  u64(16, list.length);
  u64(56, 127 + list.length);
  u64(64, 3);
  head
    ..setUint8(97, 2)
    ..setUint8(98, 2)
    ..setUint8(99, 1);
  return Uint8List.fromList([...head.buffer.asUint8List(), ...list, 7, 8, 9]);
}

void main() {
  setUpAll(loadFonts);

  group('counties', () {
    late List<County> counties;
    setUpAll(() {
      counties = [
        for (final row in jsonDecode(
          File('assets/maps/counties.json').readAsStringSync(),
        ) as List)
          County.fromJson((row as Map).cast()),
      ];
    });

    test('all 47, each with its own name', () {
      expect(counties, hasLength(47));
      expect({for (final c in counties) c.id}, hasLength(47));
      expect(counties.every((c) => c.megabytes > 0), isTrue);
    });

    test('a place is in the county it is in', () {
      for (final (where, lat, lng) in [
        ('Nairobi', -1.2864, 36.8172),
        ('Kiambu', -1.0388, 37.0834), // Thika
        ('Mombasa', -4.0435, 39.6682),
        ('Kisumu', -0.0917, 34.7680),
        ('Nakuru', -0.7172, 36.4310), // Naivasha
        ('Turkana', 3.1191, 35.5973), // Lodwar
        ('Machakos', -1.5177, 37.2634),
        ('Uasin Gishu', 0.5143, 35.2698), // Eldoret
      ]) {
        expect(
          [
            for (final c in counties)
              if (c.holds(lat, lng)) c.name,
          ],
          [where],
          reason: where,
        );
      }
      // Kampala.
      expect(counties.any((c) => c.holds(0.3476, 32.5825)), isFalse);
    });
  });

  test('the look compiles without a warning, in every colour', () {
    final warnings = <String>[];
    for (final pair in palettes.values) {
      for (final palette in [pair.light, pair.dark]) {
        final theme = ThemeReader(logger: Logger.custom(onWarn: warnings.add))
            .read(mapLook(palette));
        expect(theme.layers, isNotEmpty);
      }
    }
    expect(warnings, isEmpty);
  });

  group('files', () {
    late Directory folder;
    late Uint8List archive;
    late String sha;
    late List<http.BaseRequest> asked;
    setUp(() async {
      folder = await Directory.systemTemp.createTemp('maps');
      archive = _archive();
      sha = [
        for (final b in (await Sha256().hash(archive)).bytes)
          b.toRadixString(16).padLeft(2, '0'),
      ].join();
      asked = [];
    });
    tearDown(() => folder.delete(recursive: true));

    FileMapShelf shelf({List<int>? serve}) => FileMapShelf(
      Uri.parse('https://maps.example/v1/'),
      folder: () async => folder,
      client: MockClient((request) async {
        asked.add(request);
        final body = serve ?? archive;
        if (request.url.path == '/v1/index.json') {
          return http.Response(
            jsonEncode({
              'maps': {
                'nairobi': {'bytes': archive.length, 'sha256': sha},
              },
            }),
            200,
          );
        }
        final range = request.headers['range'];
        if (range == null) return http.Response.bytes(body, 200);
        final from = int.parse(range.substring(6, range.length - 1));
        return http.Response.bytes(body.sublist(from), 206);
      }),
    );

    test('fetched, kept, found again and deleted', () async {
      final one = shelf();
      expect(await one.open(), isEmpty);
      const spot = LatLng(-1.28, 36.82);
      expect(one.covers(spot, 1), isFalse);
      final done = <double>[];
      final size = await one.fetch(
        'nairobi',
        onDone: done.add,
        cancelled: () => false,
      );
      expect(size, archive.length);
      expect(done.last, 1);
      expect(one.covers(spot, 1), isTrue);
      expect(folder.listSync().single.path, endsWith('nairobi.pmtiles'));
      one.close();

      final two = shelf();
      expect(await two.open(), {'nairobi': archive.length});
      await two.remove('nairobi');
      expect(two.covers(spot, 1), isFalse);
      expect(folder.listSync(), isEmpty);
      two.close();
    });

    test('goes on from where it stopped', () async {
      final part = File(
        '${folder.path}/nairobi.pmtiles.${sha.substring(0, 12)}.part',
      )..writeAsBytesSync(archive.sublist(0, 50));
      final one = shelf();
      await one.open();
      await one.fetch('nairobi', onDone: (_) {}, cancelled: () => false);
      expect(asked.last.headers['range'], 'bytes=50-');
      expect(part.existsSync(), isFalse);
      expect(File('${folder.path}/nairobi.pmtiles').readAsBytesSync(), archive);
      one.close();
    });

    test('a damaged download is refused and leaves nothing', () async {
      final one = shelf(serve: [...archive]..last = 0);
      await one.open();
      await expectLater(
        one.fetch('nairobi', onDone: (_) {}, cancelled: () => false),
        throwsA(isA<HttpException>()),
      );
      expect(folder.listSync(), isEmpty);
      one.close();
    });

    test('a cancelled download leaves nothing', () async {
      final one = shelf();
      await one.open();
      expect(
        await one.fetch('nairobi', onDone: (_) {}, cancelled: () => true),
        isNull,
      );
      expect(folder.listSync(), isEmpty);
      one.close();
    });

    test('a damaged file is thrown away when the app opens', () async {
      File('${folder.path}/kisumu.pmtiles').writeAsStringSync('broken');
      final one = shelf();
      expect(await one.open(), isEmpty);
      expect(folder.listSync(), isEmpty);
      one.close();
    });
  });

  group('in the app', () {
    late _FakeShelf shelf;
    late List<County> counties;
    late FakeFinder finder;
    late DateTime now;
    const nairobi = Place(-1.2864, 36.8172, metres: 8);
    const kampala = Place(0.3476, 32.5825, metres: 8);
    setUp(() {
      shelf = _FakeShelf();
      now = testNow();
      finder = FakeFinder(yes: true, place: nairobi);
      counties = [
        for (final row in jsonDecode(
          File('assets/maps/counties.json').readAsStringSync(),
        ) as List)
          County.fromJson((row as Map).cast()),
      ];
    });

    Future<DriftRecords> open(
      WidgetTester tester, {
      String at = Routes.map,
      MapSource? source,
      bool off = false,
      List<Pin?> pins = const [null],
      Map<String, String> settings = const {},
      http.Client Function()? internet,
    }) => pumpReal(
      tester,
      at: at,
      now: () => now,
      seed: (records) async {
        for (final (i, pin) in pins.indexed) {
          await records.addPerson(
            PersonDetails(name: i == 0 ? 'Mary Wanjiru' : 'Peter $i', pin: pin),
          );
        }
        for (final MapEntry(:key, :value) in {
          'place.answer': 'no',
          ...settings,
        }.entries) {
          await records.saveSetting(key, value);
        }
      },
      overrides: [
        placeFinderProvider.overrideWithValue(finder),
        mapCacheProvider.overrideWithValue(const DisabledMapCachingProvider()),
        mapSourceProvider.overrideWithValue(source),
        countiesProvider.overrideWith((_) async => counties),
        if (!off) mapShelfProvider.overrideWithValue(shelf),
        if (internet != null) tileInternetProvider.overrideWithValue(internet),
      ],
    );

    /// Leaves the map for Today and comes back.
    Future<void> comeBack(WidgetTester tester) async {
      await tester.tap(find.text('Today').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Map').last);
      await tester.pumpAndSettle();
    }

    final question = find.textContaining(RegExp(r'^Download the .* map\?$'));

    testWidgets('the map asks about the county the reader is in', (
      tester,
    ) async {
      setScreen(tester);
      final records = await open(tester);
      expect(find.text('Download the Nairobi map?'), findsOneWidget);
      expect(find.textContaining('about 19 MB'), findsOneWidget);
      for (final words in [
        'Download',
        'Wait for Wi-Fi',
        'Not now',
        'Don’t ask again',
      ]) {
        expect(find.text(words), findsOneWidget);
      }
      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();
      expect(shelf.fetched, ['nairobi']);
      expect(find.text('The Nairobi map is on this phone'), findsOneWidget);
      await comeBack(tester);
      expect(question, findsNothing);
      await closeReal(tester, records);
    });

    testWidgets('without a position it asks where most people are', (
      tester,
    ) async {
      setScreen(tester);
      finder.yes = false;
      final records = await open(
        tester,
        pins: const [
          (latitude: -1.2864, longitude: 36.8172),
          (latitude: -0.3677, longitude: 35.2831),
          (latitude: -0.3680, longitude: 35.2835),
        ],
      );
      expect(find.text('Download the Kericho map?'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('a position that never comes does not stop the question', (
      tester,
    ) async {
      setScreen(tester);
      finder
        ..place = null
        ..silent = true;
      final records = await open(
        tester,
        pins: const [(latitude: -0.3677, longitude: 35.2831)],
      );
      expect(question, findsNothing);
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      expect(find.text('Download the Kericho map?'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('it asks nothing without a county to ask about', (
      tester,
    ) async {
      setScreen(tester);
      // Nobody knows where: no position and no pins.
      finder.yes = false;
      var records = await open(tester);
      expect(question, findsNothing);
      await closeReal(tester, records);
      // Outside Kenya.
      finder = FakeFinder(yes: true, place: kampala);
      records = await open(tester);
      expect(question, findsNothing);
      await closeReal(tester, records);
      // Here already.
      finder = FakeFinder(yes: true, place: nairobi);
      shelf.kept['nairobi'] = 1;
      records = await open(tester);
      expect(question, findsNothing);
      await closeReal(tester, records);
    });

    testWidgets('Not now holds for the day', (tester) async {
      setScreen(tester);
      final records = await open(tester);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      await comeBack(tester);
      expect(question, findsNothing);
      now = now.add(const Duration(days: 1));
      await comeBack(tester);
      expect(question, findsOneWidget);
      expect(shelf.fetched, isEmpty);
      await closeReal(tester, records);
    });

    testWidgets('Don’t ask again says where it still is', (tester) async {
      setScreen(tester);
      final records = await open(tester);
      await tester.tap(find.text('Don’t ask again'));
      await tester.pumpAndSettle();
      expect(find.text('You can still download maps in More'), findsOneWidget);
      now = now.add(const Duration(days: 9));
      await comeBack(tester);
      expect(question, findsNothing);
      expect(shelf.fetched, isEmpty);
      await closeReal(tester, records);
    });

    testWidgets('Wait for Wi-Fi waits, and is remembered', (tester) async {
      setScreen(tester);
      final records = await open(tester);
      await tester.tap(find.text('Wait for Wi-Fi'));
      await tester.pumpAndSettle();
      expect(shelf.fetched, isEmpty);
      expect(await records.readSetting('maps.waiting'), 'nairobi');
      await closeReal(tester, records);
    });

    testWidgets('a new pin asks about its own county', (tester) async {
      setScreen(tester);
      finder.place = kampala;
      final records = await open(tester);
      expect(question, findsNothing);
      finder.say(nairobi);
      await tester.pumpAndSettle();
      expect(question, findsNothing);
      await tester.tap(find.bySemanticsLabel('Add location'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(FlutterMap).last, const Offset(-20, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mary Wanjiru'));
      await tester.pumpAndSettle();
      expect(find.text('Download the Nairobi map?'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('the question fits at 320 px and 200 %', (tester) async {
      setScreen(tester, width: 320, scale: 2);
      final records = await open(tester);
      expect(question, findsOneWidget);
      await tester.ensureVisible(find.text('Don’t ask again'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await closeReal(tester, records);
    });

    testWidgets('one that waited comes on Wi-Fi, whatever screen shows', (
      tester,
    ) async {
      setScreen(tester);
      shelf.wifi = true;
      final records = await open(
        tester,
        at: Routes.today,
        settings: {'maps.waiting': 'kisumu'},
      );
      expect(shelf.fetched, ['kisumu']);
      expect(await records.readSetting('maps.waiting'), '');
      await closeReal(tester, records);
    });

    testWidgets('the page downloads, says when it fails, and deletes', (
      tester,
    ) async {
      setScreen(tester);
      shelf.broken = true;
      final records = await open(tester, at: Routes.offlineMaps);
      expect(find.text('Baringo'), findsOneWidget);
      Future<void> get() async {
        await tester.tap(find.text('Baringo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Download'));
        await tester.pumpAndSettle();
      }

      await get();
      expect(find.text('The map did not download. Try again.'), findsOneWidget);
      expect(find.text('On this phone'), findsNothing);
      shelf.broken = false;
      await get();
      expect(find.text('On this phone'), findsOneWidget);
      expect(find.text('19 MB'), findsOneWidget);
      await tester.tap(find.text('Baringo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete map'));
      await tester.pumpAndSettle();
      expect(shelf.kept, isEmpty);
      await closeReal(tester, records);
    });

    testWidgets('the page fits at 320 px and 200 %', (tester) async {
      setScreen(tester, width: 320, scale: 2);
      shelf.kept['nairobi'] = 18860805;
      final records = await open(tester, at: Routes.offlineMaps);
      expectTextFits(tester, reason: 'page');
      await tester.tap(find.text('Nairobi'));
      await tester.pumpAndSettle();
      // The sheet lies over the page's own words, so only overflow counts.
      expect(find.text('Delete map'), findsOneWidget);
      await closeReal(tester, records);
    });

    group('OpenStreetMap', () {
      late bool works;
      late bool hangs;
      late int asked;
      setUp(() {
        works = true;
        hangs = false;
        asked = 0;
        shelf
          ..kept['nairobi'] = 1
          ..all = true;
      });
      // The smallest picture there is.
      final picture = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9Q'
        'DwADhgGAWjR9awAAAABJRU5ErkJggg==',
      );
      http.Client internet() => MockClient((request) async {
        asked++;
        expect(request.url.host, 'tile.openstreetmap.org');
        expect(request.headers.toString(), contains('Resow ('));
        if (hangs) await Future<void>.delayed(const Duration(minutes: 2));
        if (!works) throw http.ClientException('no internet');
        return http.Response.bytes(picture, 200);
      });
      const needs = 'The map picture needs internet.';

      Future<DriftRecords> look(WidgetTester tester) async {
        setScreen(tester);
        // Pictures from the test before.
        imageCache
          ..clear()
          ..clearLiveImages();
        final records = await open(
          tester,
          source: MapSource.openStreetMap,
          internet: internet,
        );
        // The answers come after the last frame.
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();
        return records;
      }

      testWidgets(
        'is the map while it answers, also in a county that is here',
        (tester) async {
          final records = await look(tester);
          expect(asked, greaterThan(0));
          expect(find.byType(TileLayer), findsOneWidget);
          expect(find.byKey(_drawn), findsNothing);
          await closeReal(tester, records);
        },
      );

      testWidgets('gives way without internet, and comes back with it', (
        tester,
      ) async {
        works = false;
        final records = await look(tester);
        expect(find.byKey(_drawn), findsOneWidget);
        expect(find.byType(TileLayer), findsNothing);
        expect(find.text(needs), findsNothing);
        expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
        // Asks for one picture now and then, not for all of them.
        asked = 0;
        await tester.pump(const Duration(seconds: 16));
        await tester.pumpAndSettle();
        expect(asked, 1);
        expect(find.byKey(_drawn), findsOneWidget);
        works = true;
        await tester.pump(const Duration(seconds: 16));
        await tester.pumpAndSettle();
        expect(find.byKey(_drawn), findsNothing);
        expect(find.byType(TileLayer), findsOneWidget);
        await closeReal(tester, records);
      });

      testWidgets('nothing is asked while another tab shows', (tester) async {
        works = false;
        final records = await look(tester);
        await tester.tap(find.text('Today').last);
        await tester.pumpAndSettle();
        asked = 0;
        await tester.pump(const Duration(seconds: 40));
        expect(asked, 0);
        await closeReal(tester, records);
      });

      testWidgets('gives way when it takes too long', (tester) async {
        hangs = true;
        final records = await look(tester);
        expect(find.byKey(_drawn), findsNothing);
        await tester.pump(const Duration(seconds: 7));
        await tester.pump();
        expect(find.byKey(_drawn), findsOneWidget);
        await closeReal(tester, records);
        await tester.pump(const Duration(minutes: 5));
      });

      testWidgets('says that it needs internet where no map is here', (
        tester,
      ) async {
        works = false;
        shelf.all = false;
        final records = await look(tester);
        expect(find.byKey(_drawn), findsNothing);
        expect(find.byType(TileLayer), findsOneWidget);
        expect(find.text(needs), findsOneWidget);
        await closeReal(tester, records);
      });
    });

    testWidgets('where maps cannot be kept nothing about them shows', (
      tester,
    ) async {
      setScreen(tester);
      final records = await open(tester, at: Routes.more, off: true);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Offline maps'), findsNothing);
      await closeReal(tester, records);
    });
  });
}

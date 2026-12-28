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
import 'package:resow/features/map/map_source.dart';
import 'package:resow/features/map/offline/county.dart';
import 'package:resow/features/map/offline/map_look.dart';
import 'package:resow/features/map/offline/map_shelf.dart';
import 'package:resow/features/map/offline/map_shelf_native.dart';
import 'package:resow/features/map/offline/offline_maps.dart';

import '../widgets/devices.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';

/// Answers at once, without files or internet.
class _FakeShelf implements MapShelf {
  final kept = <String, int>{};
  final fetched = <String>[];
  var wifi = false;
  var broken = false;
  var all = false;
  @override
  var opened = false;

  @override
  Future<Map<String, int>> open() async {
    opened = true;
    return {...kept};
  }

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
      const SizedBox.shrink();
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
    setUp(() => shelf = _FakeShelf());

    // One in Nairobi, so that the page for choosing a place opens there.
    late FakeFinder finder;
    setUp(
      () => finder = FakeFinder()
        ..yes = true
        ..place = const Place(-1.2864, 36.8172, metres: 8),
    );

    Future<DriftRecords> open(
      WidgetTester tester, {
      String at = Routes.map,
      MapSource? source,
      bool off = false,
    }) => pumpReal(
      tester,
      at: at,
      seed: (records) async {
        await records.addPerson(const PersonDetails(name: 'Mary Wanjiru'));
        await records.saveSetting('place.answer', 'yes');
      },
      overrides: [
        placeFinderProvider.overrideWithValue(finder),
        mapSourceProvider.overrideWithValue(source),
        if (!off) mapShelfProvider.overrideWithValue(shelf),
      ],
    );

    Future<void> pin(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel('Add location'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(FlutterMap).last, const Offset(-20, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add location'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mary Wanjiru'));
      // The words of the county list come from a file.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a pin offers its county once, and downloads it', (
      tester,
    ) async {
      setScreen(tester);
      final records = await open(tester);
      await pin(tester);
      expect(find.text('Keep the Nairobi map?'), findsOneWidget);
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
      await closeReal(tester, records);
    });

    testWidgets('Don’t ask again says where it still is', (tester) async {
      setScreen(tester);
      final records = await open(tester);
      await pin(tester);
      await tester.tap(find.text('Don’t ask again'));
      await tester.pumpAndSettle();
      expect(find.text('You can still download maps in More'), findsOneWidget);
      expect(await records.readSetting('maps.never'), 'yes');
      expect(shelf.fetched, isEmpty);
      await closeReal(tester, records);
    });

    testWidgets('Wait for Wi-Fi waits, and is remembered', (tester) async {
      setScreen(tester);
      final records = await open(tester);
      await pin(tester);
      await tester.tap(find.text('Wait for Wi-Fi'));
      await tester.pumpAndSettle();
      expect(shelf.fetched, isEmpty);
      expect(await records.readSetting('maps.waiting'), 'nairobi');
      await closeReal(tester, records);
    });

    testWidgets('one that waited comes when the app opens on Wi-Fi', (
      tester,
    ) async {
      setScreen(tester);
      shelf.wifi = true;
      final records = await pumpReal(
        tester,
        at: Routes.offlineMaps,
        seed: (r) => r.saveSetting('maps.waiting', 'kisumu'),
        overrides: [mapShelfProvider.overrideWithValue(shelf)],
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

    testWidgets('OpenStreetMap is asked only where a map is missing', (
      tester,
    ) async {
      setScreen(tester);
      shelf.all = true;
      final records = await open(tester, source: MapSource.openStreetMap);
      expect(find.byType(TileLayer), findsNothing);
      await closeReal(tester, records);
      shelf.all = false;
      final again = await open(tester, source: MapSource.openStreetMap);
      expect(find.byType(TileLayer), findsOneWidget);
      await closeReal(tester, again);
    });

    testWidgets('with the switch off nothing about it shows', (tester) async {
      setScreen(tester);
      final records = await open(tester, at: Routes.more, off: true);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Offline maps'), findsNothing);
      await closeReal(tester, records);
    });
  });
}

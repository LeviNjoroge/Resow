// Films the downloaded county map, drawn by the app's own code from a real county file, with no internet.
// Only the Android app has it, so a browser cannot film it. Run by scripts/offline-map.mjs, from app/test/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart' show DisabledMapCachingProvider;
import 'package:flutter_map_vector_tiles/src/render/label_painter.dart'
    show LabelPainter;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/device/place_finder.dart';
import 'package:resow/core/routing/routes.dart';
import 'package:resow/core/theme/appearance.dart';
import 'package:resow/features/map/map_cache.dart';
import 'package:resow/features/map/map_source.dart';
import 'package:resow/features/map/offline/map_shelf_native.dart';
import 'package:resow/features/map/offline/offline_maps.dart';
import 'package:resow/features/map/tile_client.dart';

import 'widgets/devices.dart';
import 'widgets/harness.dart';
import 'widgets/real_app.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
    // The one on a phone is not here. This small one has the leaf.
    await (FontLoader('Noto Color Emoji')
          ..addFont(rootBundle.load('assets/fonts/ResowEmoji.ttf')))
        .load();
    LabelPainter.debugFontFamilies = const ['Inter'];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
          (_) async => null,
        );
  });
  testWidgets('the county map without internet', (tester) async {
    final out = Platform.environment['OUT']!;
    setScreen(tester);
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1170, 2532);
    final shelf = FileMapShelf(
      Uri.parse('https://x.invalid/'),
      folder: () async => Directory(Platform.environment['MAPS']!),
    );
    await tester.runAsync(shelf.open);
    const lat = -1.29602, lng = 36.79577;
    final records = await pumpReal(
      tester,
      at: Routes.map,
      mode: AppearanceMode.light,
      seed: (r) => r.addPerson(
        const PersonDetails(
          name: 'Anna the tailor',
          pin: (latitude: lat, longitude: lng),
        ),
      ),
      overrides: [
        placeFinderProvider.overrideWithValue(
          FakeFinder(yes: true, place: const Place(lat - .0006, lng, metres: 8)),
        ),
        mapCacheProvider.overrideWithValue(const DisabledMapCachingProvider()),
        mapSourceProvider.overrideWithValue(MapSource.openStreetMap),
        tileInternetProvider.overrideWithValue(
          () => MockClient((_) async => throw http.ClientException('off')),
        ),
        mapShelfProvider.overrideWithValue(shelf),
      ],
    );
    Future<void> wait(int times, int ms) async {
      for (var i = 0; i < times; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(Duration(milliseconds: ms)),
        );
        await tester.pump(Duration(milliseconds: ms));
      }
    }

    var n = 0;
    Future<void> picture() => tester.runAsync(() async {
      final view = tester.binding.renderViews.first;
      final image = await (view.debugLayer! as OffsetLayer).toImage(
        view.paintBounds,
      );
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$out/${n++}.png').writeAsBytesSync(png!.buffer.asUint8List());
      image.dispose();
    });

    await wait(50, 80);
    // A slow drag, as a finger does it, that rests before it lets go.
    const steps = 45;
    // It starts beside the pin. The first pixels only tell a drag from a tap.
    const from = Offset(120, 420);
    final finger = await tester.startGesture(from - const Offset(0, 40));
    await wait(1, 33);
    await finger.moveTo(from - const Offset(0, 20));
    await wait(1, 33);
    await finger.moveTo(from);
    await wait(20, 40);
    n = 0;
    await picture();
    for (var i = 1; i <= steps; i++) {
      final k = i / steps, e = k * k * (3 - 2 * k);
      await finger.moveTo(from + Offset(60 * e, 110 * e));
      // Street names fade by the real clock, which runs on while a picture is
      // taken. On a phone they stay while the map moves.
      await wait(12, 40);
      await picture();
    }
    await wait(6, 33);
    await finger.up();
    await closeReal(tester, records);
  });
}

import 'dart:io';

import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/short_name.dart';
import 'package:resow/core/theme/appearance.dart';
import 'package:resow/core/theme/look.dart';
import 'package:resow/core/theme/palette.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/features/counting.dart';
import 'package:resow/features/more/document_page.dart';
import 'package:resow/features/more/document_text.dart';
import 'package:resow/features/web_app/web_host.dart';

import '../widgets/harness.dart';
import '../widgets/real_app.dart';
import 'safety_support.dart';

void main() {
  setUpAll(() async {
    await loadFonts();
    // Appearance fetches these itself, which must not outlive a test.
    await Future.wait(FontChoice.values.map(loadFont));
  });
  setUp(
    () => PackageInfo.setMockInitialValues(
      appName: 'Resow',
      packageName: 'tech.lensor.resow',
      version: '1.2.3',
      buildNumber: '4',
      buildSignature: '',
    ),
  );

  test('the documents in the app are the ones in legal/, word for word', () {
    final files = Directory('assets/legal').listSync().cast<File>();
    expect(files, hasLength(4));
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      expect(
        file.readAsBytesSync(),
        File('../legal/$name').readAsBytesSync(),
        reason: '$name changed. Copy it from legal/ again.',
      );
    }
  });

  test('every word of the documents reaches the screen', () {
    String plain(String text) => text
        .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]+\)'), (m) => m[1]!)
        .replaceAll(RegExp(r'[#*|\s-]'), '');
    for (final file in Directory('assets/legal').listSync().cast<File>()) {
      final source = file.readAsStringSync();
      var labels = <String>[];
      final shown = StringBuffer();
      for (final block in readMarkdown(source)) {
        if (block.labels.isNotEmpty && block.labels != labels) {
          labels = block.labels;
          shown.write(labels.join());
        }
        shown.write(block.text);
      }
      expect(plain('$shown'), plain(source), reason: file.path);
    }
  });

  test('a first name is used only when it is clearly one', () {
    expect(shortName('Mary Wanjiru'), 'Mary');
    expect(shortName('Blue gate'), 'Blue gate');
    expect(shortName('Mama Otieno'), 'Mama Otieno');
    expect(shortName('Blue gate, past the kiosk'), 'Blue gate');
    expect(shortName('Ruth'), 'Ruth');
  });

  test('how long ago, by the calendar', () {
    final now = DateTime(2026, 12, 27, 0, 30);
    expect(lastBackup(null, now), 'Never');
    expect(lastBackup(DateTime(2026, 12, 26, 23, 59), now), 'Yesterday');
    expect(lastBackup(DateTime(2026, 12, 24, 1).toUtc(), now), '3 days ago');
  });

  testWidgets('More counts this month and opens every page', (tester) async {
    setScreen(tester, height: 1000);
    final records = await pumpReal(
      tester,
      at: '/more',
      seed: (records) async {
        final id = await records.addPerson(const PersonDetails(name: 'Ruth'));
        for (final outcome in VisitOutcome.values) {
          await records.logVisit(NewVisit(personId: id, outcome: outcome));
        }
        await records.rememberBackup();
      },
    );
    expect(find.text('December'), findsOneWidget);
    expect(find.text('1\u00A0visit, 0\u00A0Bible studies'), findsOneWidget);
    expect(find.text('Today'), findsNWidgets(2)); // The tab, and Back up.
    expect(find.text('Paste a share link'), findsNothing);
    for (final (row, title) in [
      ('Appearance', 'Rounded'),
      ('Help', 'Move to a new phone'),
      ('About', '1.2.3'),
      ('App lock', 'Fingerprint'),
    ]) {
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      if (row != 'App lock') expect(find.text(title), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Back to More'));
      await tester.pumpAndSettle();
    }
    await closeReal(tester, records);
  });

  testWidgets('Appearance applies at once and is kept', (tester) async {
    setScreen(tester);
    await pumpApp(tester, at: '/more/appearance');
    final context = tester.element(find.byType(LargeTitle));
    final store = ProviderScope.containerOf(context)
        .read(appearanceStoreProvider);

    await tester.tap(find.bySemanticsLabel('Blue'));
    await tester.tap(find.text('Dark'));
    await tester.tap(find.text('Classic'));
    // Fonts load outside the test's own clock.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(
      store.saved,
      const Appearance(
        mode: AppearanceMode.dark,
        colour: ColourTheme.blue,
        font: FontChoice.classic,
      ),
    );
    expect(find.text('Blue'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });

  testWidgets('the privacy policy opens, with its links', (tester) async {
    setScreen(tester);
    final opened = <Uri>[];
    await pumpApp(
      tester,
      at: '/more/about/privacy',
      overrides: [
        openAddressProvider.overrideWithValue((address) async {
          opened.add(address);
          return true;
        }),
      ],
    );
    expect(find.text('Resow privacy policy'), findsOneWidget);
    final link = find.text('Office of the Data Protection Commissioner');
    await tester.scrollUntilVisible(link, 400, maxScrolls: 100);
    await tester.tap(link);
    expect(opened.single.host, 'www.odpc.go.ke');

    await tester.scrollUntilVisible(find.text('this page'), 400);
    await tester.tap(find.text('this page'));
    await tester.pumpAndSettle();
    expect(find.text('If someone saved your details in Resow'), findsOneWidget);
  });

  testWidgets('licences include the fonts and icons', (tester) async {
    setScreen(tester);
    await pumpApp(tester, at: '/more/about/licences');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nunito'));
    await tester.pumpAndSettle();
    expect(find.textContaining('SIL OPEN FONT LICENSE'), findsWidgets);
  });

  testWidgets('everything fits at 320 wide with large text', (tester) async {
    // A read that an earlier test left unfinished would never end here.
    rootBundle.clear();
    final handle = tester.ensureSemantics();
    for (final at in [
      '/more',
      '/more/appearance',
      '/more/help',
      '/more/about',
      '/more/about/privacy',
      '/more/about/terms',
      '/more/about/notices',
      '/more/about/contact',
      '/more/lock',
    ]) {
      await expectFits(
        tester,
        (font) async {
          await pumpApp(
            tester,
            at: at,
            font: font,
            overrides: [webHostProvider.overrideWithValue(FakeWeb())],
          );
          if (!at.startsWith('/more/about/')) return;
          // Never measure an empty page.
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pumpAndSettle();
          expect(find.byType(BlockView), findsWidgets, reason: at);
        },
        reason: at,
        // Tall enough to look at every line of a document.
        height: at.startsWith('/more/about/') ? 40000 : 640,
      );
    }
    handle.dispose();
  });
}

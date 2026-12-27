import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resow/app.dart';
import 'package:resow/core/data/memory_records.dart';
import 'package:resow/core/data/records_repository.dart';
import 'package:resow/core/theme/appearance.dart';
import 'package:resow/core/theme/look.dart';
import 'package:resow/core/theme/palette.dart';
import 'package:resow/core/theme/palettes.g.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/core/widgets/rs_tab_bar.dart';
import 'package:resow/features/records.dart';

/// Sunday 27 December 2026, 1:00 pm, as in the drawings.
DateTime testNow() => DateTime(2026, 12, 27, 13);

Future<void> loadFonts() async {
  const files = {
    'Inter': 'Inter',
    'Nunito': 'Nunito',
    'Source Serif 4': 'SourceSerif4',
    'Atkinson Hyperlegible Next': 'AtkinsonHyperlegibleNext',
  };
  for (final MapEntry(key: family, value: file) in files.entries) {
    final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

void setScreen(
  WidgetTester tester, {
  double width = 390,
  double height = 844,
  double scale = 1,
  bool clock24 = false,
}) {
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  tester.platformDispatcher
    // The text size last: only that one tells the framework to look again.
    ..alwaysUse24HourFormatTestValue = clock24
    ..textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

Future<void> pumpApp(
  WidgetTester tester, {
  RecordsRepository? records,
  Future<RecordsRepository> Function()? open,
  FontChoice font = FontChoice.modern,
  AppearanceMode mode = AppearanceMode.light,
  String at = '/',
  DateTime Function() now = testNow,
  bool settle = true,
  List<Override> overrides = const [],
}) async {
  final repository = records ?? MemoryRecords.sample(now: now);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        clockProvider.overrideWithValue(now),
        openRecordsProvider.overrideWithValue(open ?? () async => repository),
        appearanceStoreProvider.overrideWithValue(
          MemoryAppearanceStore(Appearance(font: font, mode: mode)),
        ),
        ...overrides,
      ],
      child: ResowApp(initialLocation: at),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// One widget on its own, in green and light.
Future<void> pumpPart(
  WidgetTester tester,
  Widget child, {
  FontChoice font = FontChoice.modern,
  double scale = 1,
}) => tester.pumpWidget(
  Directionality(
    textDirection: TextDirection.ltr,
    child: MediaQuery(
      data: const MediaQueryData(),
      child: Look(
        palette: palettes[ColourTheme.green]!.light,
        font: font,
        scaler: TextScaler.linear(scale),
        child: Center(child: child),
      ),
    ),
  ),
);

/// Addresses, and the one long name in the legal pages.
final _long = RegExp(r'\.|^OpenStreetMap');

/// Every word on the screen is whole, on one line and inside the edges; no two
/// pieces of text touch. Overflow itself already fails a widget test.
///
/// [shrunk] are button words that are wider than the phone at this text size.
/// They never wrap, so they are drawn smaller.
void expectTextFits(
  WidgetTester tester, {
  required String reason,
  Set<String> shrunk = const {},
}) {
  final width = tester.view.physicalSize.width;
  // A link inside a sentence belongs to it, so it may touch it.
  final placed = <(String, Rect)>[];
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    if (!paragraph.attached || !paragraph.hasSize) continue;
    final text = paragraph.text.toPlainText();
    final rect = MatrixUtils.transformRect(
      paragraph.getTransformTo(null),
      Offset.zero & paragraph.size,
    );
    expect(rect.left, greaterThanOrEqualTo(-0.01), reason: '$reason: $text');
    expect(
      rect.right,
      lessThanOrEqualTo(width + 0.01),
      reason: '$reason: $text',
    );
    if (!shrunk.contains(text)) {
      expect(
        rect.width,
        closeTo(paragraph.size.width, 0.5),
        reason: '$reason: "$text" was shrunk',
      );
    }
    for (final word in RegExp(r'[^\s\u00A0\u2060\uFFFC]+').allMatches(text)) {
      final boxes = paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: word.start, extentOffset: word.end),
            boxHeightStyle: ui.BoxHeightStyle.max,
          )
          .toList();
      final tops = boxes.map((box) => box.top.round()).toSet();
      // Wider than the line even alone, so it has to break.
      final whole = boxes.fold(0.0, (sum, box) => sum + box.right - box.left);
      if (word[0]!.contains(_long) && whole > paragraph.constraints.maxWidth) {
        continue;
      }
      expect(tops, hasLength(1), reason: '$reason: "${word[0]}" is split');
    }
    if (element.findAncestorWidgetOfExactType<RichText>() == null) {
      placed.add((text, rect));
    }
  }
  for (var i = 0; i < placed.length; i++) {
    for (var j = i + 1; j < placed.length; j++) {
      final overlap = placed[i].$2.deflate(0.5).overlaps(placed[j].$2);
      // Content scrolls under the tab bar, so compare like with like.
      final tab = find.descendant(
        of: find.byType(RsTabBar),
        matching: find.byType(RichText),
      );
      final tabs = {
        for (final e in tab.evaluate())
          (e.renderObject! as RenderParagraph).text.toPlainText(),
      };
      if (tabs.contains(placed[i].$1) != tabs.contains(placed[j].$1)) continue;
      expect(
        overlap,
        isFalse,
        reason: '$reason: "${placed[i].$1}" touches "${placed[j].$1}"',
      );
    }
  }
}

Future<void> expectReachable(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}

/// Opens [route] as a link would, on top of nothing.
void goTo(WidgetTester tester, String route) =>
    GoRouter.of(tester.element(find.byType(RichText).first)).go(route);

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/theme/type.dart';

import '../widgets/harness.dart';

const double2 = TextScaler.linear(2);

double? opsz(TextStyle s) => s.fontVariations?.single.value;

Future<List<int>> draw(String text, TextStyle style) async {
  final recorder = ui.PictureRecorder();
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: style.copyWith(color: const Color(0xFF000000)),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(Canvas(recorder), Offset.zero);
  final image = await recorder.endRecording().toImage(500, 60);
  final data = await image.toByteData();
  return data!.buffer.asUint8List();
}

double wide(TextStyle style) => (TextPainter(
  text: TextSpan(text: 'Mary Wanjiru', style: style),
  textDirection: TextDirection.ltr,
)..layout()).width;

void main() {
  setUpAll(loadFonts);

  test('weights and spacing are those in the design system README', () {
    const expected = {
      FontChoice.modern: (700, 600, 500, -0.022, -0.012),
      FontChoice.rounded: (800, 700, 600, -0.012, 0.0),
      FontChoice.classic: (700, 600, 500, -0.016, -0.004),
      FontChoice.easy: (700, 600, 500, -0.012, 0.0),
    };
    for (final MapEntry(key: font, value: v) in expected.entries) {
      TextStyle at(TextRole r) => resolveType(font, r, TextScaler.noScaling);
      expect(at(TextRole.largeTitle).fontWeight!.value, v.$1);
      expect(at(TextRole.title).fontWeight!.value, v.$2);
      expect(at(TextRole.button).fontWeight!.value, v.$2);
      expect(at(TextRole.small).fontWeight!.value, v.$3);
      expect(at(TextRole.body).fontWeight!.value, 400);
      expect(at(TextRole.largeTitle).letterSpacing, closeTo(v.$4 * 32, 1e-9));
      expect(at(TextRole.title).letterSpacing, closeTo(v.$5 * 20, 1e-9));
    }
  });

  test('size, spacing and optical size follow the reader, up to the cap', () {
    final large = resolveType(FontChoice.modern, TextRole.largeTitle, double2);
    expect(large.fontSize, 48);
    expect(large.letterSpacing, closeTo(-0.022 * 48, 1e-9));
    expect(opsz(large), 32);
    final title = resolveType(FontChoice.classic, TextRole.title, double2);
    expect(title.fontSize, 40);
    expect(opsz(title), 40);
    expect(
      opsz(resolveType(FontChoice.modern, TextRole.tab, TextScaler.noScaling)),
      14,
    );
    expect(resolveType(FontChoice.modern, TextRole.tab, double2).fontSize, 16);
    expect(resolveType(FontChoice.modern, TextRole.day, double2).fontSize, 22);
    expect(resolveType(FontChoice.modern, TextRole.body, double2).fontSize, 34);
  });

  test('optical size changes the drawing of a title', () async {
    for (final font in [FontChoice.modern, FontChoice.classic]) {
      final style = resolveType(
        font,
        TextRole.largeTitle,
        TextScaler.noScaling,
      );
      TextStyle at(double v) =>
          style.copyWith(fontVariations: [FontVariation('opsz', v)]);
      final small = await draw('Mary Wanjiru', at(14));
      final big = await draw('Mary Wanjiru', at(32));
      expect(small, isNot(orderedEquals(big)), reason: font.name);
      expect(wide(at(14)), isNot(closeTo(wide(at(32)), 1)), reason: font.name);
    }
  });

  test('FontWeight alone moves the weight axis of every font', () {
    for (final font in FontChoice.values) {
      final style = resolveType(font, TextRole.body, TextScaler.noScaling);
      expect(
        wide(style.copyWith(fontWeight: FontWeight.w700)),
        greaterThan(wide(style) + 1),
        reason: font.name,
      );
    }
  });

  test('no widget names a font', () {
    final names = RegExp("fontFamily: '|'Inter'|'Nunito'|Serif|Atkinson");
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || file.path.endsWith('theme/type.dart')) continue;
      expect(
        names.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });
}

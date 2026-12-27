import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/theme/palette.dart';
import 'package:resow/core/theme/palettes.g.dart';

import '../../tool/generate_palettes.dart' as tool;

Map<String, Color> byName(Palette p) => {
  'ground': p.ground,
  'surface': p.surface,
  'ink': p.ink,
  'ink-soft': p.inkSoft,
  'line': p.line,
  'control': p.control,
  'sprout': p.sprout,
  'surface-tint': p.surfaceTint,
  'accent': p.accent,
  'on-accent': p.onAccent,
  'danger': p.danger,
};

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05, y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  final source = File('../design-system/project/tokens.json')
      .readAsStringSync();
  final tokens = {
    for (final t in jsonDecode(source)['color']['tokens'] as List)
      t['name'] as String: t['value'] as Map<String, dynamic>,
  };
  final all = [
    for (final MapEntry(key: colour, value: pair) in palettes.entries) ...[
      (colour, 'light', pair.light),
      (colour, 'dark', pair.dark),
    ],
  ];

  test('all ten palettes equal tokens.json, and no token is left out', () {
    final used = <String>{};
    expect(all, hasLength(10));
    for (final (colour, mode, palette) in all) {
      for (final MapEntry(key: name, value: value) in byName(palette).entries) {
        final key = colour == ColourTheme.green || name == 'danger'
            ? name
            : '${colour.name}-$name';
        used.add(key);
        expect(
          '#${value.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
          (tokens[key]![mode] as String).toUpperCase(),
          reason: '$key $mode',
        );
      }
    }
    expect(used, tokens.keys.toSet());
  });

  test('the generated file is up to date', () {
    String plain(String s) => s.replaceAll(RegExp(r'[\s,]'), '');
    expect(
      plain(File('lib/core/theme/palettes.g.dart').readAsStringSync()),
      plain(tool.generate(source)),
    );
  });

  test('text and controls are readable in all ten', () {
    for (final (colour, mode, p) in all) {
      final where = '${colour.name} $mode';
      for (final behind in [p.ground, p.surface, p.surfaceTint]) {
        for (final text in [p.ink, p.inkSoft, p.accent]) {
          expect(contrast(text, behind), greaterThan(4.5), reason: where);
        }
        expect(contrast(p.control, behind), greaterThan(3), reason: where);
      }
      for (final behind in [p.ground, p.surface]) {
        expect(contrast(p.danger, behind), greaterThan(4.5), reason: where);
      }
      expect(contrast(p.onAccent, p.accent), greaterThan(4.5), reason: where);
      expect(contrast(p.ground, p.ink), greaterThan(4.5), reason: where);
    }
  });
}

import 'dart:io';
import 'dart:typed_data';

import 'package:characters/characters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/theme/emoji.dart';

void main() {
  test('the pictures Resow offers are all in the small font', () {
    final sheet = File('lib/features/people/picture_sheet.dart')
        .readAsStringSync();
    final shown = RegExp(
      r"^  '([^\x00-\x7F]+)': '",
      multiLine: true,
    ).allMatches(sheet).map((match) => match[1]!).toSet();
    expect(shown, hasLength(greaterThan(10)));
    expect(offeredEmoji.characters.toSet(), shown);
    expect(shown.every(isOffered), isTrue);

    final letters = _letters(
      File('assets/fonts/ResowEmoji.ttf').readAsBytesSync(),
    );
    expect(letters, containsAll(offeredEmoji.runes.toSet()));
  });

  test('a longer emoji or a sentence keeps the ordinary fonts', () {
    expect(isOffered('👩🏿'), isFalse);
    expect(isOffered('👩\u200D🌾'), isFalse);
    expect(isOffered('Tea ☕'), isFalse);
    expect(isOffered(''), isFalse);
  });
}

/// The characters in a font's format 12 table.
Set<int> _letters(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  for (var t = 0; t < data.getUint16(4); t++) {
    final entry = 12 + t * 16;
    if (String.fromCharCodes(bytes, entry, entry + 4) != 'cmap') continue;
    final cmap = data.getUint32(entry + 8);
    for (var i = 0; i < data.getUint16(cmap + 2); i++) {
      final table = cmap + data.getUint32(cmap + 4 + i * 8 + 4);
      if (data.getUint16(table) != 12) continue;
      return {
        for (var g = 0; g < data.getUint32(table + 12); g++)
          for (
            var letter = data.getUint32(table + 16 + g * 12);
            letter <= data.getUint32(table + 20 + g * 12);
            letter++
          )
            letter,
      };
    }
  }
  throw StateError('No such table');
}

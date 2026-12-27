import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/device/outside.dart';
import 'package:resow/core/device/picture.dart';
import 'package:resow/features/people/person_words.dart';
import 'package:resow/features/people/picture_sheet.dart';

void main() {
  group('a chosen picture', () {
    testWidgets('becomes small and loses what the camera wrote', (
      tester,
    ) async {
      final photo = image.Image(width: 1600, height: 800)
        ..clear(image.ColorRgb8(200, 40, 40));
      photo.exif.imageIfd['Artist'] = 'Camera owner';
      photo.exif.gpsIfd.setGpsLocation(latitude: -1.3, longitude: 36.8);
      final file = image.encodeJpg(photo);
      expect(image.decodeJpg(file)!.exif.isEmpty, isFalse);

      final small = (await tester.runAsync(() => smallPicture(file)))!;
      final read = image.decodeJpg(small)!;
      expect((read.width, read.height), (512, 256));
      expect(read.exif.isEmpty, isTrue);
      expect(String.fromCharCodes(small), isNot(contains('Camera owner')));
      expect(read.getPixel(10, 10).r, closeTo(200, 6));
    });

    testWidgets('see-through parts become white', (tester) async {
      final file = image.encodePng(
        image.Image(width: 20, height: 40, numChannels: 4),
      );
      final small = (await tester.runAsync(() => smallPicture(file)))!;
      final read = image.decodeJpg(small)!;
      expect((read.width, read.height), (20, 40));
      expect(read.getPixel(5, 5).g, greaterThan(250));
    });

    testWidgets('anything else is refused', (tester) async {
      await tester.runAsync(
        () => expectLater(
          smallPicture(Uint8List.fromList([1, 2, 3])),
          throwsA(isA<NotAPicture>()),
        ),
      );
    });
  });

  test('other apps get a number or a place, and nothing else', () {
    expect('${callAddress('+254 700-000 001')}', 'tel:+254700000001');
    expect('${messageAddress('0700 000 001')}', 'sms:0700000001');
    expect(
      '${directionsAddress(pin: (latitude: -1.3, longitude: 36.8), place: 'x')}',
      'geo:0,0?q=-1.3%2C36.8',
    );
    expect(
      '${directionsAddress(place: 'Green gate & shop')}',
      'geo:0,0?q=Green%20gate%20%26%20shop',
    );
  });

  test('what to call someone in a sentence', () {
    for (final (name, short) in [
      ('Mary Wanjiru', 'Mary'),
      ('Mary, green door', 'Mary'),
      ('Mama Njeri', 'Mama Njeri'),
      ('Mama Njeri at the fruit stall', 'Mama Njeri at the fruit stall'),
      ('Lady with the garden', 'Lady with the garden'),
      ('Mr. Otieno', 'Mr. Otieno'),
      ('Blue gate', 'Blue gate'),
      ('Grace', 'Grace'),
    ]) {
      expect(shortName(name), short);
    }
  });

  test('seeds follow the visits, and are said in words', () {
    PastVisit visit(int day, [VisitOutcome outcome = VisitOutcome.met]) =>
        PastVisit(
          id: '$day',
          happenedAt: DateTime.utc(2026, 12, day),
          timeZone: 'Africa/Nairobi',
          outcome: outcome,
        );
    final seeds = seedsOf([
      visit(9),
      visit(8),
      visit(3, VisitOutcome.notHome),
      visit(2),
      visit(1),
    ], DateTime.utc(2026, 12, 8));
    expect(seeds, [Seed.met, Seed.met, Seed.notHome, Seed.study, Seed.study]);
    expect(
      seedWords(seeds),
      'Met twice, not at home once, then 2 Bible studies',
    );
    expect(seedWords([Seed.study]), '1 Bible study');
  });

  test('the first emoji in what was typed', () {
    expect(firstEmoji('hi 🇰🇪🌿'), '🇰🇪');
    expect(firstEmoji('1️⃣'), '1️⃣');
    expect(firstEmoji('hi 1'), isNull);
  });
}

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/theme/appearance.dart';
import 'package:resow/core/theme/type.dart';

import '../../dev/sample_people.dart';
import 'harness.dart';

/// The app on a real database in memory. [seed] fills it first, after the
/// invented people of the trial when [sample] is set.
Future<DriftRecords> pumpReal(
  WidgetTester tester, {
  String at = '/',
  Future<void> Function(DriftRecords records)? seed,
  DateTime Function() now = testNow,
  bool sample = false,
  FontChoice font = FontChoice.modern,
  AppearanceMode mode = AppearanceMode.light,
  List<Override> overrides = const [],
}) async {
  final db = ResowDatabase(NativeDatabase.memory());
  DateTime? sampleTime;
  final records = DriftRecords(
    db,
    now: () => sampleTime ?? now(),
    timeZone: () async => 'Africa/Nairobi',
  );
  if (sample) {
    await addSamplePeople(
      records,
      db,
      now: now(),
      setClock: (time) => sampleTime = time,
    );
    sampleTime = null;
  }
  await seed?.call(records);
  await pumpApp(
    tester,
    records: records,
    at: at,
    now: now,
    font: font,
    mode: mode,
    overrides: overrides,
  );
  // Timers must be gone before the test framework looks for them.
  addTearDown(records.close);
  return records;
}

/// Call at the end of every test that used [pumpReal].
Future<void> closeReal(WidgetTester tester, DriftRecords records) async {
  await tester.pumpWidget(const SizedBox());
  await records.close();
  await tester.pump(const Duration(seconds: 1));
}

// The real app with the real records, plus invented people the first time it
// opens, so that every screen has something to show. Never shipped.
//
//   flutter build apk -t dev/trial.dart -P trial=true
//   flutter build web -t dev/trial.dart
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resow/app.dart';
import 'package:resow/core/data/database/open_native.dart'
    if (dart.library.js_interop) 'package:resow/core/data/database/open_web.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/open_records.dart';
import 'package:resow/core/reminders/make_reminder_device.dart';
import 'package:resow/core/reminders/reminders.dart';
import 'package:resow/features/records.dart';

import 'sample_people.dart';

Future<LocalRecords> _open() async {
  DateTime? sampleTime;
  final db = await openDatabase();
  final records = DriftRecords(
    db,
    now: () => sampleTime ?? DateTime.now(),
    timeZone: phoneTimeZone,
  );
  final lifecycle = AppLifecycleListener(onResume: records.checkDay);
  records.onClose(lifecycle.dispose);
  if ((await records.watchPeople().first).isEmpty) {
    await addSamplePeople(
      records,
      db,
      now: DateTime.now(),
      setClock: (time) => sampleTime = time,
    );
    sampleTime = null;
  }
  return records;
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        openRecordsProvider.overrideWithValue(_open),
        reminderDeviceProvider.overrideWithValue(makeReminderDevice()),
      ],
      child: const ResowApp(),
    ),
  );
}

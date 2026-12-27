import 'package:flutter/widgets.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

import 'database/open_native.dart'
    if (dart.library.js_interop) 'database/open_web.dart';
import 'drift_records.dart';
import 'people_repository.dart';

export 'data_errors.dart' show OpenProblem, RecordsUnavailable;
export 'people_repository.dart';
export 'records_repository.dart';

/// Opens the records on this phone, or in this browser. Call it once, after
/// `WidgetsFlutterBinding.ensureInitialized()`, and only from the app's main
/// isolate.
///
/// Throws [RecordsUnavailable], and never deletes or replaces records.
Future<LocalRecords> openRecords({
  DateTime Function() now = DateTime.now,
  Future<String> Function() timeZone = phoneTimeZone,
}) async {
  final records = DriftRecords(
    await openDatabase(),
    now: now,
    timeZone: timeZone,
  );
  // The day may have changed while the phone slept.
  final lifecycle = AppLifecycleListener(onResume: records.checkDay);
  records.onClose(lifecycle.dispose);
  return records;
}

/// The phone's IANA time zone, such as `Africa/Nairobi`.
Future<String> phoneTimeZone() async =>
    (await FlutterTimezone.getLocalTimezone()).identifier;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/data/open_records.dart';
import 'core/reminders/make_reminder_device.dart';
import 'core/reminders/reminders.dart';
import 'features/records.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      // A failure is shown with "Try again", not retried behind the scenes.
      retry: (_, _) => null,
      overrides: [
        openRecordsProvider.overrideWithValue(openRecords),
        reminderDeviceProvider.overrideWithValue(makeReminderDevice()),
      ],
      child: const ResowApp(),
    ),
  );
}

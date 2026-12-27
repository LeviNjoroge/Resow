import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/data/open_records.dart';
import 'features/records.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      // A failure is shown with "Try again", not retried behind the scenes.
      retry: (_, _) => null,
      overrides: [openRecordsProvider.overrideWithValue(openRecords)],
      child: const ResowApp(),
    ),
  );
}

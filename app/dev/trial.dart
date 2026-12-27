// The real app with the real records, plus a few invented people the first time
// it opens, because adding a person is not built yet. Never shipped.
//
//   flutter build apk -t dev/trial.dart -P trial=true
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resow/app.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/open_records.dart';
import 'package:resow/features/records.dart';

Future<LocalRecords> _open() async {
  final records = await openRecords();
  if ((await records.watchPeople().first).isNotEmpty) return records;
  final now = DateTime.now();
  LocalSlot at(int days, int hour, int minute) =>
      LocalSlot.of(DateTime(now.year, now.month, now.day + days, hour, minute));
  Future<void> add(
    String name,
    String said,
    String next,
    LocalSlot slot,
  ) async {
    final id = await records.addPerson(PersonDetails(name: name));
    await records.logVisit(
      NewVisit(
        personId: id,
        outcome: VisitOutcome.met,
        discussed: said,
        nextTopic: next,
        next: slot,
      ),
    );
  }

  await add(
    'Mary Wanjiru',
    'Read Psalm 37 together.',
    'Pick up at why we can trust the Bible.',
    at(0, 14, 0),
  );
  await add(
    'Grace Achieng',
    'Nervous about a job interview.',
    'Ask how the interview went.',
    at(0, 16, 30),
  );
  await add('Peter Otieno', 'Short talk at the gate.', '', at(-5, 17, 0));
  return records;
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [openRecordsProvider.overrideWithValue(_open)],
      child: const ResowApp(),
    ),
  );
}

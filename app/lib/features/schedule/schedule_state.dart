import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/plans.dart';
import '../records.dart';

/// A year and a month.
typedef Month = (int, int);

final monthProvider = StreamProvider.autoDispose.family<MonthView, Month>((
  ref,
  month,
) async* {
  final records = await ref.watch(localRecordsProvider.future);
  yield* records.watchMonth(month.$1, month.$2);
});

/// The month in three numbers, for More and Summary.
final monthSummaryProvider = StreamProvider.autoDispose
    .family<MonthSummary, Month>((ref, month) async* {
      final records = await ref.watch(localRecordsProvider.future);
      yield* records.watchSummary(month.$1, month.$2);
    });

final pioneerProvider = StreamProvider<PioneerSetting>((ref) async* {
  final records = await ref.watch(localRecordsProvider.future);
  yield* records.watchPioneer();
});

/// "31", "31.5" or "31.25".
String hoursNumber(int minutes) {
  final text = (minutes / 60).toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// "2 hours 30 minutes".
String hoursWords(int minutes) {
  final (hours, rest) = (minutes ~/ 60, minutes % 60);
  return [
    if (hours > 0 || rest == 0) '$hours\u00A0hour${hours == 1 ? '' : 's'}',
    if (rest > 0) '$rest\u00A0minutes',
  ].join(' ');
}

/// `YYYY-MM-DD`, as in the records and in `Routes.hours`.
String dateText(DateTime day) => day.toIso8601String().substring(0, 10);

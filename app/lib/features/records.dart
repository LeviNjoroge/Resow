import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/data/data_errors.dart';
import '../core/data/drift_records.dart';
import '../core/data/models.dart';
import '../core/data/records_repository.dart';

/// How to open the records. Set once in `main`.
final openRecordsProvider = Provider<Future<RecordsRepository> Function()>(
  (ref) => throw UnimplementedError('Override openRecordsProvider'),
);

/// The clock, so previews and tests can stand still.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Opened after the first frame has been asked for, so a slow or broken
/// database never leaves a blank screen.
final recordsProvider = FutureProvider<RecordsRepository>((ref) async {
  final records = await ref.watch(openRecordsProvider)();
  ref.onDispose(records.close);
  return records;
});

/// Why the records did not open, in words, and whether trying again can help.
final recordsProblemProvider = Provider<({String words, bool retry})>((ref) {
  final error = ref.watch(recordsProvider).error;
  final problem = error is RecordsUnavailable
      ? error.problem
      : OpenProblem.unknown;
  return switch (problem) {
    OpenProblem.keyMissing => (
      words:
          'Your records are still on this phone, but the phone has lost the '
          'key that opens them. Nothing was deleted.',
      retry: false,
    ),
    OpenProblem.newerVersion => (
      words:
          'These records were saved by a newer version of Resow. Update the '
          'app to open them. Nothing was deleted.',
      retry: false,
    ),
    OpenProblem.storageFull => (
      words:
          'Your records could not be opened because the phone is full. Free '
          'some space, then try again.',
      retry: true,
    ),
    OpenProblem.notKept => (
      words:
          'This browser would forget your records when you close it, so Resow '
          'will not keep any here. If this is a private window, open Resow in '
          'a normal one.',
      retry: false,
    ),
    OpenProblem.openElsewhere => (
      words: 'Resow is open in another tab. Close that tab, then try again.',
      retry: true,
    ),
    OpenProblem.keyUnavailable ||
    OpenProblem.cannotUnlock ||
    OpenProblem.notEncrypted ||
    OpenProblem.unknown => (
      words: 'Your records could not be opened.',
      retry: true,
    ),
  };
});

final todayProvider = StreamProvider<TodayView>((ref) async* {
  final records = await ref.watch(recordsProvider.future);
  yield* records.watchToday();
});

/// Everything the records can do. Only Today and Log visit run on the smaller
/// [recordsProvider], so that they can be tested without a database.
final localRecordsProvider = FutureProvider<DriftRecords>(
  (ref) async => await ref.watch(recordsProvider.future) as DriftRecords,
);

final logContextProvider = FutureProvider.autoDispose
    .family<LogContext?, String>((ref, personId) async {
      final records = await ref.watch(recordsProvider.future);
      return records.logContext(personId);
    });

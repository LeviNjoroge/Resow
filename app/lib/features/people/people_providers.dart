import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/data/person_records.dart';
import '../records.dart';

Stream<T> _watch<T>(Ref ref, Stream<T> Function(DriftRecords) read) async* {
  yield* read(await ref.watch(localRecordsProvider.future));
}

/// Everyone who matches a search. Blank finds everyone.
final peopleProvider = StreamProvider.autoDispose
    .family<List<PersonSummary>, String>(
      (ref, search) => _watch(ref, (r) => r.watchPeople(search: search)),
    );

final personProvider = StreamProvider.autoDispose
    .family<PersonWithVisits?, String>(
      (ref, id) => _watch(ref, (r) => r.watchPerson(id)),
    );

final personMoreProvider = StreamProvider.autoDispose
    .family<PersonMore?, String>(
      (ref, id) => _watch(ref, (r) => r.watchPersonMore(id)),
    );

final voiceNotesProvider = StreamProvider.autoDispose
    .family<List<VoiceNote>, String>(
      (ref, id) => _watch(ref, (r) => r.watchVoiceNotes(id)),
    );

final itemsProvider = StreamProvider.autoDispose
    .family<List<VisitItem>, String>(
      (ref, visitId) => _watch(ref, (r) => r.watchItems(visitId)),
    );

final pastItemsProvider = StreamProvider.autoDispose
    .family<List<PastItem>, ({String personId, String visitId})>(
      (ref, at) =>
          _watch(ref, (r) => r.watchPastItems(at.personId, at.visitId)),
    );

/// The bytes of a picture.
final pictureProvider = FutureProvider.autoDispose.family<Uint8List?, String>(
  (ref, name) async =>
      (await ref.watch(localRecordsProvider.future)).readMedia(name),
);

/// Recordings waiting for a visit to be saved. None in previews and tests that
/// have no database.
final draftRecordingsProvider = StreamProvider.autoDispose
    .family<List<DraftRecording>, String>((ref, id) async* {
      final records = await ref.watch(recordsProvider.future);
      yield* records is DriftRecords
          ? records.watchDraftRecordings(id)
          : Stream.value(const <DraftRecording>[]);
    });

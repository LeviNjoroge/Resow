import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show protected;

import '../data_errors.dart';
import '../models.dart';
import '../people_repository.dart';
import 'converters.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    People,
    Visits,
    PlannedVisits,
    Reminders,
    Studies,
    ToolboxItems,
    VisitItems,
    VoiceNotes,
    MinistryDays,
    Covers,
    Shares,
    Settings,
    Drafts,
    DeletedPeople,
  ],
)
class ResowDatabase extends _$ResowDatabase {
  ResowDatabase(super.e);

  /// To change the schema: raise this, run tool/schema.sh, then fill in
  /// [upgrade] and the generated migration test.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // All or nothing: if the phone dies part way, the next start begins again
    // from exactly where it was.
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await customStatement('PRAGMA user_version = $schemaVersion');
    }),
    onUpgrade: (m, from, to) async {
      if (from > to) {
        throw const RecordsUnavailable(OpenProblem.newerVersion);
      }
      await customStatement('PRAGMA foreign_keys = OFF');
      await transaction(() async {
        await upgrade(m, from, to);
        final broken = await customSelect('PRAGMA foreign_key_check').get();
        if (broken.isNotEmpty) throw StateError('A migration broke a link');
        await customStatement('PRAGMA user_version = $to');
      });
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA secure_delete = ON');
    },
  );

  /// Version 1 is the first, so there is nothing to upgrade from yet. From
  /// version 2, call the generated `stepByStep` here.
  @protected
  Future<void> upgrade(Migrator m, int from, int to) async =>
      throw StateError('No migration from $from to $to');
}

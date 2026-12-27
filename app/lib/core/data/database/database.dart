import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show protected;

import '../data_errors.dart';
import '../models.dart';
import '../people_repository.dart';
import 'converters.dart';
import 'database.steps.dart';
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
    Media,
  ],
)
class ResowDatabase extends _$ResowDatabase {
  ResowDatabase(super.e);

  /// To change the schema: raise this, run tool/schema.sh, then fill in
  /// [upgrade] and the generated migration test.
  @override
  int get schemaVersion => 2;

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

  @protected
  Future<void> upgrade(Migrator m, int from, int to) => stepByStep(
    from1To2: (m, schema) => m.createTable(schema.media),
  )(m, from, to);
}

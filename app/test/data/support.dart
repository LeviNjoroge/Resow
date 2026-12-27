import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/database/open_native.dart';
import 'package:resow/core/data/database/tables.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/security/database_key.dart';

class FakeVault implements KeyVault {
  String? key;
  bool broken = false;
  int writes = 0;

  @override
  Future<String?> read() async {
    if (broken) throw StateError('secret detail');
    return key;
  }

  @override
  Future<void> write(String key) async {
    if (broken) throw StateError('secret detail');
    writes++;
    this.key = key;
  }
}

/// A real encrypted file in a folder of its own, with a clock the test sets.
class Phone {
  Phone._(this.folder);

  static Future<Phone> start({DateTime? now}) async {
    final phone = Phone._(Directory.systemTemp.createTempSync('resow_test'));
    if (now != null) phone.now = now;
    addTearDown(() async {
      await phone.records?.close();
      phone.folder.deleteSync(recursive: true);
    });
    return phone;
  }

  final Directory folder;
  final vault = FakeVault();
  DateTime now = DateTime(2026, 3, 11, 14, 5); // A Wednesday.
  String zone = 'Africa/Nairobi';

  File get file => File('${folder.path}/records/resow.db');

  ResowDatabase? db;
  DriftRecords? records;

  Future<DriftRecords> open() async {
    db = await openEncrypted(file, vault);
    return records = DriftRecords(
      db!,
      now: () => now,
      timeZone: () async => zone,
    );
  }

  Future<DriftRecords> reopen() async {
    await records?.close();
    records = null;
    return open();
  }

  /// Every row of [tables], for "exactly as it was" checks.
  Future<Map<String, List<Map<String, Object?>>>> snapshot([
    List<String>? tables,
  ]) async => {
    for (final table
        in tables ?? db!.allTables.map((t) => t.actualTableName).toList())
      table: [
        for (final row
            in await db!
                .customSelect('SELECT * FROM $table ORDER BY rowid')
                .get())
          row.data,
      ],
  };

  Future<void> plan(
    String personId,
    LocalSlot slot, {
    PlanState state = PlanState.planned,
  }) => db!
      .into(db!.plannedVisits)
      .insert(
        PlannedVisitsCompanion.insert(
          id: fakeId(),
          personId: personId,
          localDate:
              '${slot.year}-${'${slot.month}'.padLeft(2, '0')}-'
              '${'${slot.day}'.padLeft(2, '0')}',
          localTime:
              '${'${slot.hour}'.padLeft(2, '0')}:'
              '${'${slot.minute}'.padLeft(2, '0')}',
          timeZone: zone,
          state: state,
          createdAt: now,
          updatedAt: now,
        ),
      );
}

var _ids = 0;
String fakeId() =>
    '00000000-0000-4000-8000-${(_ids++).toString().padLeft(12, '0')}';

Future<String> add(
  PeopleRepository records,
  String name, {
  int? bestDay,
  ({int hour, int minute})? bestTime,
}) => records.addPerson(
  PersonDetails(name: name, bestDay: bestDay, bestTime: bestTime),
);

Matcher savesFail([SaveProblem? problem]) => throwsA(
  problem == null
      ? isA<SaveFailed>()
      : isA<SaveFailed>().having((e) => e.problem, 'problem', problem),
);

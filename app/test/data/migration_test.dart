import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/database/database.dart';

import 'migrations/resow/generated/schema.dart';

/// Stands in for a later version of the app.
class NextVersion extends ResowDatabase {
  NextVersion(super.e, {this.fails = false});
  final bool fails;

  @override
  int get schemaVersion => 2;

  @override
  Future<void> upgrade(Migrator m, int from, int to) async {
    await customStatement('ALTER TABLE people ADD COLUMN extra TEXT');
    if (fails) throw StateError('The phone died here');
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final verifier = SchemaVerifier(GeneratedHelper());
  final latest = GeneratedHelper.versions.last;

  test('the app creates exactly the schema that was saved', () async {
    final db = ResowDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, latest, reason: 'run tool/schema.sh');
    await verifier.migrateAndValidate(db, latest);
  });

  // Covers each new version by itself once tool/schema.sh has saved it.
  for (final version in GeneratedHelper.versions) {
    test('version $version upgrades to $latest', () async {
      final db = ResowDatabase(await verifier.startAt(version));
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, latest);
    });
  }

  group('an upgrade', () {
    late InitializedSchema old;
    const id = '00000000-0000-4000-8000-000000000001';

    setUp(() async {
      old = await verifier.schemaAt(1);
      old.rawDatabase.execute(
        'INSERT INTO people (id, name, stage, status, created_at, updated_at) '
        "VALUES ('$id', 'Amara', 'return_visit', 'active', 1, 1)",
      );
    });

    test('from version 1 keeps every record', () async {
      final db = ResowDatabase(old.newConnection());
      addTearDown(db.close);
      expect((await db.select(db.people).get()).single.name, 'Amara');
      expect(await db.select(db.media).get(), isEmpty);
    });

    test('keeps every record', () async {
      final db = NextVersion(old.newConnection());
      addTearDown(db.close);
      expect(await db.customSelect('SELECT name, extra FROM people').get(), [
        isA<QueryRow>().having((r) => r.read<String>('name'), 'name', 'Amara'),
      ]);
      expect(old.rawDatabase.userVersion, 2);
    });

    test('that fails part way changes nothing, and can run again', () async {
      final broken = NextVersion(old.newConnection(), fails: true);
      await expectLater(
        broken.customSelect('SELECT 1').get(),
        throwsA(anything),
      );
      await broken.close();
      expect(old.rawDatabase.userVersion, 1);
      expect(
        old.rawDatabase
            .select('PRAGMA table_info(people)')
            .map((r) => r['name']),
        isNot(contains('extra')),
      );

      final db = NextVersion(old.newConnection());
      addTearDown(db.close);
      await db.customSelect('SELECT 1').get();
      expect(old.rawDatabase.userVersion, 2);
    });
  });
}

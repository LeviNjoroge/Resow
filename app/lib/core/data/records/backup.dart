part of '../drift_records.dart';

/// Setting keys. Never in a backup.
const _lastBackup = 'backup.last';
const _askedBackup = 'backup.asked';

/// Everything in one file, and back again.
extension RecordsBackup on DriftRecords {
  Stream<SafetyView> watchSafety() => _watch(
    [_db.people, _db.visits, _db.settings],
    () {
      final now = this.now();
      return _db
          .customSelect(
            '''
SELECT
  (SELECT count(*) FROM people WHERE status = 'active') AS people,
  (SELECT count(*) FROM visits WHERE outcome = 'met'
    AND happened_at >= ?1 AND happened_at < ?2) AS visits,
  (SELECT count(DISTINCT v.person_id) FROM visits v
    JOIN people p ON p.id = v.person_id AND p.stage = 'study'
    WHERE v.outcome = 'met' AND v.happened_at >= ?1 AND v.happened_at < ?2)
    AS studies,
  (SELECT value FROM settings WHERE key = '$_lastBackup') AS last_backup,
  (SELECT value FROM settings WHERE key = '$_askedBackup') AS asked_backup''',
            variables: [
              Variable(DateTime(now.year, now.month).millisecondsSinceEpoch),
              Variable(
                DateTime(now.year, now.month + 1).millisecondsSinceEpoch,
              ),
            ],
          )
          .get();
    },
    (rows) {
      final row = rows.single;
      return SafetyView(
        people: row.read('people'),
        visits: row.read('visits'),
        studies: row.read('studies'),
        lastBackup: _moment(row.readNullable('last_backup')),
        askedBackup: _moment(row.readNullable('asked_backup')),
      );
    },
  );

  /// So that a backup is suggested only now and then.
  Future<void> rememberAsked() =>
      saveSetting(_askedBackup, _stamp().toIso8601String());

  Future<void> rememberBackup() =>
      saveSetting(_lastBackup, _stamp().toIso8601String());

  // --------------------------------------------------------------- Making

  /// Everything at one moment. Shares are left out, because they hold the
  /// private words that cancel a link.
  Future<BackupContent> collectBackup() => _read(
    () => _db.transaction(() async {
      final media = <String, MediaFile>{
        for (final row in await _db.select(_db.media).get())
          row.name: (
            bytes: row.bytes,
            createdAt: row.createdAt.millisecondsSinceEpoch,
            updatedAt: row.updatedAt.millisecondsSinceEpoch,
          ),
      };
      return BackupContent(
        schema: _db.schemaVersion,
        madeAt: _stamp(),
        tables: await _allRows(),
        deletedPeople: await _deletedPeople(),
        settings: {
          for (final row in await _db.select(_db.settings).get())
            if (_mayBackUp(row.key)) row.key: row.value,
        },
        media: media,
      );
    }),
  );

  /// Parents before the rows that point at them.
  List<TableInfo> get _backupTables => [
    _db.people,
    _db.covers,
    _db.visits,
    _db.plannedVisits,
    _db.reminders,
    _db.studies,
    _db.toolboxItems,
    _db.visitItems,
    _db.voiceNotes,
    _db.ministryDays,
    _db.drafts,
  ];

  Future<_Tables> _allRows() async => {
    for (final table in _backupTables)
      table.actualTableName: [
        for (final row
            in await _db
                .customSelect('SELECT * FROM ${table.actualTableName}')
                .get())
          {
            ...row.data,
            // The number of a notification on this phone means nothing on
            // another.
            if (table == _db.reminders) 'platform_id': null,
          },
      ],
  };

  Future<Set<String>> _deletedPeople() async => {
    for (final row in await _db.select(_db.deletedPeople).get()) row.id,
  };

  // --------------------------------------------------------------- Import

  /// Throws [BadBackup] when anything in it does not belong.
  Future<BackupSummary> inspectBackup(BackupContent backup) async {
    _check(backup);
    return _read(
      () async => BackupSummary(
        people: backup.tables['people']!.length,
        visits: backup.tables['visits']!.length,
        recordings: backup.tables['voice_notes']!.length,
        heldBack: (await _heldBack(backup)).length,
        peopleHere: (await _db.select(_db.people).get()).length,
      ),
    );
  }

  /// People in the backup whom the reader has deleted or marked Do not call
  /// since.
  Future<Set<String>> _heldBack(BackupContent backup) async {
    final quiet = await (_db.select(
      _db.people,
    )..where((p) => p.status.equalsValue(PersonStatus.doNotCall))).get();
    final wanted = {
      for (final person in backup.tables['people']!)
        if (person['status'] != 'do_not_call') person['id']! as String,
    };
    return {
      ...await _deletedPeople(),
      for (final person in quiet) person.id,
    }.intersection(wanted);
  }

  /// Adds a backup to what is here, or replaces it. All of it, or none of it.
  ///
  /// People who were deleted or marked Do not call stay that way unless
  /// [bringBack] is set.
  Future<ImportResult> importBackup(
    BackupContent backup, {
    required bool replace,
    required bool bringBack,
  }) async {
    _check(backup);
    final result = await _save(() async {
      final before = await _allRows();
      final plan = _Merge(
        here: before,
        there: backup.tables,
        deleted: await _deletedPeople(),
        held: await _heldBack(backup),
        replace: replace,
        bringBack: bringBack,
      )..run();

      if (replace) {
        for (final table in _backupTables.reversed) {
          await _db.customStatement('DELETE FROM ${table.actualTableName}');
        }
        // Settings of this phone, such as when it was last backed up, stay.
        for (final row in await _db.select(_db.settings).get()) {
          if (!_mayBackUp(row.key)) continue;
          await _delete(_db.settings, (s) => s.key.equals(row.key));
        }
      } else {
        for (final id in plan.emptied) {
          for (final table in [
            'visits',
            'planned_visits',
            'studies',
            'covers',
            'drafts',
          ]) {
            await _db.customStatement(
              'DELETE FROM $table WHERE person_id = ?',
              [id],
            );
          }
        }
      }
      for (final table in _backupTables) {
        await _writeRows(table, plan.write[table.actualTableName]!);
      }

      for (final id in plan.back) {
        await _delete(_db.deletedPeople, (d) => d.id.equals(id));
      }
      final present = {
        for (final row in await _db.select(_db.people).get()) row.id,
      };
      for (final id in backup.deletedPeople.difference(present)) {
        await _db
            .into(_db.deletedPeople)
            .insert(
              DeletedPeopleCompanion.insert(id: id),
              mode: InsertMode.insertOrIgnore,
            );
      }

      for (final MapEntry(key: name, value: file) in backup.media.entries) {
        await _db
            .into(_db.media)
            .insert(
              MediaCompanion.insert(
                name: name,
                bytes: file.bytes,
                createdAt: const UtcMillis().fromSql(file.createdAt),
                updatedAt: const UtcMillis().fromSql(file.updatedAt),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      await _dropUnusedMedia();

      final at = _stamp();
      for (final MapEntry(:key, :value) in backup.settings.entries) {
        await _db
            .into(_db.settings)
            .insert(
              SettingsCompanion.insert(
                key: key,
                value: value,
                createdAt: at,
                updatedAt: at,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      _db.markTablesUpdated(_db.allTables);
      return ImportResult(
        newPeople: plan.newPeople,
        twiceEdited: plan.twiceEdited,
      );
    });
    _undo.clear();
    await _eraseTraces();
    return result;
  }

  Future<void> _writeRows(
    TableInfo table,
    List<Map<String, Object?>> rows,
  ) async {
    // Only names from the database itself go into the statement.
    final columns = [for (final column in table.$columns) column.name];
    final keys = {for (final column in table.$primaryKey) column.name};
    final statement =
        'INSERT INTO ${table.actualTableName} (${columns.join(', ')}) '
        'VALUES (${List.filled(columns.length, '?').join(', ')}) '
        'ON CONFLICT (${keys.join(', ')}) DO UPDATE SET '
        '${[for (final c in columns)
          if (!keys.contains(c)) '$c = excluded.$c'].join(', ')}';
    for (final row in rows) {
      await _db.customStatement(statement, [for (final c in columns) row[c]]);
    }
  }

  /// Every table, column, type and link must be one that Resow itself writes.
  /// The database checks the values again when they are stored.
  void _check(BackupContent backup) {
    if (backup.schema > _db.schemaVersion) throw const BadBackup(newer: true);
    final names = {for (final table in _backupTables) table.actualTableName};
    if (backup.schema < 2 ||
        !setEquals(backup.tables.keys.toSet(), names) ||
        !backup.settings.keys.every(_mayBackUp) ||
        !backup.deletedPeople.every(_isId)) {
      throw const BadBackup();
    }
    final ids = <String, Set<String>>{};
    for (final table in _backupTables) {
      final name = table.actualTableName;
      final seen = ids[name] = {};
      final key = table.$primaryKey.single.name;
      for (final row in backup.tables[name]!) {
        final right =
            row.length == table.$columns.length &&
            table.$columns.every(
              (c) => row.containsKey(c.name) && _fits(c, row[c.name]),
            ) &&
            _isId(row[key]! as String) &&
            seen.add(row[key]! as String) &&
            _links.entries.every(
              (link) =>
                  row[link.key] == null ||
                  ids[link.value]!.contains(row[link.key]),
            );
        if (!right) throw const BadBackup();
      }
    }
  }
}

typedef _Tables = Map<String, List<Map<String, Object?>>>;

/// Which table each link points at.
const _links = {
  'person_id': 'people',
  'cover_id': 'covers',
  'planned_visit_id': 'planned_visits',
  'visit_id': 'visits',
  'toolbox_item_id': 'toolbox_items',
};

bool _isId(String id) =>
    RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')
        .hasMatch(id);

bool _fits(GeneratedColumn column, Object? value) => value == null
    ? column.$nullable
    : switch (column.type) {
        DriftSqlType.string => value is String && value.length <= 1000000,
        DriftSqlType.double => value is num && value.isFinite,
        DriftSqlType.bool => value == 0 || value == 1,
        _ => value is int,
      };

/// Only choices that mean the same on another phone. Anything new stays out
/// until it is added here.
bool _mayBackUp(String key) =>
    key.startsWith('pioneer.') ||
    key.startsWith(_originalId) ||
    const {
      'reminders.before',
      'reminders.nudge',
      'reminders.names',
      _senderName,
    }.contains(key);

/// Works out what a backup changes, without touching the database.
class _Merge {
  _Merge({
    required this.here,
    required this.there,
    required this.deleted,
    required this.held,
    required this.replace,
    required this.bringBack,
  });

  final _Tables here;
  final _Tables there;
  final Set<String> deleted;
  final Set<String> held;
  final bool replace;
  final bool bringBack;

  /// The rows to store, for each table.
  final write = <String, List<Map<String, Object?>>>{};

  /// People who are now Do not call, so that everything about them goes.
  final emptied = <String>{};

  /// People who are no longer deleted.
  final back = <String>{};
  final twiceEdited = <TwiceEdited>[];
  var newPeople = 0;

  void run() {
    final skipped = _people();
    // Whatever hangs on a row that was left out is left out too.
    final gone = {for (final table in there.keys) table: <Object?>{}}
      ..['people'] = skipped;
    for (final MapEntry(key: table, value: rows) in there.entries) {
      if (table == 'people') continue;
      final mine = {for (final row in here[table]!) _id(row): row};
      final out = write[table] = [];
      for (final row in rows) {
        if (_links.entries.any(
          (link) => gone[link.value]!.contains(row[link.key]),
        )) {
          gone[table]!.add(_id(row));
          continue;
        }
        final old = replace ? null : mine[_id(row)];
        if (old == null) {
          out.add(row);
        } else if (table == 'visits' && _bothEdited(old, row)) {
          final (newer, older) = _newer(row, old) ? (row, old) : (old, row);
          if (identical(newer, row)) out.add(row);
          final copy = {...older, 'id': _copyId(older)};
          if (!mine.containsKey(copy['id'])) {
            out.add(copy);
            twiceEdited.add(_describe(row));
          }
        } else if (table != 'drafts' && _newer(row, old)) {
          out.add(
            table == 'reminders'
                ? {...row, 'platform_id': old['platform_id']}
                : row,
          );
        }
      }
    }
  }

  /// Returns the people whose notes must not come in.
  Set<Object?> _people() {
    final mine = {for (final row in here['people']!) _id(row): row};
    final out = write['people'] = [];
    final skipped = <Object?>{};
    for (final row in there['people']!) {
      final id = row['id']! as String;
      final old = mine[id];
      final quiet = row['status'] == 'do_not_call';
      if (held.contains(id) && !bringBack || quiet && deleted.contains(id)) {
        skipped.add(id);
        continue;
      }
      if (deleted.contains(id)) back.add(id);
      final wins =
          replace || old == null || held.contains(id) || _newer(row, old);
      if (wins) out.add(row);
      if (old == null) newPeople++;
      if ((wins ? row : old)['status'] == 'do_not_call') {
        skipped.add(id);
        if (!replace && old != null) emptied.add(id);
      }
    }
    if (replace) {
      // A wish to be left alone outlives the rest of the records.
      final written = {for (final row in out) _id(row)};
      out.addAll([
        for (final row in here['people']!)
          if (row['status'] == 'do_not_call' && !written.contains(_id(row)))
            row,
      ]);
    }
    return skipped;
  }

  static Object? _id(Map<String, Object?> row) => row['id'] ?? row['person_id'];

  static bool _newer(Map<String, Object?> a, Map<String, Object?> b) =>
      (a['updated_at']! as int) > (b['updated_at']! as int);

  static bool _bothEdited(Map<String, Object?> a, Map<String, Object?> b) {
    bool edited(Map<String, Object?> row) =>
        row['updated_at'] != row['created_at'];
    const said = ['happened_at', 'outcome', 'discussed', 'next_topic'];
    return edited(a) &&
        edited(b) &&
        said.any((column) => a[column] != b[column]);
  }

  /// The same every time, so that importing twice adds one copy.
  static String _copyId(Map<String, Object?> row) => _uuid.v5(
    Namespace.url.value,
    'resow:${row['id']}:${row['updated_at']}:${row['discussed']}'
    ':${row['next_topic']}',
  );

  TwiceEdited _describe(Map<String, Object?> visit) {
    final id = visit['person_id']! as String;
    final person = [
      ...here['people']!,
      ...there['people']!,
    ].firstWhere((row) => row['id'] == id);
    return (
      personId: id,
      name: person['name']! as String,
      happenedAt: const UtcMillis().fromSql(visit['happened_at']! as int),
    );
  }
}

DateTime? _moment(String? stored) =>
    stored == null ? null : DateTime.tryParse(stored);

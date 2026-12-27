part of '../drift_records.dart';

/// Setting keys. Never in a backup.
const _lastBackup = 'backup.last';
const _askedBackup = 'backup.asked';
const _askedLock = 'lock.asked';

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
  (SELECT value FROM settings WHERE key = '$_askedBackup') AS asked_backup,
  EXISTS (SELECT 1 FROM settings WHERE key = '$_askedLock') AS asked_lock''',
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
        askedLock: row.read('asked_lock'),
      );
    },
  );

  /// Resow suggests each of these only now and then.
  Future<void> rememberAsked({required bool lock}) =>
      saveSetting(lock ? _askedLock : _askedBackup, _stamp().toIso8601String());

  Future<void> rememberBackup() =>
      saveSetting(_lastBackup, _stamp().toIso8601String());
}

DateTime? _moment(String? stored) =>
    stored == null ? null : DateTime.tryParse(stored);

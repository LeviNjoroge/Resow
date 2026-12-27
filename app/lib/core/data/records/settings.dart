part of '../drift_records.dart';

/// Small choices, each under a key. Never a secret: those go in the phone's
/// secure storage.
extension RecordsSettings on DriftRecords {
  Stream<String?> watchSetting(String key) => _watch(
    [_db.settings],
    () => _db
        .customSelect(
          'SELECT value FROM settings WHERE key = ?1',
          variables: [Variable(key)],
        )
        .get(),
    (rows) => rows.firstOrNull?.read('value'),
  );

  Future<String?> readSetting(String key) => _read(() async {
    final query = _db.select(_db.settings)..where((s) => s.key.equals(key));
    return (await query.getSingleOrNull())?.value;
  });

  /// Null removes it, so the default applies again.
  Future<void> saveSetting(String key, String? value) => _save(() async {
    if (value == null) {
      await _delete(_db.settings, (s) => s.key.equals(key));
      return;
    }
    final at = _stamp();
    await _db
        .into(_db.settings)
        .insert(
          SettingsCompanion.insert(
            key: key,
            value: value,
            createdAt: at,
            updatedAt: at,
          ),
          onConflict: DoUpdate(
            (_) => SettingsCompanion(value: Value(value), updatedAt: Value(at)),
          ),
        );
  });
}

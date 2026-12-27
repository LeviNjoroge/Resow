import 'dart:async';
import 'dart:js_interop';

import 'package:drift/wasm.dart';
import 'package:web/web.dart' as web;

import '../data_errors.dart';
import 'database.dart';

const _name = 'resow';

/// Opens the records kept by the browser. They are NOT encrypted: a browser
/// has nowhere safe to keep a key, so the app must never say that they are.
///
/// The two files come from this site, never from a CDN. tool/web_database.sh
/// fetches them and checks that they match the packages.
Future<ResowDatabase> openDatabase() async {
  ResowDatabase? db;
  try {
    final browser = await WasmDatabase.probe(
      databaseName: _name,
      sqlite3Uri: Uri.parse('sqlite3.wasm'),
      driftWorkerUri: Uri.parse('drift_worker.js'),
    );
    final kinds = browser.availableStorages.where((k) => k.storageApi != null);
    if (kinds.isEmpty) {
      // Memory only: it looks like it works, then forgets everything.
      throw const RecordsUnavailable(OpenProblem.notKept);
    }
    final places = {
      for (final (place, name) in browser.existingDatabases)
        if (name == _name) place,
    };
    final usable = places.isEmpty
        ? kinds
        : kinds.where((k) => places.contains(k.storageApi));
    if (usable.isEmpty) {
      // The records are somewhere this page cannot reach. Do not start again
      // with an empty app next to them.
      throw const RecordsUnavailable(OpenProblem.cannotUnlock);
    }
    // They are listed from best to worst.
    final kind = usable.reduce((a, b) => a.index < b.index ? a : b);
    if (kind == WasmStorageImplementation.unsafeIndexedDb) {
      // Two tabs writing here would spoil each other's records.
      await _claimForThisTab();
    }
    db = ResowDatabase(await browser.open(kind, _name));
    await db.customSelect('SELECT 1').get();
    return db;
  } catch (error) {
    try {
      await db?.close();
    } catch (_) {}
    throw recordsUnavailable(error);
  }
}

bool _claimed = false;

/// Holds a browser lock until the tab closes.
Future<void> _claimForThisTab() async {
  if (_claimed) return;
  final answer = Completer<void>();
  JSPromise<JSAny?> hold(web.Lock? lock) {
    if (lock == null) {
      answer.completeError(const RecordsUnavailable(OpenProblem.openElsewhere));
      return Future<JSAny?>.value().toJS;
    }
    answer.complete();
    return Completer<JSAny?>().future.toJS;
  }

  web.window.navigator.locks.request(
    'resow-records',
    web.LockOptions(ifAvailable: true),
    hold.toJS,
  );
  await answer.future;
  _claimed = true;
}

import 'package:drift/drift.dart';
// Errors from the database's isolate or worker arrive in this wrapper.
// ignore: experimental_member_use
import 'package:drift/remote.dart';
import 'package:sqlite3/common.dart';

import 'models.dart';

/// Why the records could not be opened.
enum OpenProblem {
  /// There are records on this phone, but their key is gone. Nothing was
  /// deleted. Only a backup can bring the words back.
  keyMissing,

  /// The phone's secure storage did not answer. Worth trying again.
  keyUnavailable,

  /// The key does not fit, or the records are damaged or out of reach. Nothing
  /// was deleted.
  cannotUnlock,

  /// The encrypted build of SQLite is missing, or a file that should be
  /// encrypted is not. Nothing was written.
  notEncrypted,

  /// A newer version of Resow wrote these records.
  newerVersion,

  /// The phone or browser is out of space.
  storageFull,

  /// Web only: this browser cannot keep records after the tab closes, for
  /// example in private browsing.
  notKept,

  /// Web only: another tab has the records open and cannot share them.
  openElsewhere,

  unknown,
}

/// The records could not be opened. Never carries a name, note, path or key.
class RecordsUnavailable implements Exception {
  const RecordsUnavailable(this.problem);
  final OpenProblem problem;

  @override
  String toString() => 'RecordsUnavailable(${problem.name})';
}

/// The error underneath drift's wrappers. Database errors quote the statement
/// and its values, so the result must never be logged or shown.
Object _root(Object error) => switch (error) {
  CouldNotRollBackException(:final cause) => _root(cause),
  DriftRemoteException(:final remoteCause) => _root(remoteCause),
  DriftWrappedException(:final cause?) => _root(cause),
  _ => error,
};

/// The SQLite result code behind [error], if there is one. On the web, errors
/// cross from the worker as text, so the code is read out of the text.
int? _resultCode(Object root) => switch (root) {
  SqliteException(:final extendedResultCode) => extendedResultCode,
  String() => int.tryParse(
    RegExp(r'SqliteException\((\d+)\)').firstMatch(root)?[1] ?? '',
  ),
  _ => null,
};

const _notADatabase = 26;
const _full = 13;
const _shmSize = 4874; // the shared memory file could not grow
const _shortWrite = 778; // how a browser at its limit reports a write

bool _isFull(Object root) {
  final code = _resultCode(root);
  if (code != null) {
    return code & 0xff == _full ||
        code == _shmSize ||
        (root is String && code == _shortWrite);
  }
  return root.toString().contains('QuotaExceededError');
}

SaveFailed saveFailed(Object error) {
  final root = _root(error);
  if (root is SaveFailed) return root;
  return SaveFailed(
    _isFull(root) ? SaveProblem.storageFull : SaveProblem.unknown,
  );
}

RecordsUnavailable recordsUnavailable(Object error) {
  final root = _root(error);
  if (root is RecordsUnavailable) return root;
  final sent = RegExp(r'RecordsUnavailable\((\w+)\)').firstMatch('$root')?[1];
  for (final problem in OpenProblem.values) {
    if (problem.name == sent) return RecordsUnavailable(problem);
  }
  if (_isFull(root)) return const RecordsUnavailable(OpenProblem.storageFull);
  return RecordsUnavailable(
    _resultCode(root) == _notADatabase
        ? OpenProblem.cannotUnlock
        : OpenProblem.unknown,
  );
}

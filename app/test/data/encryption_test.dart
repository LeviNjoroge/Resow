import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/data_errors.dart';
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/database/open_native.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:sqlite3/sqlite3.dart';

import 'support.dart';

Matcher opensWith(OpenProblem problem) => throwsA(
  isA<RecordsUnavailable>()
      .having((e) => e.problem, 'problem', problem)
      .having((e) => '$e', 'text', 'RecordsUnavailable(${problem.name})'),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Phone phone;
  setUp(() async => phone = await Phone.start());

  Future<void> saveSomeone() async {
    final records = await phone.open();
    final id = await records.addPerson(
      const PersonDetails(name: 'Wanjiku', address: 'Baobab Lane'),
    );
    await records.logVisit(
      NewVisit(
        personId: id,
        outcome: VisitOutcome.met,
        discussed: 'Tangerine clouds',
      ),
    );
  }

  Map<String, List<int>> files() => {
    for (final f in phone.file.parent.listSync().whereType<File>())
      f.path: f.readAsBytesSync(),
  };

  void expectNoWords() {
    expect(files(), isNotEmpty);
    for (final MapEntry(key: path, value: bytes) in files().entries) {
      final text = latin1.decode(bytes);
      for (final word in [
        'Wanjiku',
        'Baobab',
        'Tangerine',
        'SQLite format',
        'CREATE TABLE',
        phone.vault.key!,
      ]) {
        expect(text.contains(word), isFalse, reason: '$word in $path');
      }
    }
  }

  test('nothing readable reaches the disk, open or closed', () async {
    await saveSomeone();
    expect(File('${phone.file.path}-wal').lengthSync(), greaterThan(0));
    expectNoWords(); // While open, so this includes the write-ahead log.
    await phone.records!.close();
    phone.records = null;
    expect(phone.file.lengthSync(), greaterThan(4096));
    expectNoWords();
  });

  test('the file does not open without the key', () async {
    await saveSomeone();
    await phone.records!.close();
    phone.records = null;

    for (final key in [null, 'raw:hex:${'0' * 64}']) {
      final db = sqlite3.open(phone.file.path);
      if (key != null) db.execute("PRAGMA key = '$key'");
      expect(
        () => db.select('SELECT * FROM sqlite_master'),
        throwsA(isA<SqliteException>().having((e) => e.resultCode, 'code', 26)),
      );
      db.close();
    }
  });

  test('records survive a real close and reopen', () async {
    await saveSomeone();
    final before = await phone.snapshot();
    await phone.reopen();
    expect(await phone.snapshot(), before);
    expect(phone.vault.writes, 1);
  });

  test('a finished save survives the app being killed', () async {
    await saveSomeone();
    final before = await phone.snapshot();
    // The files as they are on disk now, with nothing closed or tidied.
    final crashed = Directory('${phone.folder.path}/crashed')..createSync();
    for (final MapEntry(key: path, value: bytes) in files().entries) {
      if (path.endsWith('-shm')) continue;
      File('${crashed.path}/${path.split('/').last}').writeAsBytesSync(bytes);
    }
    await phone.records!.close();
    phone.records = null;
    crashed.renameSync('${phone.folder.path}/after');
    phone.file.parent.deleteSync(recursive: true);
    Directory('${phone.folder.path}/after').renameSync(phone.file.parent.path);

    await phone.open();
    expect(await phone.snapshot(), before);
  });

  test('a missing key is reported, and nothing is touched', () async {
    await saveSomeone();
    await phone.records!.close();
    phone.records = null;
    final key = phone.vault.key;
    final before = files();

    phone.vault.key = null;
    await expectLater(phone.open(), opensWith(OpenProblem.keyMissing));
    expect(files(), before);
    expect(phone.vault.key, isNull, reason: 'no new key was made');

    phone.vault.key = key;
    await phone.open();
    expect((await phone.snapshot())['people'], hasLength(1));
  });

  test('a write-ahead log on its own still counts as records', () async {
    phone.file.parent.createSync(recursive: true);
    File('${phone.file.path}-wal').writeAsStringSync('something');
    await expectLater(phone.open(), opensWith(OpenProblem.keyMissing));
    expect(phone.vault.writes, 0);
  });

  test('a wrong key is reported, and nothing is touched', () async {
    await saveSomeone();
    await phone.records!.close();
    phone.records = null;
    final before = files();
    phone.vault.key = 'ab' * 32;
    await expectLater(phone.open(), opensWith(OpenProblem.cannotUnlock));
    expect(files(), before);
  });

  test('secure storage failing is not the same as a missing key', () async {
    phone.vault.broken = true;
    await expectLater(phone.open(), opensWith(OpenProblem.keyUnavailable));
    expect(phone.file.existsSync(), isFalse);

    phone.vault
      ..broken = false
      ..key = 'not a key';
    await expectLater(phone.open(), opensWith(OpenProblem.keyUnavailable));
    expect(phone.file.existsSync(), isFalse);
  });

  test('an unencrypted file is refused and left alone', () async {
    phone.file.parent.createSync(recursive: true);
    final plain = sqlite3.open(phone.file.path)
      ..execute('CREATE TABLE notes (words TEXT)');
    plain.close();
    final before = files();
    await expectLater(phone.open(), opensWith(OpenProblem.notEncrypted));
    expect(files(), before);
  });

  test('records from a newer Resow are refused and left alone', () async {
    await saveSomeone();
    await phone.db!.customStatement('PRAGMA user_version = 99');
    await phone.records!.close();
    phone.records = null;
    final before = files();
    await expectLater(phone.open(), opensWith(OpenProblem.newerVersion));
    expect(files(), before);
  });

  test('two starts at once share one key', () async {
    final opened = await Future.wait([
      openEncrypted(phone.file, phone.vault),
      openEncrypted(phone.file, phone.vault),
    ]);
    expect(phone.vault.writes, 1);
    for (final db in opened) {
      await db.close();
    }
  });

  test('every key is 256 random bits', () async {
    await phone.open();
    final first = phone.vault.key!;
    final other = await Phone.start();
    await other.open();
    expect(first, matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(other.vault.key, isNot(first));
  });

  test('saves wait for the disk, and links are enforced', () async {
    await phone.open();
    Future<Object?> pragma(String name) async =>
        (await phone.db!.customSelect('PRAGMA $name').getSingle())
            .data
            .values
            .first;
    expect(await pragma('cipher'), 'chacha20');
    expect(await pragma('journal_mode'), 'wal');
    expect(await pragma('synchronous'), 2);
    expect(await pragma('foreign_keys'), 1);
    expect(await pragma('secure_delete'), 1);
  });

  test('errors never repeat what was typed', () async {
    final db = ResowDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    Object? raw;
    try {
      await db.customStatement(
        'INSERT INTO settings VALUES (NULL, NULL, ?, ?)',
        ['Wanjiku', 'Wanjiku'],
      );
    } catch (error) {
      raw = error;
    }
    expect('$raw', contains('Wanjiku'), reason: 'this is the danger');
    expect('${saveFailed(raw!)}', isNot(contains('Wanjiku')));
    expect('${recordsUnavailable(raw)}', isNot(contains('Wanjiku')));
  });
}

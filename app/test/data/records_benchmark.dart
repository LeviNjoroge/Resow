/// Speed at 1,000 people and 10,000 visits, on a real encrypted file.
///
///     flutter test test/data/records_benchmark.dart
///
/// Not part of the ordinary test run, because the numbers depend on the
/// machine. It fails only if a query stops using an index.
library;

import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/database/database.dart';
import 'package:resow/core/data/database/open_native.dart';
import 'package:resow/core/data/database/tables.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';

import 'support.dart';

const people = 1000;
const visits = 10000;

const _names = ['Amara', 'Bo', 'Chidi', 'Dalia', 'Eero', 'Farah', 'Goran'];
const _words =
    'hope garden peace family question answer morning kindness river letter '
    'promise future reading music';

void main() {
  test('benchmark', timeout: const Timeout(Duration(minutes: 5)), () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final phone = await Phone.start(now: DateTime(2026, 3, 11, 14, 5));
    final random = Random(7); // The same records every time.
    String text(int words) {
      final all = _words.split(' ');
      return [for (var i = 0; i < words; i++) all[random.nextInt(all.length)]]
          .join(' ');
    }

    var records = await phone.open();
    final db = phone.db!;
    final ids = [for (var i = 0; i < people; i++) fakeId()];
    await db.batch((batch) {
      for (final (i, id) in ids.indexed) {
        batch.insert(
          db.people,
          PeopleCompanion.insert(
            id: id,
            name: '${_names[i % _names.length]} $i',
            address: Value('$i Invented Lane'),
            locationNotes: Value(text(8)),
            stage: Stage.returnVisit,
            status: PersonStatus.active,
            createdAt: phone.now,
            updatedAt: phone.now,
          ),
        );
        // About a third are due by today, as if someone fell well behind.
        final day = DateTime.utc(2026, 3, 11 + random.nextInt(90) - 30);
        for (final state in [PlanState.done, PlanState.planned]) {
          batch.insert(
            db.plannedVisits,
            PlannedVisitsCompanion.insert(
              id: fakeId(),
              personId: id,
              localDate: day.toIso8601String().substring(0, 10),
              localTime: '10:00',
              timeZone: 'Africa/Nairobi',
              state: state,
              createdAt: phone.now,
              updatedAt: phone.now,
            ),
          );
        }
      }
      for (var i = 0; i < visits; i++) {
        final at = phone.now.subtract(Duration(hours: random.nextInt(20000)));
        batch.insert(
          db.visits,
          VisitsCompanion.insert(
            id: fakeId(),
            personId: ids[random.nextInt(people)],
            happenedAt: at,
            timeZone: 'Africa/Nairobi',
            outcome: i % 3 == 0 ? VisitOutcome.notHome : VisitOutcome.met,
            discussed: Value(i % 3 == 0 ? null : text(30)),
            nextTopic: Value(i % 3 == 0 ? null : text(6)),
            createdAt: at,
            updatedAt: at,
          ),
        );
      }
    });

    final results = <String>[];
    Future<void> measure(
      String what,
      int times,
      Future<void> Function(int i) run,
    ) async {
      final taken = <double>[];
      for (var i = 0; i < times; i++) {
        final watch = Stopwatch()..start();
        await run(i);
        taken.add(watch.elapsedMicroseconds / 1000);
      }
      taken.sort();
      String ms(double n) => n.toStringAsFixed(1).padLeft(7);
      results.add(
        '${what.padRight(34)}${ms(taken[times ~/ 2])}'
        '${ms(taken[(times * 95) ~/ 100])}${ms(taken.last)}',
      );
    }

    await measure('open, and show Today', 10, (_) async {
      records = await phone.reopen();
      await records.watchToday().first;
    });
    await measure('Today', 50, (_) => records.watchToday().first);
    await measure('People, all 1,000', 30, (_) => records.watchPeople().first);
    await measure(
      'Search, many matches',
      30,
      (_) => records.watchPeople(search: 'garden').first,
    );
    await measure(
      'Search, no match',
      30,
      (_) => records.watchPeople(search: 'nothing like it').first,
    );
    await measure(
      'One person with visits',
      100,
      (i) => records.watchPerson(ids[i]).first,
    );
    await measure(
      'Open Log visit',
      100,
      (i) => records.logContext(ids[i]).then((_) {}),
    );
    await measure(
      'Save a draft',
      100,
      (i) => records.saveDraft(ids[i], VisitDraft(discussed: text(30))),
    );
    final saved = <String>[];
    await measure('Save a visit', 200, (i) async {
      saved.add(
        await records.logVisit(
          NewVisit(
            personId: ids[i],
            outcome: VisitOutcome.met,
            discussed: text(30),
            nextTopic: text(6),
            next: const LocalSlot(2026, 3, 18, 14, 0),
          ),
        ),
      );
    });
    await measure('Undo a visit', 200, (i) => records.undoLogVisit(saved[i]));
    final watching = [
      records.watchToday().listen((_) {}),
      records.watchPeople().listen((_) {}),
    ];
    await measure(
      'Save with Today and People open',
      50,
      (i) => records
          .logVisit(NewVisit(personId: ids[i], outcome: VisitOutcome.met))
          .then((_) {}),
    );
    for (final sub in watching) {
      await sub.cancel();
    }
    await measure('Delete a person', 30, (i) => records.deletePerson(ids[i]));

    final size = (phone.file.lengthSync() / 1024 / 1024).toStringAsFixed(1);
    // ignore: avoid_print
    print(
      '\n$people people, $visits visits, $size MB encrypted, '
      '${Platform.numberOfProcessors} cores. Milliseconds:\n'
      '${''.padRight(34)} median    95%  worst\n${results.join('\n')}\n',
    );
    await _checkPlans(phone);
  });
}

/// Fails if a query on every screen or every save would read a whole table.
Future<void> _checkPlans(Phone phone) async {
  await phone.records!.close();
  phone.records = null;
  final asked = <String>{};
  final db = ResowDatabase(
    (await openEncrypted(
      phone.file,
      phone.vault,
    )).executor.interceptWith(_Recorder(asked)),
  );
  final records = DriftRecords(
    db,
    now: () => phone.now,
    timeZone: () async => phone.zone,
  );
  final person = (await records.watchPeople().first).first.id;
  asked.clear();
  await records.watchToday().first;
  await records.logContext(person);
  await records.watchPerson(person).first;
  final id = await records.logVisit(
    NewVisit(personId: person, outcome: VisitOutcome.met, discussed: 'x'),
  );
  await records.undoLogVisit(id);

  for (final sql in asked.toList()) {
    final plan = await db
        .customSelect(
          'EXPLAIN QUERY PLAN $sql',
          variables: [
            for (var i = 0; i < _parameters(sql); i++) const Variable(null),
          ],
        )
        .get();
    final steps = plan.map((row) => row.read<String>('detail'));
    // "SCAN people" inside EXISTS stops at the first row, using an index.
    final scans = steps.where(
      (s) =>
          s.startsWith('SCAN') &&
          !s.contains('CONSTANT ROW') &&
          !RegExp(r'SCAN (d LEFT-JOIN|\(subquery-\d+\))$').hasMatch(s) &&
          s != 'SCAN people USING COVERING INDEX sqlite_autoindex_people_1',
    );
    expect(scans, isEmpty, reason: '$sql\n${steps.join('\n')}');
    if (sql.startsWith('SELECT EXISTS')) {
      // ignore: avoid_print
      print('Plan for Today:\n  ${steps.join('\n  ')}');
    }
  }
  await records.close();
}

int _parameters(String sql) {
  final numbered = RegExp(r'\?(\d+)')
      .allMatches(sql)
      .map((m) => int.parse(m[1]!));
  return numbered.isEmpty ? '?'.allMatches(sql).length : numbered.reduce(max);
}

class _Recorder extends QueryInterceptor {
  _Recorder(this.asked);
  final Set<String> asked;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    asked.add(statement);
    return executor.runSelect(statement, args);
  }

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    asked.add(statement);
    return executor.runUpdate(statement, args);
  }

  @override
  Future<int> runDelete(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    asked.add(statement);
    return executor.runDelete(statement, args);
  }
}

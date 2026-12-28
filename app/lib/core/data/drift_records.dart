import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show Uint8List, mapEquals, setEquals;
import 'package:uuid/data.dart';
import 'package:uuid/rng.dart';
import 'package:uuid/uuid.dart';

import 'backup.dart';
import 'data_errors.dart';
import 'database/converters.dart';
import 'database/database.dart';
import 'database/tables.dart';
import 'models.dart';
import 'people_repository.dart';
import 'person_records.dart';
import 'plans.dart';
import 'safety.dart';
import 'sharing.dart';

part 'records/backup.dart';
part 'records/people.dart';
part 'records/plans.dart';
part 'records/settings.dart';
part 'records/sharing.dart';

final _uuid = Uuid(goptions: GlobalOptions(CryptoRNG()));

typedef _Query = Future<List<QueryRow>> Function();
typedef _Asked = ({
  _Query query,
  bool several,
  Completer<List<QueryRow>> answer,
});

/// The records, on top of the database. The only file that queries it.
class DriftRecords implements LocalRecords {
  DriftRecords(
    this._db, {
    this.now = DateTime.now,
    required Future<String> Function() timeZone,
  }) : _askTimeZone = timeZone {
    _day = _today;
    // Cheap: compares two dates, and reads nothing until the day changes.
    _dayTimer = Timer.periodic(const Duration(seconds: 30), (_) => checkDay());
    unawaited(_timeZone()); // So that the first save need not wait for it.
  }

  final ResowDatabase _db;
  final DateTime Function() now;
  final Future<String> Function() _askTimeZone;

  late final Timer _dayTimer;
  late LocalSlot _day;
  final _dayChanged = StreamController<void>.broadcast();
  final _open = <StreamController<Object?>>{};
  final _onClose = <void Function()>[];

  /// Saves on their way to the disk, so that tapping twice saves once.
  final _saving = <Object, Future<String>>{};

  /// Screens' queries, waiting for their turn. See [_inTurn].
  final _asked = <_Asked>[];
  final _askedLater = <_Asked>[];
  var _answering = false;

  /// How to undo the last visit logged for each person. Kept in memory: undo
  /// is offered for a few seconds, not after a restart.
  final _undo = <String, _Undo>{};

  // ---------------------------------------------------------------- Today

  @override
  Stream<TodayView> watchToday() => _watch(
    [_db.people, _db.plannedVisits, _db.visits, _db.covers],
    // One row per person: today's plan if they have one, otherwise their
    // oldest open plan. The outer join keeps one row when nobody is due.
    () => _db
        .customSelect(
          '''
SELECT EXISTS (SELECT 1 FROM people) AS has_people, d.*
FROM (SELECT 1) LEFT JOIN (
  SELECT p.id, p.name, v.local_date, v.local_time,
    (SELECT n.next_topic FROM visits n
      WHERE n.person_id = p.id AND n.next_topic IS NOT NULL
      ORDER BY n.happened_at DESC, n.created_at DESC LIMIT 1) AS next_topic,
    $_coveringFor,
    row_number() OVER (PARTITION BY p.id
      ORDER BY v.local_date < ?1, v.local_date, v.local_time) AS place
  FROM planned_visits v JOIN people p ON p.id = v.person_id
  WHERE v.state = 'planned' AND v.local_date <= ?1 AND p.status = 'active'
) d ON d.place = 1
ORDER BY d.local_date, d.local_time, d.name COLLATE NOCASE, d.id''',
          variables: [Variable(_date(_today))],
        )
        .get(),
    (rows) {
      final day = _date(_today);
      final today = <DueVisit>[];
      final overdue = <DueVisit>[];
      for (final row in rows) {
        final id = row.readNullable<String>('id');
        if (id == null) continue;
        final date = row.read<String>('local_date');
        (date == day ? today : overdue).add(
          DueVisit(
            personId: id,
            name: row.read('name'),
            slot: _slot(date, row.read('local_time')),
            nextTopic: row.readNullable('next_topic'),
            coveringFor: row.readNullable('covering_for'),
          ),
        );
      }
      return TodayView(
        hasPeople: rows.first.read('has_people'),
        today: today,
        overdue: overdue,
      );
    },
  );

  // ------------------------------------------------------------ Log visit

  @override
  Future<LogContext?> logContext(String personId) => _read(() async {
    final row = await _db
        .customSelect(
          '''
SELECT p.name, p.best_day, p.best_time, v.local_date, v.local_time,
  due.local_date AS due_date, due.local_time AS due_time,
  d.person_id AS draft_of, d.discussed, d.next_topic, d.next_date, d.next_time,
  d.decide_later, s.value AS draft_items
FROM people p
LEFT JOIN drafts d ON d.person_id = p.id
LEFT JOIN settings s ON s.key = '$_draftItems' || p.id
LEFT JOIN planned_visits v ON v.id = (
  SELECT x.id FROM planned_visits x
  WHERE x.person_id = p.id AND x.state = 'planned' AND x.local_date > ?2
  ORDER BY x.local_date, x.local_time LIMIT 1)
LEFT JOIN planned_visits due ON due.id = (
  SELECT x.id FROM planned_visits x
  WHERE x.person_id = p.id AND x.state = 'planned' AND x.local_date <= ?2
  ORDER BY x.local_date DESC, x.local_time DESC LIMIT 1)
WHERE p.id = ?1''',
          variables: [Variable(personId), Variable(_date(_today))],
        )
        .getSingleOrNull();
    if (row == null) return null;

    final planned = row.readNullable<String>('local_date');
    final due = row.readNullable<String>('due_date');
    return LogContext(
      personId: personId,
      name: row.read('name'),
      suggestedNext: planned != null
          ? _slot(planned, row.read('local_time'))
          : suggestNext(
              LocalSlot.of(now()),
              due: due == null ? null : _slot(due, row.read('due_time')),
              bestDay: row.readNullable('best_day'),
              bestTime: _clock(row.readNullable('best_time')),
            ),
      draft: row.readNullable<String>('draft_of') == null
          ? null
          : VisitDraft(
              discussed: row.read('discussed'),
              nextTopic: row.read('next_topic'),
              next: row.readNullable<String>('next_date') == null
                  ? null
                  : _slot(row.read('next_date'), row.read('next_time')),
              decideLater: row.read('decide_later'),
              items: _readItems(row.readNullable('draft_items')),
            ),
    );
  });

  @override
  Future<void> saveDraft(String personId, VisitDraft draft) => _save(() async {
    await _mayWriteAbout(personId);
    await _putDraftItems(personId, draft.items);
    if (draft.discussed.trim().isEmpty &&
        draft.nextTopic.trim().isEmpty &&
        draft.next == null &&
        !draft.decideLater &&
        draft.items.isEmpty) {
      await _delete(_db.drafts, (d) => d.personId.equals(personId));
      return;
    }
    final next = draft.next == null ? null : _checked(draft.next!);
    final at = _stamp();
    await _db
        .into(_db.drafts)
        .insert(
          DraftsCompanion.insert(
            personId: personId,
            discussed: draft.discussed,
            nextTopic: draft.nextTopic,
            nextDate: Value(next?.date),
            nextTime: Value(next?.time),
            decideLater: draft.decideLater,
            createdAt: at,
            updatedAt: at,
          ),
          onConflict: DoUpdate(
            (_) => DraftsCompanion(
              discussed: Value(draft.discussed),
              nextTopic: Value(draft.nextTopic),
              nextDate: Value(next?.date),
              nextTime: Value(next?.time),
              decideLater: Value(draft.decideLater),
              updatedAt: Value(at),
            ),
          ),
        );
  });

  @override
  Future<String> logVisit(NewVisit visit) {
    final same = (
      visit.personId,
      visit.outcome,
      visit.discussed,
      visit.nextTopic,
      visit.next,
      visit.items.join('\n'),
    );
    return _saving[same] ??= _logVisit(visit).whenComplete(() {
      // Braces matter: returning the future would make it wait for itself.
      _saving.remove(same);
    });
  }

  Future<String> _logVisit(NewVisit visit) async {
    final zone = await _timeZone();
    final (id, undo) = await _save(() async {
      final personId = visit.personId;
      await _mayWriteAbout(personId);
      final next = visit.next == null ? null : _checked(visit.next!);
      final met = visit.outcome == VisitOutcome.met;
      final at = _stamp();
      final today = _date(_today);
      final id = _uuid.v4();

      await _db
          .into(_db.visits)
          .insert(
            VisitsCompanion.insert(
              id: id,
              personId: personId,
              happenedAt: at,
              timeZone: zone,
              outcome: visit.outcome,
              discussed: Value(_text(visit.discussed)),
              nextTopic: Value(_text(visit.nextTopic)),
              coverId: Value((await _covering(personId))?.id),
              createdAt: at,
              updatedAt: at,
            ),
          );

      final open =
          await (_db.select(_db.plannedVisits)..where(
                (p) =>
                    p.personId.equals(personId) &
                    p.state.equalsValue(PlanState.planned),
              ))
              .get();
      final before = <PlanRow>[];
      final after = <PlanRow>[];
      var nextIsPlanned = false;
      for (final plan in open) {
        final PlanState state;
        if (plan.localDate.compareTo(today) <= 0) {
          state = PlanState.done;
        } else if (!nextIsPlanned &&
            plan.localDate == next?.date &&
            plan.localTime == next?.time &&
            plan.timeZone == zone) {
          // The plan was kept as it was, so its reminders are too.
          nextIsPlanned = true;
          continue;
        } else if (met) {
          state = next == null ? PlanState.cancelled : PlanState.moved;
        } else {
          continue;
        }
        before.add(plan);
        after.add(plan.copyWith(state: state, updatedAt: at));
      }
      if (next != null && !nextIsPlanned) {
        after.add(
          PlanRow(
            id: _uuid.v4(),
            personId: personId,
            localDate: next.date,
            localTime: next.time,
            timeZone: zone,
            state: PlanState.planned,
            createdAt: at,
            updatedAt: at,
          ),
        );
      }
      for (final plan in after) {
        await _db.into(_db.plannedVisits).insertOnConflictUpdate(plan);
      }

      final toolbox = <_ToolboxChange>[
        for (final item in visit.items) await _putItem(id, item),
      ];

      DraftRow? draft;
      SettingRow? draftItems;
      if (met) {
        final drafts = _db.select(_db.drafts)
          ..where((d) => d.personId.equals(personId));
        draft = await drafts.getSingleOrNull();
        if (draft != null) {
          await _delete(_db.drafts, (d) => d.personId.equals(personId));
          final items = _db.select(_db.settings)
            ..where((s) => s.key.equals('$_draftItems$personId'));
          draftItems = await items.getSingleOrNull();
          await _dropDraftItems();
        }
        await _moveRecordings(personId, id);
      }
      return (id, _Undo(id, before, after, draft, draftItems, toolbox));
    });
    _undo[visit.personId] = undo;
    return id;
  }

  @override
  Future<void> undoLogVisit(String visitId) async {
    final person = await _save(() async {
      final visits = _db.select(_db.visits)..where((v) => v.id.equals(visitId));
      final visit = await visits.getSingleOrNull();
      if (visit == null) return null; // Already undone.

      final undo = _undo[visit.personId];
      // Everything or nothing: never remove a visit and leave its plans wrong.
      if (undo == null || undo.visitId != visitId) throw _cannot;
      for (final plan in undo.after) {
        final plans = _db.select(_db.plannedVisits)
          ..where((p) => p.id.equals(plan.id));
        if (await plans.getSingleOrNull() != plan) throw _cannot;
      }

      await _delete(_db.visits, (v) => v.id.equals(visitId));
      await _dropUnusedMedia();
      await _undoToolbox(undo.toolbox);
      final old = {for (final plan in undo.before) plan.id: plan};
      for (final plan in undo.after) {
        final was = old[plan.id];
        if (was == null) {
          await _delete(_db.plannedVisits, (p) => p.id.equals(plan.id));
        } else {
          await _db.update(_db.plannedVisits).replace(was);
        }
      }
      // Words typed since then are newer, so they stay.
      if (undo.draft case final draft?) {
        final newer = _db.select(_db.drafts)
          ..where((d) => d.personId.equals(visit.personId));
        if (await newer.getSingleOrNull() == null) {
          await _db.into(_db.drafts).insert(draft);
          if (undo.draftItems case final items?) {
            await _db.into(_db.settings).insert(items);
          }
        }
      }
      return visit.personId;
    });
    if (person != null) _undo.remove(person);
  }

  // --------------------------------------------------------------- People

  @override
  Stream<List<PersonSummary>> watchPeople({String search = ''}) {
    final patterns = _patterns(search);
    String matches(List<String> columns) => [
      for (final column in columns)
        for (var i = 1; i <= patterns.length; i++)
          "$column LIKE ?$i ESCAPE '\\'",
    ].join(' OR ');

    final kind = _kindOf(search, _date(_today));
    final where = patterns.isEmpty
        ? ''
        : '''
WHERE ${kind == null ? '' : '$kind OR '}${matches(['p.name', 'p.address', 'p.location_notes'])}
  OR p.id IN (SELECT n.person_id FROM visits n
    WHERE ${matches(['n.discussed', 'n.next_topic'])})
  OR p.id IN (SELECT s.person_id FROM studies s
    WHERE ${matches(['s.publication', 's.lesson', 's.progress_note'])})''';

    return _watch(
      [
        _db.people,
        _db.plannedVisits,
        _db.covers,
        if (patterns.isNotEmpty) ...[_db.visits, _db.studies],
      ],
      () => _db
          .customSelect(
            '$_summary $where\n'
            "ORDER BY p.status <> 'active', v.local_date IS NULL, "
            'v.local_date, v.local_time, p.name COLLATE NOCASE, p.id',
            variables: [for (final pattern in patterns) Variable(pattern)],
          )
          .get(),
      (rows) => rows.map(_readSummary).toList(),
    );
  }

  @override
  Stream<PersonWithVisits?> watchPerson(String personId) => _watch(
    [_db.people, _db.plannedVisits, _db.covers, _db.visits],
    several: true,
    () async => [
      ...await _db
          .customSelect(
            '$_summary WHERE p.id = ?1',
            variables: [Variable(personId)],
          )
          .get(),
      ...await _db
          .customSelect(
            'SELECT * FROM visits WHERE person_id = ?1 '
            'ORDER BY happened_at DESC, created_at DESC',
            variables: [Variable(personId)],
          )
          .get(),
    ],
    (rows) {
      if (rows.isEmpty) return null;
      final person = rows.first;
      final latitude = person.readNullable<double>('latitude');
      final firstVisit = person.readNullable<String>('first_visit_on');
      return PersonWithVisits(
        summary: _readSummary(person),
        details: PersonDetails(
          name: person.read('name'),
          gender: _enum(Gender.values, person.readNullable('gender')),
          phone: person.readNullable('phone'),
          email: person.readNullable('email'),
          address: person.readNullable('address'),
          locationNotes: person.readNullable('location_notes'),
          pin: latitude == null
              ? null
              : (latitude: latitude, longitude: person.read('longitude')),
          avatar: _readAvatar(person),
          firstVisitOn: firstVisit == null ? null : DateTime.parse(firstVisit),
          bestDay: person.readNullable('best_day'),
          bestTime: _clock(person.readNullable('best_time')),
        ),
        visits: [
          for (final visit in rows.skip(1))
            PastVisit(
              id: visit.read('id'),
              happenedAt: const UtcMillis().fromSql(visit.read('happened_at')),
              timeZone: visit.read('time_zone'),
              outcome: _enum(VisitOutcome.values, visit.read('outcome'))!,
              discussed: visit.readNullable('discussed'),
              nextTopic: visit.readNullable('next_topic'),
              authorName: visit.readNullable('author_name'),
            ),
        ],
      );
    },
  );

  @override
  Future<String> addPerson(PersonDetails details) async {
    final columns = _columns(details);
    final id = _uuid.v4();
    await _save(() async {
      final at = _stamp();
      await _db
          .into(_db.people)
          .insert(
            columns.copyWith(
              id: Value(id),
              stage: const Value(Stage.returnVisit),
              status: const Value(PersonStatus.active),
              createdAt: Value(at),
            ),
          );
    });
    return id;
  }

  @override
  Future<void> updatePerson(String personId, PersonDetails details) async {
    final columns = _columns(details);
    // Nothing may be written back onto a person who asked not to be called.
    await _changePerson(
      personId,
      columns,
      from: PersonStatus.values.toSet()..remove(PersonStatus.doNotCall),
    );
  }

  @override
  Future<void> updateVisit(
    String visitId, {
    required VisitOutcome outcome,
    required String discussed,
    required String nextTopic,
    DateTime? happenedAt,
  }) => _save(() async {
    final changed =
        await (_db.update(
          _db.visits,
        )..where((v) => v.id.equals(visitId))).write(
          VisitsCompanion(
            outcome: Value(outcome),
            discussed: Value(_text(discussed)),
            nextTopic: Value(_text(nextTopic)),
            happenedAt: Value.absentIfNull(happenedAt),
            updatedAt: Value(_stamp()),
          ),
        );
    if (changed == 0) throw _cannot;
  });

  @override
  Future<void> deleteVisit(String visitId) async {
    await _save(() async {
      await _delete(_db.visits, (v) => v.id.equals(visitId));
      await _dropUnusedMedia();
    });
    await _eraseTraces();
  }

  @override
  Future<void> deletePerson(String personId) async {
    await _save(() async {
      // The database deletes everything linked to them at the same time.
      final gone = await _delete(_db.people, (p) => p.id.equals(personId));
      if (gone == 0) return; // Already deleted.
      await _db
          .into(_db.deletedPeople)
          .insert(
            DeletedPeopleCompanion.insert(id: personId),
            mode: InsertMode.insertOrIgnore,
          );
      await _dropUnusedMedia();
      await _dropDraftItems();
      _db.markTablesUpdated(_db.allTables);
    });
    _undo.remove(personId);
    await _eraseTraces();
  }

  @override
  Future<void> markDoNotCall(String personId) async {
    await _save(() async {
      final changed =
          await (_db.update(
            _db.people,
          )..where((p) => p.id.equals(personId))).write(
            PeopleCompanion(
              name: const Value(''),
              gender: const Value(null),
              phone: const Value(null),
              email: const Value(null),
              locationNotes: const Value(null),
              avatarKind: const Value(null),
              avatarValue: const Value(null),
              firstVisitOn: const Value(null),
              bestDay: const Value(null),
              bestTime: const Value(null),
              stage: const Value(Stage.returnVisit),
              status: const Value(PersonStatus.doNotCall),
              updatedAt: Value(_stamp()),
            ),
          );
      if (changed == 0) throw _cannot;
      await _delete(_db.visits, (t) => t.personId.equals(personId));
      await _delete(_db.plannedVisits, (t) => t.personId.equals(personId));
      await _delete(_db.studies, (t) => t.personId.equals(personId));
      await _delete(_db.covers, (t) => t.personId.equals(personId));
      await _delete(_db.drafts, (t) => t.personId.equals(personId));
      await _dropUnusedMedia();
      await _dropDraftItems();
    });
    _undo.remove(personId);
    await _eraseTraces();
  }

  @override
  Future<void> undoDoNotCall(String personId, {required String name}) async =>
      _changePerson(
        personId,
        PeopleCompanion(
          name: Value(_name(name)),
          status: const Value(PersonStatus.active),
        ),
        from: {PersonStatus.doNotCall},
      );

  @override
  Future<void> markDoNotReturn(String personId) => _changePerson(
    personId,
    const PeopleCompanion(status: Value(PersonStatus.doNotReturn)),
    from: {PersonStatus.active, PersonStatus.doNotReturn},
  );

  @override
  Future<void> undoDoNotReturn(String personId) => _changePerson(
    personId,
    const PeopleCompanion(status: Value(PersonStatus.active)),
    from: {PersonStatus.active, PersonStatus.doNotReturn},
  );

  // --------------------------------------------------------- Opening hours

  /// Refreshes every open screen if the day has changed.
  void checkDay() {
    final today = _today;
    if (today == _day) return;
    _day = today;
    _dayChanged.add(null);
  }

  /// Runs [action] when the records close.
  void onClose(void Function() action) => _onClose.add(action);

  @override
  Future<void> close() async {
    _dayTimer.cancel();
    for (final action in _onClose) {
      action();
    }
    _onClose.clear();
    // Not awaited: a stream nobody listens to any more never finishes closing.
    for (final controller in _open.toList()) {
      unawaited(controller.close());
    }
    unawaited(_dayChanged.close());
    await _db.close();
  }

  // -------------------------------------------------------------- Helpers

  /// Runs [change] in one transaction. Everything is stored, or nothing is.
  Future<T> _save<T>(Future<T> Function() change) async {
    try {
      return await _db.transaction(change);
    } catch (error) {
      throw saveFailed(error);
    }
  }

  Future<T> _read<T>(Future<T> Function() query) async {
    try {
      return await query();
    } catch (_) {
      throw const ReadFailed();
    }
  }

  /// Reads at once, then again whenever [tables] or the day change, and emits
  /// only when the rows are different. Set [several] when [query] asks more than
  /// one thing, so that all of it is from the same moment.
  Stream<T> _watch<T>(
    List<TableInfo> tables,
    _Query query,
    T Function(List<QueryRow> rows) read, {
    bool several = false,
  }) {
    late final StreamController<T> controller;
    final sources = <StreamSubscription<void>>[];
    List<QueryRow>? last;
    var dayOfLast = _day;
    var reading = false;
    var stale = false;

    Future<void> refresh() async {
      if (reading) {
        stale = true;
        return;
      }
      reading = true;
      do {
        stale = false;
        try {
          final day = _today;
          final rows = await _inTurn(
            query,
            several: several,
            later: controller.isPaused,
          );
          if (controller.isClosed) return;
          // A read that began before midnight is out of date after it.
          if (day != _today) {
            stale = true;
          } else if (last == null ||
              day != dayOfLast ||
              !_sameRows(last!, rows)) {
            last = rows;
            dayOfLast = day;
            controller.add(read(rows));
          }
        } catch (_) {
          if (controller.isClosed) return;
          last = null;
          controller.addError(const ReadFailed());
        }
      } while (stale);
      reading = false;
    }

    controller = StreamController<T>(
      onListen: () {
        _open.add(controller);
        sources
          ..add(
            _db
                .tableUpdates(TableUpdateQuery.onAllTables(tables))
                .listen((_) => refresh()),
          )
          ..add(_dayChanged.stream.listen((_) => refresh()));
        refresh();
      },
      onCancel: () async {
        _open.remove(controller);
        for (final source in sources) {
          unawaited(source.cancel());
        }
      },
    );
    return controller.stream;
  }

  /// Runs [query] at once if nothing else is being read. Queries that arrive in
  /// the meantime, such as every open screen's after a save, then run together:
  /// in a browser each trip to the records opens and closes the file. A screen
  /// that is covered by another one comes [later].
  Future<List<QueryRow>> _inTurn(
    _Query query, {
    required bool several,
    required bool later,
  }) {
    final asked = (
      query: query,
      several: several,
      answer: Completer<List<QueryRow>>(),
    );
    (later ? _askedLater : _asked).add(asked);
    if (!_answering) {
      _answering = true;
      scheduleMicrotask(_answerAll);
    }
    return asked.answer.future;
  }

  Future<void> _answerAll() async {
    while (_asked.isNotEmpty || _askedLater.isNotEmpty) {
      final waiting = _asked.isNotEmpty ? _asked : _askedLater;
      final now = waiting.toList();
      waiting.clear();
      Future<void> answer() async {
        for (final asked in now) {
          try {
            asked.answer.complete(await asked.query());
          } catch (error, stack) {
            asked.answer.completeError(error, stack);
          }
        }
      }

      try {
        await (now.length > 1 || now.single.several
            ? _db.transaction(answer)
            : answer());
      } catch (error, stack) {
        for (final asked in now) {
          if (!asked.answer.isCompleted) {
            asked.answer.completeError(error, stack);
          }
        }
      }
    }
    _answering = false;
  }

  Future<int> _delete<T extends Table, R>(
    TableInfo<T, R> table,
    Expression<bool> Function(T) where,
  ) => (_db.delete(table)..where(where)).go();

  /// Removes pictures and recordings that nothing points at any more. Call it
  /// inside the save that removed or replaced what did. A recording that waits
  /// for its visit is named after its person, and goes when they go.
  Future<void> _dropUnusedMedia() => _db.customUpdate(
    'DELETE FROM media WHERE name NOT IN (SELECT file_name FROM voice_notes) '
    'AND name NOT IN (SELECT avatar_value FROM people '
    'WHERE avatar_value IS NOT NULL) '
    "AND NOT (name LIKE 'draft.%' AND substr(name, 7, 36) IN "
    "(SELECT id FROM people WHERE status <> 'do_not_call'))",
    updates: {_db.media},
    updateKind: UpdateKind.delete,
  );

  /// Deleted words can linger in the write-ahead log. This empties it.
  Future<void> _eraseTraces() async {
    try {
      await _db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    } catch (_) {
      // The record is already gone. The log empties itself later.
    }
  }

  /// Throws unless the person exists and has not asked to be left alone.
  Future<void> _mayWriteAbout(String personId) async {
    final people = _db.select(_db.people)..where((p) => p.id.equals(personId));
    final person = await people.getSingleOrNull();
    if (person == null || person.status == PersonStatus.doNotCall) {
      throw _cannot;
    }
  }

  Future<void> _changePerson(
    String personId,
    PeopleCompanion columns, {
    required Set<PersonStatus> from,
  }) => _save(() async {
    final update = _db.update(_db.people)
      ..where((p) => p.id.equals(personId) & p.status.isInValues(from));
    if (await update.write(columns.copyWith(updatedAt: Value(_stamp()))) == 0) {
      throw _cannot;
    }
  });

  PeopleCompanion _columns(PersonDetails d) => PeopleCompanion(
    name: Value(_name(d.name)),
    gender: Value(d.gender),
    phone: Value(_text(d.phone)),
    email: Value(_text(d.email)),
    address: Value(_text(d.address)),
    locationNotes: Value(_text(d.locationNotes)),
    latitude: Value(d.pin?.latitude),
    longitude: Value(d.pin?.longitude),
    avatarKind: Value(d.avatar?.kind),
    avatarValue: Value(d.avatar?.value),
    firstVisitOn: Value(
      d.firstVisitOn == null ? null : _date(LocalSlot.of(d.firstVisitOn!)),
    ),
    bestDay: Value(d.bestDay),
    bestTime: Value(
      d.bestTime == null ? null : _time(d.bestTime!.hour, d.bestTime!.minute),
    ),
    updatedAt: Value(_stamp()),
  );

  /// Whole milliseconds, which is what the database keeps.
  DateTime _stamp() => DateTime.fromMillisecondsSinceEpoch(
    now().millisecondsSinceEpoch,
    isUtc: true,
  );

  LocalSlot get _today {
    final t = now();
    return LocalSlot(t.year, t.month, t.day, 0, 0);
  }

  String? _lastZone;

  /// Never holds up a save for long: a visit matters more than its zone.
  Future<String> _timeZone() async {
    try {
      final zone = _askTimeZone().then((zone) => _lastZone = zone);
      return await zone.timeout(
        Duration(milliseconds: _lastZone == null ? 1000 : 50),
      );
    } catch (_) {
      return _lastZone ?? 'Etc/Unknown';
    }
  }
}

class _Undo {
  const _Undo(
    this.visitId,
    this.before,
    this.after,
    this.draft,
    this.draftItems,
    this.toolbox,
  );
  final String visitId;
  final List<PlanRow> before;
  final List<PlanRow> after;
  final DraftRow? draft;
  final SettingRow? draftItems;
  final List<_ToolboxChange> toolbox;
}

const _cannot = SaveFailed(SaveProblem.unknown);

/// The best day and time, or the same weekday and time as the visit that was
/// [due], or as [now] when none was. Always the first such day after today.
/// Days are counted on a calendar, not in hours, so clock changes and the ends
/// of months cannot move them.
LocalSlot suggestNext(
  LocalSlot now, {
  LocalSlot? due,
  int? bestDay,
  ({int hour, int minute})? bestTime,
}) {
  final today = now.dayUtc;
  final usual = due ?? now;
  final weekday = bestDay ?? usual.dayUtc.weekday;
  final ahead = (weekday - today.weekday + 6) % 7 + 1;
  final day = DateTime.utc(today.year, today.month, today.day + ahead);
  return LocalSlot(
    day.year,
    day.month,
    day.day,
    bestTime?.hour ?? usual.hour,
    bestTime?.minute ?? usual.minute,
  );
}

const _coveringFor = '''
(SELECT c.friend_name FROM covers c
      WHERE c.person_id = p.id AND c.role = 'friend' AND c.state = 'active'
      ORDER BY c.created_at DESC LIMIT 1) AS covering_for''';

const _summary =
    '''
SELECT p.*, v.local_date, v.local_time, $_coveringFor
FROM people p LEFT JOIN planned_visits v ON p.status = 'active' AND v.id = (
  SELECT x.id FROM planned_visits x
  WHERE x.person_id = p.id AND x.state = 'planned'
  ORDER BY x.local_date, x.local_time LIMIT 1)''';

PersonSummary _readSummary(QueryRow row) {
  final date = row.readNullable<String>('local_date');
  return PersonSummary(
    id: row.read('id'),
    name: row.read('name'),
    stage: _enum(Stage.values, row.read('stage'))!,
    status: _enum(PersonStatus.values, row.read('status'))!,
    avatar: _readAvatar(row),
    address: row.readNullable('address'),
    due: date == null ? null : _slot(date, row.read('local_time')),
    coveringFor: row.readNullable('covering_for'),
  );
}

({AvatarKind kind, String value})? _readAvatar(QueryRow row) {
  final kind = _enum(AvatarKind.values, row.readNullable('avatar_kind'));
  return kind == null ? null : (kind: kind, value: row.read('avatar_value'));
}

T? _enum<T extends Enum>(List<T> values, String? stored) =>
    stored == null ? null : WireEnum(values).fromSql(stored);

bool _sameRows(List<QueryRow> a, List<QueryRow> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!mapEquals(a[i].data, b[i].data)) return false;
  }
  return true;
}

/// Someone who types "study" or "overdue" is looking for those people too.
String? _kindOf(String search, String today) {
  final typed = search.trim().toLowerCase();
  if (typed.length < 4) return null;
  for (final (words, condition) in [
    ('study', "p.stage = 'study'"),
    ('bible study', "p.stage = 'study'"),
    ('overdue', "v.local_date < '$today'"),
    ('do not call', "p.status = 'do_not_call'"),
    ('do not return', "p.status = 'do_not_return'"),
  ]) {
    if (words.startsWith(typed)) return '($condition)';
  }
  return null;
}

/// What to look for. SQLite ignores case only in plain English letters, so
/// other alphabets are also tried in lower case, in capitals and with a
/// capital first letter.
List<String> _patterns(String search) {
  final text = search.trim();
  if (text.isEmpty) return const [];
  final lower = text.toLowerCase();
  return {
    text,
    if (text.codeUnits.any((c) => c > 127)) ...[
      lower,
      text.toUpperCase(),
      lower.replaceFirstMapped(
        RegExp('.', unicode: true),
        (m) => m[0]!.toUpperCase(),
      ),
    ],
  }.map((t) {
    final literal = t.replaceAllMapped(RegExp(r'[\\%_]'), (m) => '\\${m[0]}');
    return '%$literal%';
  }).toList();
}

String _name(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) throw const NameRequired();
  return trimmed;
}

String? _text(String? text) {
  final trimmed = text?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

String _two(int n) => n.toString().padLeft(2, '0');

String _date(LocalSlot s) =>
    '${s.year.toString().padLeft(4, '0')}-${_two(s.month)}-${_two(s.day)}';

String _time(int hour, int minute) => '${_two(hour)}:${_two(minute)}';

/// Refuses a day or time that is not on the calendar, such as 30 February.
({String date, String time}) _checked(LocalSlot s) {
  final day = s.dayUtc;
  final real =
      day.year == s.year &&
      day.month == s.month &&
      day.day == s.day &&
      s.hour >= 0 &&
      s.hour < 24 &&
      s.minute >= 0 &&
      s.minute < 60;
  if (!real) throw _cannot;
  return (date: _date(s), time: _time(s.hour, s.minute));
}

({int hour, int minute})? _clock(String? time) => time == null
    ? null
    : (
        hour: int.parse(time.substring(0, 2)),
        minute: int.parse(time.substring(3)),
      );

LocalSlot _slot(String date, String time) => LocalSlot(
  int.parse(date.substring(0, 4)),
  int.parse(date.substring(5, 7)),
  int.parse(date.substring(8)),
  int.parse(time.substring(0, 2)),
  int.parse(time.substring(3)),
);

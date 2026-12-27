part of '../drift_records.dart';

/// Stored instead of offsets when someone wants no reminder for one visit. No
/// rows at all means the choice in the settings.
const _noReminder = -1;

/// Planned visits, reminders, ministry hours and pins.
extension RecordsPlans on DriftRecords {
  // ------------------------------------------------------------- Calendar

  Stream<MonthView> watchMonth(int year, int month) {
    final first = _date(LocalSlot(year, month, 1, 0, 0));
    final last = _date(LocalSlot.of(DateTime.utc(year, month + 1, 0)));
    return _watch(
      [_db.people, _db.plannedVisits, _db.visits, _db.covers, _db.ministryDays],
      () => _db.transaction(
        () async => [
          ...await _db
              .customSelect(
                '''
SELECT 'plan' AS sort, v.id, p.id AS person_id, p.name, v.local_date,
  v.local_time, $_coveringFor
FROM planned_visits v JOIN people p ON p.id = v.person_id
WHERE v.state = 'planned' AND p.status = 'active'
  AND v.local_date BETWEEN ?1 AND ?2''',
                variables: [Variable(first), Variable(last)],
              )
              .get(),
          ...await _db.customSelect(
            '''
SELECT 'visit' AS sort, v.id, p.id AS person_id, p.name, v.happened_at,
  v.outcome, NULL AS covering_for
FROM visits v JOIN people p ON p.id = v.person_id
WHERE v.happened_at >= ?1 AND v.happened_at < ?2''',
            variables: _monthBounds(year, month),
          ).get(),
          ...await _db
              .customSelect(
                '''
SELECT 'time' AS sort, local_date, sum(minutes) AS minutes,
  group_concat(note, char(10)) AS note
FROM ministry_days WHERE local_date BETWEEN ?1 AND ?2 GROUP BY local_date''',
                variables: [Variable(first), Variable(last)],
              )
              .get(),
        ],
      ),
      _readMonth,
    );
  }

  MonthView _readMonth(List<QueryRow> rows) {
    final visits = <int, List<DayVisit>>{};
    final time = <int, MinistryTime>{};
    for (final row in rows) {
      switch (row.read<String>('sort')) {
        case 'time':
          final day = _slot(row.read('local_date'), '00:00').day;
          time[day] = MinistryTime(
            row.read('minutes'),
            row.readNullable('note'),
          );
        case final sort:
          final plan = sort == 'plan';
          final slot = plan
              ? _slot(row.read('local_date'), row.read('local_time'))
              : LocalSlot.of(
                  const UtcMillis().fromSql(row.read('happened_at')).toLocal(),
                );
          (visits[slot.day] ??= []).add(
            DayVisit(
              personId: row.read('person_id'),
              name: row.read('name'),
              slot: slot,
              visitId: plan ? null : row.read('id'),
              outcome: plan
                  ? null
                  : _enum(VisitOutcome.values, row.read('outcome')),
              coveringFor: row.readNullable('covering_for'),
            ),
          );
      }
    }
    for (final day in visits.values) {
      day.sort((a, b) {
        final byTime = a.slot.compareTo(b.slot);
        return byTime != 0 ? byTime : a.name.compareTo(b.name);
      });
    }
    return MonthView(visits: visits, time: time);
  }

  /// The first moment of the month here, and of the next one.
  List<Variable<int>> _monthBounds(int year, int month) => [
    Variable(DateTime(year, month).millisecondsSinceEpoch),
    Variable(DateTime(year, month + 1).millisecondsSinceEpoch),
  ];

  Stream<MonthSummary> watchSummary(int year, int month) {
    final day = LocalSlot(year, month, 1, 0, 0);
    final from = _date(day);
    final to = _date(LocalSlot.of(DateTime.utc(year, month + 1, 0)));
    return _watch(
      [_db.visits, _db.people, _db.ministryDays],
      () => _db
          .customSelect(
            '''
SELECT count(*) AS visits,
  count(DISTINCT CASE WHEN p.stage = 'study' THEN p.id END) AS studies,
  (SELECT coalesce(sum(minutes), 0) FROM ministry_days
    WHERE local_date BETWEEN ?3 AND ?4) AS minutes
FROM visits v JOIN people p ON p.id = v.person_id
WHERE v.happened_at >= ?1 AND v.happened_at < ?2
  AND v.outcome = 'met' AND v.author_name IS NULL''',
            variables: [
              ..._monthBounds(year, month),
              Variable(from),
              Variable(to),
            ],
          )
          .get(),
      (rows) => MonthSummary(
        visits: rows.single.read('visits'),
        studies: rows.single.read('studies'),
        minutes: rows.single.read('minutes'),
      ),
    );
  }

  // ---------------------------------------------------------------- Plans

  Future<PlanRow?> _openPlan(String personId) =>
      (_db.select(_db.plannedVisits)
            ..where(
              (p) =>
                  p.personId.equals(personId) &
                  p.state.equalsValue(PlanState.planned),
            )
            ..orderBy([
              (p) => OrderingTerm(expression: p.localDate),
              (p) => OrderingTerm(expression: p.localTime),
            ])
            ..limit(1))
          .getSingleOrNull();

  /// The person's earliest open plan, which is the one People shows.
  Future<OpenPlan?> openPlan(String personId) => _read(() async {
    final plan = await _openPlan(personId);
    if (plan == null) return null;
    final rows = await (_db.select(
      _db.reminders,
    )..where((r) => r.plannedVisitId.equals(plan.id))).get();
    return OpenPlan(
      id: plan.id,
      slot: _slot(plan.localDate, plan.localTime),
      before: rows.isEmpty
          ? null
          : _offsets([for (final row in rows) row.offsetMinutes]),
    );
  });

  /// Plans a visit. An earlier plan with the same person is moved, not kept
  /// next to the new one. [before] is null for the reminders in the settings.
  Future<void> planVisit(
    String personId,
    LocalSlot slot, {
    List<int>? before,
  }) async {
    final zone = await _timeZone();
    await _save(() async {
      final people = _db.select(_db.people)
        ..where((p) => p.id.equals(personId));
      final person = await people.getSingleOrNull();
      if (person?.status != PersonStatus.active) throw _cannot;
      final when = _checked(slot);
      final at = _stamp();
      final old = await _openPlan(personId);
      var id = old?.id ?? _uuid.v4();
      final same =
          old?.localDate == when.date &&
          old?.localTime == when.time &&
          old?.timeZone == zone;
      if (!same) {
        if (old != null) {
          id = _uuid.v4();
          await _db
              .update(_db.plannedVisits)
              .replace(old.copyWith(state: PlanState.moved, updatedAt: at));
        }
        await _db
            .into(_db.plannedVisits)
            .insert(
              PlanRow(
                id: id,
                personId: personId,
                localDate: when.date,
                localTime: when.time,
                timeZone: zone,
                state: PlanState.planned,
                createdAt: at,
                updatedAt: at,
              ),
            );
      }
      await _delete(_db.reminders, (r) => r.plannedVisitId.equals(id));
      if (before == null) return;
      for (final minutes in before.isEmpty ? [_noReminder] : before) {
        await _db
            .into(_db.reminders)
            .insert(
              RemindersCompanion.insert(
                id: _uuid.v4(),
                plannedVisitId: id,
                offsetMinutes: minutes,
                createdAt: at,
                updatedAt: at,
              ),
            );
      }
    });
  }

  /// Does nothing when the plan is no longer open.
  Future<void> cancelPlan(String planId) => _save(() async {
    await (_db.update(_db.plannedVisits)..where(
          (p) => p.id.equals(planId) & p.state.equalsValue(PlanState.planned),
        ))
        .write(
          PlannedVisitsCompanion(
            state: const Value(PlanState.cancelled),
            updatedAt: Value(_stamp()),
          ),
        );
  });

  // ---------------------------------------------------------------- Hours

  /// [date] is `YYYY-MM-DD`.
  Future<MinistryTime?> ministryTime(String date) => _read(() async {
    final rows = await (_db.select(
      _db.ministryDays,
    )..where((d) => d.localDate.equals(date))).get();
    if (rows.isEmpty) return null;
    final notes = [for (final row in rows) ?row.note];
    return MinistryTime(
      rows.fold(0, (sum, row) => sum + row.minutes),
      notes.isEmpty ? null : notes.join('\n'),
    );
  });

  /// Replaces the day's time. No minutes and no note removes the day.
  Future<void> saveMinistryTime(
    String date,
    MinistryTime time, {
    PioneerKind? kind,
  }) => _save(() async {
    final day = DateTime.tryParse(date);
    if (day == null || _date(LocalSlot.of(day)) != date || time.minutes < 0) {
      throw _cannot;
    }
    final days = _db.select(_db.ministryDays)
      ..where((d) => d.localDate.equals(date));
    final old = await days.get();
    await _delete(_db.ministryDays, (d) => d.localDate.equals(date));
    final note = _text(time.note);
    if (time.minutes == 0 && note == null) return;
    final at = _stamp();
    await _db
        .into(_db.ministryDays)
        .insert(
          MinistryDaysCompanion.insert(
            id: old.firstOrNull?.id ?? _uuid.v4(),
            localDate: date,
            minutes: time.minutes,
            kind: Value(kind?.name ?? old.firstOrNull?.kind),
            campaign: Value(old.firstOrNull?.campaign),
            note: Value(note),
            createdAt: old.firstOrNull?.createdAt ?? at,
            updatedAt: at,
          ),
        );
  });

  Stream<PioneerSetting> watchPioneer() => _watch(
    [_db.settings],
    () => _settingsLike('pioneer.%'),
    (rows) {
      final values = _readSettings(rows);
      final kind = PioneerKind.values.asNameMap()[values['pioneer.kind'] ?? ''];
      return PioneerSetting(
        kind: kind,
        goalHours: kind == null
            ? null
            : int.tryParse(values['pioneer.goal.${kind.name}'] ?? '') ??
                  _suggestedGoal[kind],
      );
    },
  );

  Future<void> savePioneerKind(PioneerKind? kind) =>
      saveSetting('pioneer.kind', kind?.name);

  Future<void> saveGoal(PioneerKind kind, int hours) =>
      saveSetting('pioneer.goal.${kind.name}', '$hours');

  // ------------------------------------------------------------ Reminders

  /// The choices and every open plan that may be reminded about, together, so
  /// that nothing is scheduled from half of a change.
  Stream<(ReminderChoices, List<PlanToRemember>)> watchReminders() => _watch(
    [_db.people, _db.plannedVisits, _db.reminders, _db.settings],
    () => _db.transaction(
      () async => [
        ...await _settingsLike('reminders.%'),
        ...await _db
            .customSelect(
              '''
SELECT NULL AS "key", v.id, p.id AS person_id, p.name, v.local_date,
  v.local_time, v.nudge_minutes,
  (SELECT group_concat(r.offset_minutes) FROM reminders r
    WHERE r.planned_visit_id = v.id) AS before
FROM planned_visits v JOIN people p ON p.id = v.person_id
WHERE v.state = 'planned' AND p.status = 'active' AND v.local_date >= ?1
ORDER BY v.local_date, v.local_time, v.id''',
              // A nudge can be due just after midnight.
              variables: [Variable(_date(_yesterday))],
            )
            .get(),
      ],
    ),
    (rows) => (
      _readChoices(rows.where((r) => r.data['key'] != null).toList()),
      [
        for (final row in rows)
          if (row.data['key'] == null)
            PlanToRemember(
              id: row.read('id'),
              personId: row.read('person_id'),
              name: row.read('name'),
              slot: _slot(row.read('local_date'), row.read('local_time')),
              before: _readOffsets(row.readNullable('before')),
              nudgeAfter: row.readNullable('nudge_minutes'),
            ),
      ],
    ),
  );

  Stream<ReminderChoices> watchReminderChoices() =>
      _watch([_db.settings], () => _settingsLike('reminders.%'), _readChoices);

  Future<void> saveReminderChoice({
    bool? wanted,
    bool? asked,
    List<int>? before,
    int? nudgeAfter,
    bool? showNames,
  }) => _save(() async {
    for (final (key, value) in [
      ('on', wanted?.toString()),
      ('asked', asked?.toString()),
      ('before', before?.join(',')),
      ('nudge', nudgeAfter?.toString()),
      ('names', showNames?.toString()),
    ]) {
      if (value != null) await saveSetting('reminders.$key', value);
    }
  });

  ReminderChoices _readChoices(List<QueryRow> rows) {
    final values = _readSettings(rows);
    const usual = ReminderChoices();
    return ReminderChoices(
      wanted: values['reminders.on'] == 'true',
      asked: values['reminders.asked'] == 'true',
      before: _readOffsets(values['reminders.before']) ?? usual.before,
      nudgeAfter:
          int.tryParse(values['reminders.nudge'] ?? '') ?? usual.nudgeAfter,
      showNames: values['reminders.names'] != 'false',
    );
  }

  LocalSlot get _yesterday {
    final t = _today;
    return LocalSlot.of(DateTime.utc(t.year, t.month, t.day - 1));
  }

  Future<List<QueryRow>> _settingsLike(String pattern) => _db
      .customSelect(
        'SELECT "key", value FROM settings WHERE "key" LIKE ?1',
        variables: [Variable(pattern)],
      )
      .get();

  // ----------------------------------------------------------------- Pins

  Stream<List<PinnedPerson>> watchPins() => _watch(
    [_db.people, _db.plannedVisits, _db.covers],
    () => _db.customSelect('''
SELECT s.*, (SELECT c.friend_name FROM covers c
    WHERE c.person_id = s.id AND c.role = 'owner' AND c.state = 'active'
    ORDER BY c.created_at DESC LIMIT 1) AS with_friend
FROM ($_summary) s WHERE s.latitude IS NOT NULL
ORDER BY s.status <> 'active', s.local_date IS NULL, s.local_date,
  s.local_time, s.name COLLATE NOCASE, s.id''').get(),
    (rows) => [
      for (final row in rows)
        PinnedPerson(
          id: row.read('id'),
          name: row.read('name'),
          status: _enum(PersonStatus.values, row.read('status'))!,
          stage: _enum(Stage.values, row.read('stage'))!,
          pin: (
            latitude: row.read('latitude'),
            longitude: row.read('longitude'),
          ),
          avatar: _readAvatar(row),
          address: row.readNullable('address'),
          due: row.readNullable<String>('local_date') == null
              ? null
              : _slot(row.read('local_date'), row.read('local_time')),
          coveringFor: row.readNullable('covering_for'),
          withFriend: row.readNullable('with_friend'),
        ),
    ],
  );

  /// Puts the person at this place, and changes nothing else about them.
  Future<void> setPin(
    String personId,
    ({double latitude, double longitude}) pin,
  ) => _changePerson(
    personId,
    PeopleCompanion(
      latitude: Value(pin.latitude),
      longitude: Value(pin.longitude),
    ),
    from: {PersonStatus.active, PersonStatus.doNotReturn},
  );

  /// A person's picture, or null when it is not there.
  Future<Uint8List?> picture(String name) => _read(() async {
    final rows = _db.select(_db.media)..where((m) => m.name.equals(name));
    return (await rows.getSingleOrNull())?.bytes;
  });
}

/// Only a suggestion, and always editable. See docs/decisions/0008-reminders-and-hour-goals.md
/// for why the other kinds have none.
const _suggestedGoal = {PioneerKind.regular: 50};

Map<String, String> _readSettings(List<QueryRow> rows) => {
  for (final row in rows) row.read('key'): row.read('value'),
};

/// Longest before first, without repeats and without the mark for none.
List<int> _offsets(Iterable<int> minutes) =>
    minutes.where((m) => m >= 0).toSet().toList()
      ..sort((a, b) => b.compareTo(a));

List<int>? _readOffsets(String? text) => text == null
    ? null
    : _offsets([for (final part in text.split(',')) ?int.tryParse(part)]);

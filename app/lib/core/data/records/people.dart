part of '../drift_records.dart';

/// Studies, the toolbox, voice notes and pictures.
extension RecordsPeople on DriftRecords {
  // --------------------------------------------------------------- A person

  Stream<PersonMore?> watchPersonMore(String personId) => _watch(
    [
      _db.people,
      _db.studies,
      _db.covers,
      _db.visits,
      _db.visitItems,
      _db.toolboxItems,
    ],
    () => _db
        .customSelect(
          '''
SELECT p.updated_at, s.id AS study, s.publication, s.lesson, s.progress_note,
  s.created_at AS study_since, i.title, i.covered,
  (SELECT c.friend_name FROM covers c
    WHERE c.person_id = p.id AND c.role = 'owner' AND c.state = 'active'
    ORDER BY c.created_at DESC LIMIT 1) AS friend
FROM people p
LEFT JOIN studies s ON p.stage = 'study' AND s.id = $_latestStudy
LEFT JOIN (
  SELECT t.title, x.covered FROM visit_items x
  JOIN visits v ON v.id = x.visit_id
  JOIN toolbox_items t ON t.id = x.toolbox_item_id
  WHERE v.person_id = ?1 AND x.covered IS NOT NULL
  ORDER BY v.happened_at DESC, x.updated_at DESC LIMIT 1) i
WHERE p.id = ?1''',
          variables: [Variable(personId)],
        )
        .get(),
    (rows) {
      final row = rows.firstOrNull;
      if (row == null) return null;
      final title = row.readNullable<String>('title');
      final since = row.readNullable<int>('study_since');
      return PersonMore(
        changedAt: const UtcMillis().fromSql(row.read('updated_at')),
        study: row.readNullable<String>('study') == null
            ? null
            : Study(
                publication: row.readNullable('publication') ?? '',
                lesson: row.readNullable('lesson') ?? '',
                progress: row.readNullable('progress_note') ?? '',
              ),
        studySince: since == null ? null : const UtcMillis().fromSql(since),
        friend: row.readNullable('friend'),
        lastShown: title == null
            ? null
            : (title: title, covered: row.read('covered')),
      );
    },
  );

  /// Adds a person, or changes one when [id] is given, with their picture, in
  /// one save. [picture] replaces the avatar in [details]. With [restore], a
  /// Do not call person is made active again first.
  Future<String> savePerson(
    PersonDetails details, {
    String? id,
    bool restore = false,
    Stage stage = Stage.returnVisit,
    Uint8List? picture,
  }) async {
    _name(details.name); // Refused before anything is written.
    return _save(() async {
      var all = details;
      if (picture != null) {
        final name = '${_uuid.v4()}.jpg';
        await _putMedia(name, picture);
        all = details.withAvatar((kind: AvatarKind.photo, value: name));
      }
      final String person;
      if (id == null) {
        person = await addPerson(all);
      } else {
        person = id;
        if (restore) await undoDoNotCall(id, name: all.name);
        await updatePerson(id, all);
      }
      await _setStage(person, stage);
      await _dropUnusedMedia();
      return person;
    });
  }

  Future<void> saveStudy(String personId, Study study) => _save(() async {
    await _mayWriteAbout(personId);
    await _setStage(personId, Stage.study);
    await (_db.update(_db.studies)..where(
          (s) =>
              s.personId.equals(personId) &
              const CustomExpression('id = $_latestStudyHere'),
        ))
        .write(
          StudiesCompanion(
            publication: Value(_text(study.publication)),
            lesson: Value(_text(study.lesson)),
            progressNote: Value(_text(study.progress)),
            updatedAt: Value(_stamp()),
          ),
        );
  });

  /// The history stays as it is. A study that was stopped keeps its lesson, so
  /// starting it again picks it up.
  Future<void> _setStage(String personId, Stage stage) async {
    final at = _stamp();
    await (_db.update(_db.people)..where(
          (p) => p.id.equals(personId) & p.stage.equalsValue(stage).not(),
        ))
        .write(PeopleCompanion(stage: Value(stage), updatedAt: Value(at)));
    if (stage != Stage.study) return;
    final studies = _db.select(_db.studies)
      ..where((s) => s.personId.equals(personId))
      ..limit(1);
    if (await studies.getSingleOrNull() != null) return;
    await _db
        .into(_db.studies)
        .insert(
          StudiesCompanion.insert(
            id: _uuid.v4(),
            personId: personId,
            createdAt: at,
            updatedAt: at,
          ),
        );
  }

  /// Not null when the visit just logged was the third, sixth or later third
  /// time in a row that nobody was home.
  Future<Misses?> missesInARow(String personId) => _read(() async {
    final rows = await _db
        .customSelect(
          '''
SELECT p.name, v.happened_at FROM visits v JOIN people p ON p.id = v.person_id
WHERE p.id = ?1 AND v.outcome = 'not_home' AND v.happened_at > coalesce(
  (SELECT max(m.happened_at) FROM visits m
    WHERE m.person_id = ?1 AND m.outcome = 'met'), -9e18)
ORDER BY v.happened_at DESC''',
          variables: [Variable(personId)],
        )
        .get();
    if (rows.isEmpty || rows.length % 3 != 0) return null;
    return Misses(
      count: rows.length,
      name: rows.first.read('name'),
      usual: usualTime([
        for (final row in rows)
          const UtcMillis().fromSql(row.read('happened_at')).toLocal(),
      ]),
    );
  });

  Stream<int> watchPeopleCount() => _watch(
    [_db.people],
    () => _db.customSelect('SELECT count(*) AS n FROM people').get(),
    (rows) => rows.single.read('n'),
  );

  // --------------------------------------------------------- Left or shown

  Stream<List<VisitItem>> watchItems(String visitId) => _watch(
    [_db.visitItems, _db.toolboxItems],
    () => _db
        .customSelect(
          '''
SELECT x.id, t.title, t.link, x.covered FROM visit_items x
JOIN toolbox_items t ON t.id = x.toolbox_item_id
WHERE x.visit_id = ?1 ORDER BY x.created_at, x.rowid''',
          variables: [Variable(visitId)],
        )
        .get(),
    (rows) => [
      for (final row in rows)
        VisitItem(
          id: row.read('id'),
          title: row.read('title'),
          link: row.readNullable('link'),
          covered: row.readNullable('covered'),
        ),
    ],
  );

  /// Items used at other visits and not yet at this one, latest first.
  /// Without a visit, every item in the toolbox.
  Stream<List<PastItem>> watchPastItems(String personId, String? visitId) =>
      _watch(
        [_db.visitItems, _db.toolboxItems, _db.visits],
        () => _db
            .customSelect(
              '''
SELECT t.id, t.title, t.link,
  coalesce((SELECT max(v.happened_at) FROM visit_items x
    JOIN visits v ON v.id = x.visit_id WHERE x.toolbox_item_id = t.id),
    t.last_used_at) AS used,
  (SELECT x.covered FROM visit_items x JOIN visits v ON v.id = x.visit_id
    WHERE x.toolbox_item_id = t.id AND v.person_id = ?1
    ORDER BY v.happened_at DESC LIMIT 1) AS covered
FROM toolbox_items t
WHERE t.id NOT IN (SELECT toolbox_item_id FROM visit_items WHERE visit_id = ?2)
ORDER BY used DESC, t.title COLLATE NOCASE''',
              variables: [Variable(personId), Variable(visitId)],
            )
            .get(),
        (rows) => [
          for (final row in rows)
            PastItem(
              itemId: row.read('id'),
              title: row.read('title'),
              link: row.readNullable('link'),
              lastUsed: switch (row.readNullable<int>('used')) {
                final used? => const UtcMillis().fromSql(used),
                null => null,
              },
              coveredHere: row.readNullable('covered'),
            ),
        ],
      );

  /// Adds what was typed, which may be a title, a link or both. The same thing
  /// typed twice is one item in the toolbox.
  Future<void> addItem(String visitId, String typed) async {
    final item = readItem(typed);
    if (item.title.isEmpty) return;
    await _save(() => _putItem(visitId, item));
  }

  /// Part of a save. Returns what it changed in the toolbox.
  Future<_ToolboxChange> _putItem(String visitId, Item item) async {
    final (:title, :link) = item;
    final same =
        await (_db.select(_db.toolboxItems)
              ..where(
                (t) => link != null
                    ? t.link.equals(link)
                    : t.title.lower().equalsExp(Constant(title).lower()) &
                          t.link.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    final at = _stamp();
    final id = same?.id ?? _uuid.v4();
    if (same == null) {
      await _db
          .into(_db.toolboxItems)
          .insert(
            ToolboxItemsCompanion.insert(
              id: id,
              title: title,
              link: Value(link),
              createdAt: at,
              updatedAt: at,
            ),
          );
    }
    await useItem(visitId, id);
    return (before: same, after: (await _toolboxItem(id))!);
  }

  Future<ToolboxItemRow?> _toolboxItem(String id) => (_db.select(
    _db.toolboxItems,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Part of undoing a visit, once the visit is gone. An item that was used or
  /// renamed since then stays as it is.
  Future<void> _undoToolbox(List<_ToolboxChange> changes) async {
    for (final (:before, :after) in changes.reversed) {
      if (await _toolboxItem(after.id) != after) continue;
      if (before != null) {
        await _db.update(_db.toolboxItems).replace(before);
        continue;
      }
      final elsewhere = await (_db.select(
        _db.visitItems,
      )..where((x) => x.toolboxItemId.equals(after.id))).get();
      if (elsewhere.isEmpty) {
        await _delete(_db.toolboxItems, (t) => t.id.equals(after.id));
      }
    }
  }

  /// Part of the save that keeps a draft. Writes only what is different,
  /// because a draft is stored again and again while someone types.
  Future<void> _putDraftItems(String personId, List<Item> items) async {
    final key = '$_draftItems$personId';
    final value = items.isEmpty
        ? null
        : jsonEncode([
            for (final (:title, :link) in items)
              {'title': title, 'link': ?link},
          ]);
    if (await readSetting(key) != value) await saveSetting(key, value);
  }

  /// Items of a draft go when their draft goes.
  Future<void> _dropDraftItems() => _db.customUpdate(
    "DELETE FROM settings WHERE key LIKE '$_draftItems%' "
    'AND substr(key, ${_draftItems.length + 1}) '
    'NOT IN (SELECT person_id FROM drafts)',
    updates: {_db.settings},
    updateKind: UpdateKind.delete,
  );

  Future<void> useItem(String visitId, String itemId) => _save(() async {
    final already =
        await (_db.select(_db.visitItems)..where(
              (x) => x.visitId.equals(visitId) & x.toolboxItemId.equals(itemId),
            ))
            .get();
    if (already.isNotEmpty) return;
    final at = _stamp();
    await _db
        .into(_db.visitItems)
        .insert(
          VisitItemsCompanion.insert(
            id: _uuid.v4(),
            visitId: visitId,
            toolboxItemId: itemId,
            createdAt: at,
            updatedAt: at,
          ),
        );
    await (_db.update(
      _db.toolboxItems,
    )..where((t) => t.id.equals(itemId))).write(
      ToolboxItemsCompanion(lastUsedAt: Value(at), updatedAt: Value(at)),
    );
  });

  /// The title changes wherever the item was used. What was covered belongs to
  /// this visit only.
  Future<void> changeItem(
    String visitItemId, {
    required String title,
    required String covered,
  }) => _save(() async {
    final item = await (_db.select(
      _db.visitItems,
    )..where((x) => x.id.equals(visitItemId))).getSingleOrNull();
    if (item == null) throw _cannot;
    final at = _stamp();
    await _db
        .update(_db.visitItems)
        .replace(item.copyWith(covered: Value(_text(covered)), updatedAt: at));
    if (_text(title) case final title?) {
      await (_db.update(
        _db.toolboxItems,
      )..where((t) => t.id.equals(item.toolboxItemId))).write(
        ToolboxItemsCompanion(title: Value(title), updatedAt: Value(at)),
      );
    }
  });

  /// An item that no other visit used leaves the toolbox as well, so a slip
  /// is not suggested for ever.
  Future<void> removeItem(String visitItemId) => _save(() async {
    final item = await (_db.select(
      _db.visitItems,
    )..where((x) => x.id.equals(visitItemId))).getSingleOrNull();
    if (item == null) return;
    await _delete(_db.visitItems, (x) => x.id.equals(visitItemId));
    final elsewhere = await (_db.select(
      _db.visitItems,
    )..where((x) => x.toolboxItemId.equals(item.toolboxItemId))).get();
    if (elsewhere.isEmpty) {
      await _delete(_db.toolboxItems, (t) => t.id.equals(item.toolboxItemId));
    }
  });

  // ------------------------------------------------ Pictures and recordings

  Future<Uint8List?> readMedia(String name) => _read(() async {
    final media = _db.select(_db.media)..where((m) => m.name.equals(name));
    return (await media.getSingleOrNull())?.bytes;
  });

  Future<void> _putMedia(String name, Uint8List bytes) async {
    final at = _stamp();
    await _db
        .into(_db.media)
        .insert(
          MediaCompanion.insert(
            name: name,
            bytes: bytes,
            createdAt: at,
            updatedAt: at,
          ),
        );
  }

  /// Every voice note of a person's visits, oldest first.
  Stream<List<VoiceNote>> watchVoiceNotes(String personId) => _watch(
    [_db.voiceNotes, _db.visits],
    () => _db
        .customSelect(
          '''
SELECT n.id, n.visit_id, n.file_name, n.seconds FROM voice_notes n
JOIN visits v ON v.id = n.visit_id
WHERE v.person_id = ?1 ORDER BY n.created_at, n.rowid''',
          variables: [Variable(personId)],
        )
        .get(),
    (rows) => [
      for (final row in rows)
        VoiceNote(
          id: row.read('id'),
          visitId: row.read('visit_id'),
          media: row.read('file_name'),
          seconds: row.read('seconds'),
        ),
    ],
  );

  Future<void> deleteVoiceNote(String id) async {
    await _save(() async {
      await _delete(_db.voiceNotes, (n) => n.id.equals(id));
      await _dropUnusedMedia();
    });
    await _eraseTraces();
  }

  /// Recordings made on Log visit and not yet saved with a visit.
  Stream<List<DraftRecording>> watchDraftRecordings(String personId) =>
      _watch([_db.media], () => _draftRecordings(personId).get(), (rows) {
        return [for (final row in rows) _draftRecording(row.read('name'))];
      });

  Selectable<QueryRow> _draftRecordings(String personId) => _db.customSelect(
    'SELECT name FROM media WHERE name >= ?1 AND name < ?2 '
    'ORDER BY created_at, rowid',
    // "/" is the letter after ".", so this finds what starts with the prefix.
    variables: [Variable('draft.$personId.'), Variable('draft.$personId/')],
    readsFrom: {_db.media},
  );

  /// Keeps a recording at once, so that closing the app cannot lose it. It
  /// joins the next visit that is saved as Met. [ending] is a file ending,
  /// such as `aac`.
  Future<void> keepRecording(
    String personId,
    Uint8List bytes, {
    required int seconds,
    required String ending,
  }) => _save(() async {
    await _mayWriteAbout(personId);
    await _putMedia('draft.$personId.$seconds.${_uuid.v4()}.$ending', bytes);
  });

  Future<void> dropRecording(String media) async {
    await _save(() async {
      await _delete(
        _db.media,
        (m) => m.name.equals(media) & m.name.like('draft.%'),
      );
    });
    await _eraseTraces();
  }

  /// Part of the save that logs the visit.
  Future<void> _moveRecordings(String personId, String visitId) async {
    final at = _stamp();
    for (final row in await _draftRecordings(personId).get()) {
      final draft = row.read<String>('name');
      final parts = draft.split('.');
      final name = '${parts[3]}.${parts[4]}';
      await _db.customUpdate(
        'UPDATE media SET name = ?1, updated_at = ?2 WHERE name = ?3',
        variables: [
          Variable(name),
          Variable(const UtcMillis().toSql(at)),
          Variable(draft),
        ],
        updates: {_db.media},
        updateKind: UpdateKind.update,
      );
      await _db
          .into(_db.voiceNotes)
          .insert(
            VoiceNotesCompanion.insert(
              id: _uuid.v4(),
              visitId: visitId,
              fileName: name,
              seconds: _draftRecording(draft).seconds,
              createdAt: at,
              updatedAt: at,
            ),
          );
    }
  }
}

/// The start of the setting that holds what was left or shown in a draft,
/// before the person's id. The draft itself has no place for it. Never in a
/// backup, because an older Resow would refuse the file.
const _draftItems = 'draft.items.';

/// None for a draft from before there were items.
List<Item> _readItems(String? stored) => [
  if (stored != null)
    for (final item
        in (jsonDecode(stored) as List).cast<Map<String, Object?>>())
      (title: item['title']! as String, link: item['link'] as String?),
];

/// An item of the toolbox before and after a visit used it. Null when the visit
/// put it there.
typedef _ToolboxChange = ({ToolboxItemRow? before, ToolboxItemRow after});

const _latestStudy = '''
(SELECT z.id FROM studies z WHERE z.person_id = p.id
  ORDER BY z.updated_at DESC, z.id LIMIT 1)''';

const _latestStudyHere = '''
(SELECT z.id FROM studies z WHERE z.person_id = studies.person_id
  ORDER BY z.updated_at DESC, z.id LIMIT 1)''';

DraftRecording _draftRecording(String name) =>
    DraftRecording(media: name, seconds: int.parse(name.split('.')[2]));

/// Splits what was typed or pasted into a title and a link. A link alone is
/// named after its website.
Item readItem(String typed) {
  final text = typed.trim().replaceAll(RegExp(r'\s+'), ' ');
  final found = RegExp(r'https?://\S+', caseSensitive: false).firstMatch(text);
  final uri = found == null ? null : Uri.tryParse(found[0]!);
  if (found == null || uri == null || uri.host.isEmpty) {
    return (title: text, link: null);
  }
  final title = text.replaceRange(found.start, found.end, '').trim();
  return (
    title: title.isEmpty ? uri.host.replaceFirst('www.', '') : title,
    link: found[0],
  );
}

/// The weekday and time that the latest three of [visits] share: three
/// different days with the same weekday, all within an hour and a half. Null
/// when they were at different times. [visits] is newest first, in local time.
({int weekday, int hour, int minute})? usualTime(List<DateTime> visits) {
  final last = visits.take(3).toList();
  final days = {for (final v in last) DateTime.utc(v.year, v.month, v.day)};
  final minutes = [for (final v in last) v.hour * 60 + v.minute]..sort();
  if (days.length < 3 ||
      last.any((v) => v.weekday != last.first.weekday) ||
      minutes.last - minutes.first > 90) {
    return null;
  }
  // The middle one, to the nearest half hour.
  final around = (minutes[1] / 30).round() * 30 % (24 * 60);
  return (weekday: last.first.weekday, hour: around ~/ 60, minute: around % 60);
}

part of '../drift_records.dart';

/// What the reader calls themselves when they share.
const _senderName = 'share.name';

/// Links seen here, by hash, until they are too old to matter.
const _seenLinks = 'share.links';

/// Packages that are saved here but that the server still holds.
const _toConfirm = 'share.confirm';

/// `share.original.<id here>` holds the id on the friend's phone, for someone
/// who was already here and was kept twice.
const _originalId = 'share.original.';

/// How long a friend's copy stays once it is no longer theirs to visit.
const _greyDays = 14;
const _linkDays = 8;

/// Sharing, handing over, covering and handing back.
extension RecordsSharing on DriftRecords {
  Future<String> senderName() async => await readSetting(_senderName) ?? '';

  Future<void> saveSenderName(String name) =>
      saveSetting(_senderName, _text(name));

  // ------------------------------------------------------------- Packing

  /// A copy of one person, with only the chosen [parts].
  Future<SharePackage> packShare(String personId, Set<SharePart> parts) =>
      _read(() async {
        final p = await _packPerson(personId, parts);
        return SharePackage(
          kind: ShareKind.share,
          from: await senderName(),
          people: [p],
        );
      });

  /// Everything a friend needs to visit [personIds] for a while.
  Future<SharePackage> packHandover(List<String> personIds) => _read(
    () async => SharePackage(
      kind: ShareKind.handover,
      from: await senderName(),
      people: [
        for (final id in personIds)
          await _packPerson(id, SharePart.values.toSet(), studies: true),
      ],
    ),
  );

  /// Only the visits made since, under the id their owner knows.
  Future<SharePackage> packHandBack(String personId) => _read(() async {
    final person = await _person(personId);
    final cover = await _lastCover(personId, CoverRole.friend);
    return SharePackage(
      kind: ShareKind.handBack,
      from: await senderName(),
      people: [
        SharedPerson(
          id: await readSetting('$_originalId$personId') ?? personId,
          name: person.name,
          visits: [
            for (final v in await _visitsOf(personId))
              if (v.coverId == cover!.id) _packVisit(v),
          ],
        ),
      ],
    );
  });

  Future<SharedPerson> _packPerson(
    String id,
    Set<SharePart> parts, {
    bool studies = false,
  }) async {
    final p = await _person(id);
    final next =
        await (_db.select(_db.plannedVisits)
              ..where(
                (v) =>
                    v.personId.equals(id) &
                    v.state.equalsValue(PlanState.planned) &
                    v.localDate.isBiggerOrEqualValue(_date(_today)),
              )
              ..orderBy([
                (v) => OrderingTerm(expression: v.localDate),
                (v) => OrderingTerm(expression: v.localTime),
              ])
              ..limit(1))
            .getSingleOrNull();
    final lessons = !studies
        ? const <StudyRow>[]
        : await (_db.select(
            _db.studies,
          )..where((s) => s.personId.equals(id))).get();
    return SharedPerson(
      id: id,
      name: p.name,
      emoji: p.avatarKind == AvatarKind.photo ? null : p.avatarValue,
      phone: parts.contains(SharePart.phone) ? p.phone : null,
      address: p.address,
      locationNotes: p.locationNotes,
      pin: p.latitude == null
          ? null
          : (latitude: p.latitude!, longitude: p.longitude!),
      stage: studies ? p.stage : Stage.returnVisit,
      next: next == null || !parts.contains(SharePart.nextVisit)
          ? null
          : _slot(next.localDate, next.localTime),
      studies: [
        for (final s in lessons)
          (publication: s.publication, lesson: s.lesson, note: s.progressNote),
      ],
      visits: !parts.contains(SharePart.notes)
          ? const []
          : [for (final v in await _visitsOf(id)) _packVisit(v)],
    );
  }

  Future<PersonRow> _person(String id) =>
      (_db.select(_db.people)..where(
            (p) =>
                p.id.equals(id) &
                p.status.equalsValue(PersonStatus.doNotCall).not(),
          ))
          .getSingle();

  Future<List<VisitRow>> _visitsOf(String personId) =>
      (_db.select(_db.visits)
            ..where((v) => v.personId.equals(personId))
            ..orderBy([(v) => OrderingTerm(expression: v.happenedAt)]))
          .get();

  PastVisit _packVisit(VisitRow v) => PastVisit(
    id: v.id,
    happenedAt: v.happenedAt,
    timeZone: v.timeZone,
    outcome: v.outcome,
    discussed: v.discussed,
    nextTopic: v.nextTopic,
    authorName: v.authorName,
  );

  // --------------------------------------------------------- Links sent

  Future<void> rememberShare({
    required String serverId,
    required String manageToken,
    required List<String> personIds,
    required DateTime expiresAt,
  }) => _save(() async {
    final at = _stamp();
    await _db
        .into(_db.shares)
        .insert(
          SharesCompanion.insert(
            id: _uuid.v4(),
            serverId: Value(serverId),
            manageToken: manageToken,
            personIds: jsonEncode(personIds),
            state: 'waiting',
            expiresAt: expiresAt.toUtc(),
            createdAt: at,
            updatedAt: at,
          ),
        );
  });

  /// The links that may still open this person and nobody else who is away.
  Future<List<OpenShare>> openShares(String personId) => _read(() async {
    final rows =
        await (_db.select(_db.shares)..where(
              (s) =>
                  s.state.equals('waiting') &
                  s.expiresAt.isBiggerThanValue(
                    _stamp().millisecondsSinceEpoch,
                  ),
            ))
            .get();
    final away = {
      for (final p in await (_db.select(
        _db.people,
      )..where((p) => p.status.equalsValue(PersonStatus.handedOver))).get())
        p.id,
    }..remove(personId);
    return [
      for (final row in rows)
        if ((jsonDecode(row.personIds) as List).contains(personId) &&
            !(jsonDecode(row.personIds) as List).any(away.contains))
          (
            id: row.id,
            serverId: row.serverId!,
            manageToken: row.manageToken,
            expiresAt: row.expiresAt,
          ),
    ];
  });

  /// The link no longer works, so the word that cancels it goes too.
  Future<void> forgetShare(String serverId) =>
      _save(() => _delete(_db.shares, (s) => s.serverId.equals(serverId)));

  /// The reader has sent the link. Until now nothing here had changed.
  Future<void> markHandedOver(List<String> personIds, {String? friend}) =>
      _save(() async {
        for (final id in personIds) {
          await _setStatus(
            id,
            PersonStatus.handedOver,
            from: PersonStatus.active,
          );
          await _insertCover(id, CoverRole.owner, friend: _text(friend));
        }
      });

  /// The reader visits someone again whom a friend had.
  Future<void> takeBack(String personId) => _save(() async {
    await _setStatus(
      personId,
      PersonStatus.active,
      from: PersonStatus.handedOver,
    );
    await _endCovers(personId, CoverRole.owner, CoverState.ended);
  });

  // ------------------------------------------------------------ Arriving

  /// 'made' or 'collected' when this phone made or opened the link itself.
  Future<String?> seenLink(String hash) async =>
      ((await _links())[hash] as Map?)?['how'] as String?;

  Future<void> rememberLink(String hash, {required bool made}) async {
    final links = await _links()
      ..[hash] = {
        'how': made ? 'made' : 'collected',
        'until': _stamp()
            .add(const Duration(days: _linkDays))
            .toIso8601String(),
      };
    await saveSetting(_seenLinks, jsonEncode(links));
  }

  Future<Map<String, Object?>> _links() async => _fresh(
    jsonDecode(await readSetting(_seenLinks) ?? '{}') as Map<String, Object?>,
  );

  Map<String, Object?> _fresh(Map<String, Object?> dated) => {
    for (final MapEntry(:key, :value) in dated.entries)
      if (DateTime.parse((value! as Map)['until'] as String).isAfter(_stamp()))
        key: value,
  };

  /// Packages to erase from the server: the link's hash, then the claim's.
  Future<Map<String, String>> toConfirm() async => {
    for (final MapEntry(:key, :value) in (await _confirms()).entries)
      key: (value! as Map)['claim'] as String,
  };

  Future<Map<String, Object?>> _confirms() async => _fresh(
    jsonDecode(await readSetting(_toConfirm) ?? '{}') as Map<String, Object?>,
  );

  Future<void> confirmLater(String hash, String claim) async => saveSetting(
    _toConfirm,
    jsonEncode(
      await _confirms()
        ..[hash] = {
          'claim': claim,
          'until': _stamp()
              .add(const Duration(days: _linkDays))
              .toIso8601String(),
        },
    ),
  );

  Future<void> confirmed(String hash) async {
    final left = await _confirms()
      ..remove(hash);
    await saveSetting(_toConfirm, left.isEmpty ? null : jsonEncode(left));
  }

  /// Which people in a package are here already, by their id in the package.
  Future<Map<String, Known>> knownIn(SharePackage package) => _read(() async {
    final here = {
      for (final p in await (_db.select(
        _db.people,
      )..where((p) => p.id.isIn(package.people.map((p) => p.id)))).get())
        p.id: p.status,
    };
    return {
      for (final p in package.people)
        p.id: switch (here[p.id]) {
          null => Known.no,
          PersonStatus.doNotCall => Known.doNotCall,
          _ => Known.here,
        },
    };
  });

  /// Stores a share or a hand over: all of it, or none of it. People who are
  /// Do not call here stay as they are. With [keepBoth], someone who is here
  /// already is added a second time instead of being updated.
  ///
  /// Returns who can be visited now, and whether that is for a friend.
  Future<List<({String id, String name, bool cover})>> acceptPackage(
    SharePackage package, {
    bool keepBoth = false,
  }) async {
    final known = await knownIn(package);
    final zone = await _timeZone();
    return _save(() async {
      final added = <({String id, String name, bool cover})>[];
      for (final p in package.people) {
        if (known[p.id] == Known.doNotCall) continue;
        final update = known[p.id] == Known.here && !keepBoth;
        final twice = known[p.id] == Known.here && keepBoth;
        final id = twice ? _uuid.v4() : p.id;
        final cover =
            package.kind == ShareKind.handover &&
            (!update || await _lastCover(id, CoverRole.friend) != null);
        if (update) {
          await _update(id, p);
        } else {
          await _add(id, p);
        }
        if (twice && cover) {
          await _putSetting('$_originalId$id', p.id);
        }
        if (package.kind == ShareKind.handover) {
          await _setStatus(id, PersonStatus.active);
          await _endCovers(id, CoverRole.owner, CoverState.handedBack);
        }
        // What the next screen suggests, in case it is never answered.
        if (cover) await _startCover(id, package.sender);
        await _addVisits(
          id,
          p.visits,
          package.sender,
          coverId: null,
          newIds: twice,
        );
        await _addStudies(id, p.studies);
        await _addPlan(id, p.next, zone);
        added.add((id: id, name: p.name, cover: cover));
      }
      return added;
    });
  }

  /// The visits in a hand back that are not here yet, or null when the person
  /// is not here to add them to.
  Future<List<PastVisit>?> newInHandBack(SharedPerson person) async {
    final here = await _read(
      () => (_db.select(
        _db.people,
      )..where((p) => p.id.equals(person.id))).getSingleOrNull(),
    );
    if (here == null || here.status == PersonStatus.doNotCall) return null;
    final known = {for (final v in await _visitsOf(person.id)) v.id};
    return [
      for (final visit in person.visits)
        if (!known.contains(visit.id)) visit,
    ];
  }

  /// Adds the friend's visits, under their name, and ends the cover.
  Future<void> mergeHandBack(SharePackage package) => _save(() async {
    for (final p in package.people) {
      await _mayWriteAbout(p.id);
      await _addVisits(
        p.id,
        p.visits,
        package.sender,
        coverId: (await _covering(p.id))?.id,
      );
      await _setStatus(
        p.id,
        PersonStatus.active,
        from: PersonStatus.handedOver,
        must: false,
      );
      await _endCovers(p.id, CoverRole.owner, CoverState.handedBack);
    }
  });

  Future<void> _add(String id, SharedPerson p) async {
    await _delete(_db.deletedPeople, (d) => d.id.equals(id));
    await _db
        .into(_db.people)
        .insert(
          _columns(
            PersonDetails(
              name: p.name,
              phone: p.phone,
              address: p.address,
              locationNotes: p.locationNotes,
              pin: p.pin,
              avatar: p.emoji == null
                  ? null
                  : (kind: AvatarKind.customEmoji, value: p.emoji!),
            ),
          ).copyWith(
            id: Value(id),
            stage: Value(p.stage),
            status: const Value(PersonStatus.active),
            createdAt: Value(_stamp()),
          ),
        );
  }

  /// Takes what the friend sent. What they left out stays as it was here.
  Future<void> _update(String id, SharedPerson p) async {
    await (_db.update(_db.people)..where((x) => x.id.equals(id))).write(
      PeopleCompanion(
        name: Value(_name(p.name)),
        phone: Value.absentIfNull(p.phone),
        address: Value.absentIfNull(p.address),
        locationNotes: Value.absentIfNull(p.locationNotes),
        latitude: Value.absentIfNull(p.pin?.latitude),
        longitude: Value.absentIfNull(p.pin?.longitude),
        stage: p.stage == Stage.study
            ? const Value(Stage.study)
            : const Value.absent(),
        updatedAt: Value(_stamp()),
      ),
    );
  }

  /// A visit that is here already stays as it is.
  Future<void> _addVisits(
    String personId,
    List<PastVisit> visits,
    String sender, {
    required String? coverId,
    bool newIds = false,
  }) async {
    final at = _stamp();
    for (final v in visits) {
      await _db
          .into(_db.visits)
          .insert(
            VisitsCompanion.insert(
              id: newIds ? _uuid.v4() : v.id,
              personId: personId,
              happenedAt: v.happenedAt,
              timeZone: v.timeZone,
              outcome: v.outcome,
              discussed: Value(v.discussed),
              nextTopic: Value(v.nextTopic),
              authorName: Value(v.authorName ?? sender),
              coverId: Value(coverId),
              createdAt: at,
              updatedAt: at,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  Future<void> _addStudies(String personId, List<SharedStudy> studies) async {
    if (studies.isEmpty) return;
    final at = _stamp();
    await _delete(_db.studies, (s) => s.personId.equals(personId));
    for (final s in studies) {
      await _db
          .into(_db.studies)
          .insert(
            StudiesCompanion.insert(
              id: _uuid.v4(),
              personId: personId,
              publication: Value(s.publication),
              lesson: Value(s.lesson),
              progressNote: Value(s.note),
              createdAt: at,
              updatedAt: at,
            ),
          );
    }
  }

  /// A plan that is here already wins.
  Future<void> _addPlan(String personId, LocalSlot? next, String zone) async {
    if (next == null) return;
    final open =
        await (_db.select(_db.plannedVisits)..where(
              (v) =>
                  v.personId.equals(personId) &
                  v.state.equalsValue(PlanState.planned),
            ))
            .get();
    if (open.isNotEmpty) return;
    final (:date, :time) = _checked(next);
    final at = _stamp();
    await _db
        .into(_db.plannedVisits)
        .insert(
          PlannedVisitsCompanion.insert(
            id: _uuid.v4(),
            personId: personId,
            localDate: date,
            localTime: time,
            timeZone: zone,
            state: PlanState.planned,
            createdAt: at,
            updatedAt: at,
          ),
        );
  }

  // ------------------------------------------------------------ Covering

  /// The friend's person whom the reader visits now, if they are one.
  Future<CoverRow?> _covering(String personId) async {
    final cover = await _lastCover(personId, CoverRole.friend);
    return cover?.state == CoverState.active ? cover : null;
  }

  /// A cover that is renewed keeps its visits, so none is lost on the way back.
  Future<void> _startCover(String personId, String friend) async {
    const end = (length: CoverLength.weeks, value: 4);
    final old = await _lastCover(personId, CoverRole.friend);
    if (old == null) {
      return _insertCover(personId, CoverRole.friend, friend: friend, end: end);
    }
    await (_db.update(_db.covers)..where((c) => c.id.equals(old.id))).write(
      CoversCompanion(
        friendName: Value(friend),
        endRule: const Value(CoverEndRule.weeks),
        endValue: Value(end.value),
        state: const Value(CoverState.active),
        clearOn: const Value(null),
        updatedAt: Value(_stamp()),
      ),
    );
  }

  Future<CoverRow?> _lastCover(String personId, CoverRole role) =>
      (_db.select(_db.covers)
            ..where(
              (c) => c.personId.equals(personId) & c.role.equalsValue(role),
            )
            ..orderBy([(c) => OrderingTerm.desc(c.createdAt)])
            ..limit(1))
          .getSingleOrNull();

  /// How long the reader visits these people. Also starts a cover again that
  /// had ended.
  Future<void> setCoverEnd(List<String> personIds, CoverEnd end) =>
      _save(() async {
        for (final id in personIds) {
          final cover = await _lastCover(id, CoverRole.friend);
          if (cover == null) throw _cannot;
          await (_db.update(
            _db.covers,
          )..where((c) => c.id.equals(cover.id))).write(
            CoversCompanion(
              endRule: Value(CoverEndRule.values.byName(end.length.name)),
              endValue: Value(end.value),
              state: const Value(CoverState.active),
              clearOn: const Value(null),
              updatedAt: Value(_stamp()),
            ),
          );
          await _setStatus(id, PersonStatus.active);
        }
      });

  /// Null unless this is a friend's person.
  Future<CoveredPerson?> coveredPerson(String personId) => _read(() async {
    final cover = await _lastCover(personId, CoverRole.friend);
    if (cover == null) return null;
    return CoveredPerson(
      name: (await _person(personId)).name,
      friend: cover.friendName ?? 'a friend',
      newVisits: (await _visitsOf(personId))
          .where((v) => v.coverId == cover.id)
          .length,
    );
  });

  /// The hand back link has been sent.
  Future<void> markHandedBack(String personId) => _save(() async {
    await _setStatus(personId, PersonStatus.handedOver);
    await _endCovers(
      personId,
      CoverRole.friend,
      CoverState.handedBack,
      clearOn: _inDays(_greyDays),
    );
  });

  /// Ends covers that have run their length, and deletes copies whose fourteen
  /// days are over. Call it when the app opens and when the day changes.
  Future<void> settleCovers() async {
    final gone = await _save(() async {
      final gone = <String>[];
      final covers = await (_db.select(
        _db.covers,
      )..where((c) => c.role.equalsValue(CoverRole.friend))).get();
      for (final cover in covers) {
        if (cover.state == CoverState.active) {
          if (await _isOver(cover)) {
            await _setStatus(
              cover.personId,
              PersonStatus.handedOver,
              from: PersonStatus.active,
              must: false,
            );
            await _endCovers(
              cover.personId,
              CoverRole.friend,
              CoverState.ended,
              clearOn: _inDays(_greyDays),
            );
          }
        } else if (cover.clearOn != null &&
            cover.clearOn!.compareTo(_date(_today)) <= 0) {
          gone.add(cover.personId);
        }
      }
      return gone;
    });
    for (final id in gone) {
      await deletePerson(id);
      await saveSetting('$_originalId$id', null);
    }
  }

  Future<bool> _isOver(CoverRow cover) async {
    final value = cover.endValue ?? 0;
    switch (cover.endRule) {
      case CoverEndRule.weeks:
        final began = LocalSlot.of(cover.updatedAt.toLocal()).dayUtc;
        return !_today.dayUtc.isBefore(began.add(Duration(days: value * 7)));
      case CoverEndRule.visits:
        final since = (await _visitsOf(cover.personId)).where(
          (v) =>
              v.coverId == cover.id && !v.createdAt.isBefore(cover.updatedAt),
        );
        return since.length >= value;
      default:
        return false;
    }
  }

  /// Everyone who is with a friend, and friends' people who are about to go.
  Stream<List<AwayPerson>> watchAway() => _watch(
    [_db.people, _db.covers, _db.visits],
    () => _db.customSelect('''
SELECT p.*, c.role, c.friend_name, c.clear_on, c.state AS cover_state,
  (SELECT count(*) FROM visits v WHERE v.person_id = p.id) AS visits
FROM people p LEFT JOIN covers c ON c.id = (
  SELECT x.id FROM covers x WHERE x.person_id = p.id
  ORDER BY x.created_at DESC LIMIT 1)
WHERE p.status = 'handed_over'
ORDER BY p.name COLLATE NOCASE, p.id''').get(),
    (rows) => [
      for (final row in rows)
        AwayPerson(
          id: row.read('id'),
          name: row.read('name'),
          mine: row.readNullable<String>('role') != 'friend',
          visits: row.read('visits'),
          avatar: _readAvatar(row),
          place:
              row.readNullable('address') ?? row.readNullable('location_notes'),
          friend: row.readNullable('friend_name'),
          handedBack: row.readNullable<String>('cover_state') == 'handed_back',
          goesOn: switch (row.readNullable<String>('clear_on')) {
            null => null,
            final day => DateTime.parse(day),
          },
        ),
    ],
  );

  // ------------------------------------------------------ Unsent choices

  /// What was chosen on a sharing screen when the link could not be made, so
  /// that it is still there next time. Never whether the person agreed.
  Future<Map<String, Object?>?> unsent(String screen) async {
    final saved = await readSetting('share.unsent.$screen');
    return saved == null ? null : jsonDecode(saved) as Map<String, Object?>;
  }

  Future<void> keepUnsent(String screen, Map<String, Object?>? choices) =>
      saveSetting(
        'share.unsent.$screen',
        choices == null ? null : jsonEncode(choices),
      );

  // ------------------------------------------------------------- Helpers

  String _inDays(int days) {
    final d = _today;
    return _date(LocalSlot.of(DateTime.utc(d.year, d.month, d.day + days)));
  }

  /// Puts a setting inside a save that is already running.
  Future<void> _putSetting(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingRow(
          key: key,
          value: value,
          createdAt: _stamp(),
          updatedAt: _stamp(),
        ),
      );

  Future<void> _setStatus(
    String id,
    PersonStatus status, {
    PersonStatus? from,
    bool must = true,
  }) async {
    final changed =
        await (_db.update(_db.people)..where(
              (p) =>
                  p.id.equals(id) &
                  p.status.equalsValue(PersonStatus.doNotCall).not() &
                  (from == null
                      ? const Constant(true)
                      : p.status.equalsValue(from)),
            ))
            .write(
              PeopleCompanion(
                status: Value(status),
                updatedAt: Value(_stamp()),
              ),
            );
    if (must && changed == 0) throw _cannot;
  }

  Future<void> _insertCover(
    String personId,
    CoverRole role, {
    required String? friend,
    CoverEnd? end,
  }) => _db
      .into(_db.covers)
      .insert(
        CoversCompanion.insert(
          id: _uuid.v4(),
          personId: personId,
          role: role,
          friendName: Value(friend),
          endRule: Value(
            end == null ? null : CoverEndRule.values.byName(end.length.name),
          ),
          endValue: Value(end?.value),
          state: CoverState.active,
          createdAt: _stamp(),
          updatedAt: _stamp(),
        ),
      );

  Future<void> _endCovers(
    String personId,
    CoverRole role,
    CoverState state, {
    String? clearOn,
  }) =>
      (_db.update(_db.covers)..where(
            (c) =>
                c.personId.equals(personId) &
                c.role.equalsValue(role) &
                (role == CoverRole.friend
                    ? const Constant(true)
                    : c.state.equalsValue(CoverState.active)),
          ))
          .write(
            CoversCompanion(
              state: Value(state),
              clearOn: Value(clearOn),
              updatedAt: Value(_stamp()),
            ),
          );
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resow/core/crypto/random.dart';
import 'package:resow/core/crypto/share_box.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/data/sharing.dart';
import 'package:resow/features/sharing/relay.dart';
import 'package:resow/features/sharing/share_link.dart';
import 'package:resow/features/sharing/sharing.dart';

import 'relay_support.dart';
import 'support.dart';

const _discussed = 'Nervous about a job interview';

Matcher _problem(RelayProblem problem) =>
    throwsA(isA<RelayException>().having((e) => e.problem, 'problem', problem));
Matcher _link(LinkProblem problem) =>
    throwsA(isA<LinkException>().having((e) => e.problem, 'problem', problem));

void main() {
  late Phone daniel;
  late Phone ruth;
  late DriftRecords mine;
  late DriftRecords theirs;
  late FakeRelay relay;
  late Sharing sending;
  late Sharing opening;
  var clock = DateTime(2026, 3, 11, 14, 5);

  void pass(Duration time) {
    clock = clock.add(time);
    daniel.now = ruth.now = clock;
  }

  void passDays(int days) {
    clock = DateTime(clock.year, clock.month, clock.day + days, 14, 5);
    daniel.now = ruth.now = clock;
  }

  setUp(() async {
    clock = DateTime(2026, 3, 11, 14, 5);
    daniel = await Phone.start(now: clock);
    ruth = await Phone.start(now: clock);
    mine = await daniel.open();
    theirs = await ruth.open();
    relay = FakeRelay(() => clock);
    sending = Sharing(relay, () async => mine);
    opening = Sharing(relay, () async => theirs);
    await mine.saveSenderName('Daniel');
    await theirs.saveSenderName('Ruth');
  });

  Future<String> addGrace() async {
    final id = await mine.addPerson(
      const PersonDetails(
        name: 'Grace Achieng',
        phone: '+254700000000',
        email: 'grace@example.com',
        address: 'Room 4, above the bakery',
        pin: (latitude: -1.28, longitude: 36.81),
        gender: Gender.female,
      ),
    );
    await mine.logVisit(
      NewVisit(
        personId: id,
        outcome: VisitOutcome.met,
        discussed: _discussed,
        next: const LocalSlot(2026, 3, 18, 16, 30),
      ),
    );
    return id;
  }

  Future<PersonWithVisits?> look(DriftRecords records, String id) =>
      records.watchPerson(id).first;

  Future<List<({String id, String name, bool cover})>> accept(
    MadeLink link, {
    bool keepBoth = false,
  }) async {
    final opened = await opening.open(
      ShareLink.parse(link.address),
      randomWord(),
    );
    final added = await theirs.acceptPackage(
      opened.package,
      keepBoth: keepBoth,
    );
    await opening.collected(opened);
    await opening.confirmSaved();
    return added;
  }

  /// Hands Grace over and returns her id, once both phones know about it.
  Future<String> handOver() async {
    final id = await addGrace();
    final link = await sending.send(await mine.packHandover([id]));
    await mine.markHandedOver([id], friend: 'Ruth');
    await accept(link);
    return id;
  }

  group('the package', () {
    final key = randomBytes(32);

    test('opens again, and hides its size', () async {
      final small = await lockPackage(
        utf8.encode('a'),
        key: key,
        kind: 'share',
      );
      final larger = await lockPackage(
        utf8.encode('a' * 4000),
        key: key,
        kind: 'share',
      );
      expect(small.length, larger.length);
      expect(
        utf8.decode(await openPackage(larger, key: key, kind: 'share')),
        'a' * 4000,
      );
    });

    test('refuses another key, another kind, and any change', () async {
      final package = await lockPackage(
        utf8.encode('Grace'),
        key: key,
        kind: 'share',
      );
      final locked = throwsA(isA<PackageLocked>());
      await expectLater(
        openPackage(package, key: randomBytes(32), kind: 'share'),
        locked,
      );
      await expectLater(
        openPackage(package, key: key, kind: 'handover'),
        locked,
      );
      final bytes = base64.decode(package);
      for (final at in [0, 1, 24, 25, 2000, bytes.length - 1]) {
        final changed = Uint8List.fromList(bytes)..[at] ^= 1;
        await expectLater(
          openPackage(base64.encode(changed), key: key, kind: 'share'),
          locked,
        );
      }
      for (final odd in ['', 'AA==', 'not base64', package.substring(0, 80)]) {
        await expectLater(openPackage(odd, key: key, kind: 'share'), locked);
      }
    });

    test(
      'is too large for one link',
      () => expectLater(
        lockPackage(Uint8List(1024 * 1024), key: key, kind: 'share'),
        throwsA(isA<PackageTooLarge>()),
      ),
    );

    test('the largest one still fits the server', () async {
      final package = await lockPackage(
        Uint8List(1024 * 1024 - 4),
        key: key,
        kind: 'share',
      );
      expect(package.length, lessThanOrEqualTo(1400000));
    });

    test('strange content is refused', () {
      const id = '3b241101-e2bb-4255-8caf-4136c566a962';
      Map<String, Object?> person([Map<String, Object?> more = const {}]) => {
        'id': id,
        'name': 'Grace',
        ...more,
      };
      Uint8List package(Object? people, {int format = 1, String? kind}) =>
          utf8.encode(
            jsonEncode({
              'format': format,
              'kind': kind ?? 'share',
              'from': 'Daniel',
              'people': people,
            }),
          );
      expect(
        decodePackage(package([person()]), ShareKind.share).people.single.name,
        'Grace',
      );
      for (final bad in [
        utf8.encode('[]'),
        utf8.encode('no'),
        package([person()], format: 2),
        package([person()], kind: 'handover'),
        package(const <Object?>[]),
        package(List.filled(101, person())),
        package([person(), person()]),
        package([
          person({'id': '../x'}),
        ]),
        package([
          person({'name': ' '}),
        ]),
        package([
          person({'name': 'x' * 201}),
        ]),
        package([
          person({
            'pin': [91, 0],
          }),
        ]),
        package([
          person({
            'next': [2026, 3],
          }),
        ]),
        package([
          person({
            'visits': [
              {'id': id, 'at': 'today', 'zone': 'UTC', 'met': true},
            ],
          }),
        ]),
      ]) {
        expect(
          () => decodePackage(bad, ShareKind.share),
          throwsA(isA<BadPackage>()),
        );
      }
    });
  });

  test('a share carries only what was chosen', () async {
    final id = await addGrace();
    final link = await sending.send(
      await mine.packShare(id, {SharePart.phone}),
    );
    await accept(link);
    final copy = (await look(theirs, id))!;
    expect(copy.details.phone, '+254700000000');
    expect(copy.details.address, 'Room 4, above the bakery');
    expect(copy.details.email, isNull);
    expect(copy.details.gender, isNull);
    expect(copy.visits, isEmpty);
    expect(copy.summary.due, isNull);
    expect(copy.summary.coveringFor, isNull);
    // A copy: nothing changes for the sender.
    expect((await look(mine, id))!.summary.status, PersonStatus.active);
  });

  test('the server learns nothing', () async {
    final id = await addGrace();
    final link = await sending.send(await mine.packHandover([id]));
    await accept(link);
    final all = relay.heard.join(' ');
    final parsed = ShareLink.parse(link.address);
    for (final secret in [
      'Grace', 'bakery', 'Daniel', id, parsed.token, link.manageToken, //
      base64Url.encode(parsed.key).substring(0, 42),
      base64.encode(utf8.encode('Grace')),
    ]) {
      expect(all, isNot(contains(secret)));
    }
    expect(relay.rows.values.single.package, isNull);
  });

  test('a link works once, and only this phone says it was used', () async {
    final id = await addGrace();
    final link = await sending.send(await mine.packShare(id, {}));
    final parsed = ShareLink.parse(link.address);
    await expectLater(sending.open(parsed, 'x'), _link(LinkProblem.mine));
    await accept(link);
    await expectLater(opening.open(parsed, 'x'), _link(LinkProblem.usedHere));
    final other = await Phone.start(now: clock);
    final third = await other.open();
    await expectLater(
      Sharing(relay, () async => third).open(parsed, 'x'),
      _problem(RelayProblem.notAvailable),
    );
  });

  test('expired, cancelled and unknown links get one answer', () async {
    final id = await addGrace();
    final old = await sending.send(await mine.packShare(id, {}));
    pass(const Duration(days: 7, minutes: 1));
    final cancelled = await sending.send(await mine.packShare(id, {}));
    await sending.cancel(cancelled.serverId, cancelled.manageToken);
    // Cancelling twice is the same as once.
    await sending.cancel(cancelled.serverId, cancelled.manageToken);
    final unknown = ShareLink(token: randomWord(), key: randomBytes(32));
    for (final link in [
      ShareLink.parse(old.address),
      ShareLink.parse(cancelled.address),
      unknown,
    ]) {
      await expectLater(
        opening.open(link, 'x'),
        _problem(RelayProblem.notAvailable),
      );
    }
  });

  test('a link with the wrong key does not open', () async {
    final id = await addGrace();
    final link = await sending.send(await mine.packShare(id, {}));
    final wrong = ShareLink(
      token: ShareLink.parse(link.address).token,
      key: randomBytes(32),
    );
    await expectLater(opening.open(wrong, 'x'), _link(LinkProblem.unreadable));
  });

  test('a lost answer can be asked for again', () async {
    final id = await addGrace();
    final link = await sending.send(await mine.packShare(id, {}));
    final parsed = ShareLink.parse(link.address);
    await opening.open(parsed, 'claim');
    await opening.open(parsed, 'claim');
    await expectLater(
      opening.open(parsed, 'another'),
      _problem(RelayProblem.notAvailable),
    );
    pass(const Duration(minutes: 11));
    await opening.open(parsed, 'another');
  });

  test('offline after saving, the package is erased later', () async {
    final id = await addGrace();
    final link = await sending.send(await mine.packShare(id, {}));
    final opened = await opening.open(ShareLink.parse(link.address), 'x');
    relay.offline = true;
    await theirs.acceptPackage(opened.package);
    await opening.collected(opened);
    await opening.confirmSaved();
    expect(relay.rows.values.single.package, isNotNull);
    expect(await look(theirs, id), isNotNull);
    relay.offline = false;
    await opening.confirmSaved();
    expect(relay.rows.values.single.package, isNull);
    expect(await theirs.toConfirm(), isEmpty);
  });

  test('offline, no link is made and nothing changes', () async {
    final id = await addGrace();
    final before = await daniel.snapshot();
    relay.offline = true;
    await expectLater(
      sending.send(await mine.packHandover([id])),
      _problem(RelayProblem.offline),
    );
    expect(await daniel.snapshot(), before);
  });

  test('hand over, cover, hand back, merge', () async {
    final id = await addGrace();
    final link = await sending.send(await mine.packHandover([id]));
    // Only the reader's word makes someone grey.
    expect((await look(mine, id))!.summary.status, PersonStatus.active);
    await mine.markHandedOver([id], friend: 'Ruth');
    expect((await look(mine, id))!.summary.status, PersonStatus.handedOver);
    expect((await mine.watchAway().first).single.friend, 'Ruth');

    final added = await accept(link);
    expect(added.single.cover, isTrue);
    await theirs.setCoverEnd([id], (length: CoverLength.visits, value: 3));
    final copy = (await look(theirs, id))!;
    expect(copy.summary.coveringFor, 'Daniel');
    expect(copy.summary.due, const LocalSlot(2026, 3, 18, 16, 30));
    expect(copy.visits.single.authorName, 'Daniel');

    passDays(7);
    await theirs.logVisit(
      NewVisit(
        personId: id,
        outcome: VisitOutcome.met,
        discussed: 'She got the job',
      ),
    );
    expect((await theirs.coveredPerson(id))!.newVisits, 1);

    final back = await opening.send(await theirs.packHandBack(id));
    await theirs.markHandedBack(id);
    final grey = (await theirs.watchAway().first).single;
    expect((grey.mine, grey.handedBack), (false, true));
    expect(grey.goesOn, DateTime(2026, 4, 1));

    final opened = await sending.open(ShareLink.parse(back.address), 'x');
    final person = opened.package.people.single;
    // Only the new visit travels.
    expect(person.visits, hasLength(1));
    expect(await mine.newInHandBack(person), hasLength(1));
    await mine.mergeHandBack(opened.package);
    await mine.mergeHandBack(opened.package); // Twice changes nothing more.
    expect(await mine.newInHandBack(person), isEmpty);
    final home = (await look(mine, id))!;
    expect(home.summary.status, PersonStatus.active);
    expect(home.visits.map((v) => v.authorName), ['Ruth', null]);
    expect(home.details.email, 'grace@example.com');

    passDays(13);
    await theirs.settleCovers();
    expect(await look(theirs, id), isNotNull);
    passDays(1);
    await theirs.settleCovers();
    expect(await look(theirs, id), isNull);
  });

  test('take back', () async {
    final id = await addGrace();
    final link = await sending.send(await mine.packHandover([id]));
    await mine.markHandedOver([id]);
    final open = (await mine.openShares(id)).single;
    await mine.takeBack(id);
    await sending.cancel(open.serverId, open.manageToken);
    expect((await look(mine, id))!.summary.status, PersonStatus.active);
    expect((await look(mine, id))!.summary.due, isNotNull);
    await expectLater(accept(link), _problem(RelayProblem.notAvailable));
    expect(await mine.openShares(id), isEmpty);
  });

  test('a link for two stays open while one is still away', () async {
    final a = await addGrace();
    final b = await mine.addPerson(const PersonDetails(name: 'Peter'));
    await sending.send(await mine.packHandover([a, b]));
    await mine.markHandedOver([a, b]);
    expect(await mine.openShares(a), isEmpty);
    await mine.takeBack(a);
    expect(await mine.openShares(b), hasLength(1));
  });

  group('a cover ends', () {
    Future<PersonStatus> status(String id) async =>
        (await look(theirs, id))!.summary.status;

    test('after the visits', () async {
      final id = await handOver();
      await theirs.setCoverEnd([id], (length: CoverLength.visits, value: 1));
      await theirs.settleCovers();
      expect(await status(id), PersonStatus.active);
      pass(const Duration(minutes: 1));
      await theirs.logVisit(
        NewVisit(personId: id, outcome: VisitOutcome.notHome),
      );
      await theirs.settleCovers();
      expect(await status(id), PersonStatus.handedOver);
      // It starts again from none.
      pass(const Duration(minutes: 1));
      await theirs.setCoverEnd([id], (length: CoverLength.visits, value: 1));
      await theirs.settleCovers();
      expect(await status(id), PersonStatus.active);
      expect((await theirs.coveredPerson(id))!.newVisits, 1);
    });

    test('after the weeks, on the day', () async {
      final id = await handOver();
      await theirs.setCoverEnd([id], (length: CoverLength.weeks, value: 2));
      passDays(13);
      await theirs.settleCovers();
      expect(await status(id), PersonStatus.active);
      passDays(1);
      await theirs.settleCovers();
      expect(await status(id), PersonStatus.handedOver);
      passDays(14);
      await theirs.settleCovers();
      expect(await look(theirs, id), isNull);
    });

    test('never by itself, when so chosen', () async {
      final id = await handOver();
      await theirs.setCoverEnd(
        [id],
        (length: CoverLength.untilOwnerReturns, value: null),
      );
      passDays(400);
      await theirs.settleCovers();
      expect(await status(id), PersonStatus.active);
    });
  });

  group('someone who is here already', () {
    test('is updated, and keeps what the friend left out', () async {
      final id = await addGrace();
      await accept(await sending.send(await mine.packShare(id, {})));
      await theirs.updatePerson(
        id,
        const PersonDetails(name: 'Grace', phone: '1', email: 'a@example.com'),
      );
      final link = await sending.send(await mine.packShare(id, {}));
      final opened = await opening.open(ShareLink.parse(link.address), 'x');
      expect(await theirs.knownIn(opened.package), {id: Known.here});
      await theirs.acceptPackage(opened.package);
      final now = (await look(theirs, id))!;
      expect(now.summary.name, 'Grace Achieng');
      expect(now.details.phone, '1');
      expect(now.details.email, 'a@example.com');
      expect(await theirs.watchPeople().first, hasLength(1));
    });

    test('kept twice, still finds the way back', () async {
      final id = await addGrace();
      await accept(await sending.send(await mine.packShare(id, {})));
      final link = await sending.send(await mine.packHandover([id]));
      await mine.markHandedOver([id]);
      final copy = (await accept(link, keepBoth: true)).single.id;
      expect(copy, isNot(id));
      expect(await theirs.watchPeople().first, hasLength(2));
      await theirs.logVisit(
        NewVisit(personId: copy, outcome: VisitOutcome.met, discussed: 'Hello'),
      );
      final package = await theirs.packHandBack(copy);
      expect(package.people.single.id, id);
      await mine.mergeHandBack(package);
      expect((await look(mine, id))!.visits, hasLength(2));
    });

    test('renewed, sends visits that never went back', () async {
      final id = await handOver();
      await theirs.logVisit(
        NewVisit(personId: id, outcome: VisitOutcome.met, discussed: 'One'),
      );
      await mine.takeBack(id);
      final again = await sending.send(await mine.packHandover([id]));
      await accept(again);
      expect(
        (await theirs.packHandBack(id)).people.single.visits,
        hasLength(1),
      );
    });

    test('Do not call stays Do not call', () async {
      final id = await addGrace();
      await accept(await sending.send(await mine.packShare(id, {})));
      await theirs.markDoNotCall(id);
      final before = await ruth.snapshot(['people', 'visits', 'covers']);
      final package = await mine.packHandover([id]);
      expect(await theirs.knownIn(package), {id: Known.doNotCall});
      expect(await theirs.acceptPackage(package), isEmpty);
      expect(await ruth.snapshot(['people', 'visits', 'covers']), before);
      await expectLater(mine.markDoNotCall(id), completes);
      await expectLater(
        mine.mergeHandBack(package),
        throwsA(isA<SaveFailed>()),
      );
    });

    test('deleted before, comes back when accepted', () async {
      final id = await addGrace();
      await accept(await sending.send(await mine.packShare(id, {})));
      await theirs.deletePerson(id);
      await accept(await sending.send(await mine.packShare(id, {})));
      expect(await look(theirs, id), isNotNull);
      expect((await ruth.snapshot(['deleted_people'])).values.single, isEmpty);
    });
  });

  test('a failed save changes nothing', () async {
    final id = await addGrace();
    final before = await ruth.snapshot();
    final good = await mine.packHandover([id]);
    final package = SharePackage(
      kind: ShareKind.handover,
      from: 'Daniel',
      people: [
        ...good.people,
        const SharedPerson(
          id: '3b241101-e2bb-4255-8caf-4136c566a962',
          name: 'Peter',
          next: LocalSlot(2026, 2, 30, 10, 0),
        ),
      ],
    );
    await expectLater(
      theirs.acceptPackage(package),
      throwsA(isA<SaveFailed>()),
    );
    expect(await ruth.snapshot(), before);
  });

  test('unsent choices never hold whether someone agreed', () async {
    await mine.keepUnsent('hand-over', {
      'people': ['x'],
    });
    expect(await mine.unsent('hand-over'), {
      'people': ['x'],
    });
    await mine.keepUnsent('hand-over', null);
    expect(await mine.unsent('hand-over'), isNull);
  });

  group('over the internet', () {
    HttpRelay answering(int status, Object? body, {List<http.Request>? seen}) =>
        HttpRelay(
          MockClient((request) async {
            seen?.add(request);
            return http.Response(jsonEncode(body), status);
          }),
          base: 'https://x.example',
          key: 'publishable',
        );

    test('asks the right function in the right words', () async {
      final seen = <http.Request>[];
      final made =
          await answering(201, {
            'id': '7',
            'expires_at': '2026-03-18T10:00:00+00:00',
          }, seen: seen).create(
            lookupHash: 'l',
            manageHash: 'm',
            kind: ShareKind.handBack,
            package: 'p',
          );
      expect(made.expiresAt, DateTime.utc(2026, 3, 18, 10));
      final request = seen.single;
      expect('${request.url}', 'https://x.example/functions/v1/create-share');
      expect(request.headers['apikey'], 'publishable');
      expect(jsonDecode(request.body), {
        'lookup_hash': 'l',
        'manage_hash': 'm',
        'kind': 'hand_back',
        'package': 'p',
      });
      final claimed = await answering(200, {
        'kind': 'handover',
        'package': 'p',
      }).claim('l', 'c');
      expect(claimed, (kind: ShareKind.handover, package: 'p'));
    });

    test('turns every answer into one of five problems', () async {
      for (final (status, body, problem) in [
        (404, {'error': 'not_available'}, RelayProblem.notAvailable),
        // The function is not there at all, which says nothing about a link.
        (404, {'message': 'Function not found'}, RelayProblem.failed),
        (413, {'error': 'too_large'}, RelayProblem.tooLarge),
        (429, {'error': 'too_many'}, RelayProblem.tooMany),
        (500, {'error': 'failed'}, RelayProblem.failed),
        (401, {'message': 'no'}, RelayProblem.failed),
        (200, <Object?>[], RelayProblem.failed),
        (200, {'kind': 'gift', 'package': 'p'}, RelayProblem.failed),
      ]) {
        await expectLater(
          answering(status, body).claim('l', 'c'),
          _problem(problem),
          reason: '$status $body',
        );
      }
      final dead = HttpRelay(
        MockClient((_) async => throw http.ClientException('hash')),
        base: 'https://x.example',
        key: 'k',
      );
      await expectLater(dead.confirm('l', 'c'), _problem(RelayProblem.offline));
    });
  });
}

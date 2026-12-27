import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/data/sharing.dart';
import 'package:resow/core/routing/routes.dart';
import 'package:resow/core/widgets/rs_tick.dart';
import 'package:resow/features/sharing/link_ready.dart';
import 'package:resow/features/sharing/relay.dart';
import 'package:resow/features/web_app/web_host.dart';

import '../data/relay_support.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';
import 'safety_support.dart';

class FakeSender implements LinkSender {
  String? address;
  bool? answer = true;

  @override
  Future<void> copy(String address) async => this.address = address;
  @override
  Future<bool?> send(String address) async {
    this.address = address;
    return answer;
  }
}

void main() {
  setUpAll(loadFonts);

  late FakeRelay relay;
  late FakeSender sender;
  setUp(() {
    relay = FakeRelay(testNow);
    sender = FakeSender();
  });

  List<Override> on([List<Override> more = const []]) => [
    relayProvider.overrideWithValue(relay),
    linkSenderProvider.overrideWithValue(sender),
    ...more,
  ];

  /// Locking runs beside the test, in real time.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
  }

  /// Scrolls down to what is not built yet, too.
  Future<void> reach(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 10 && finder.evaluate().isEmpty; i++) {
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(finder.last);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String words) async {
    await reach(tester, find.text(words));
    await tester.tap(find.text(words).last);
    await settle(tester);
  }

  Future<void> go(WidgetTester tester, String address) async {
    GoRouter.of(tester.element(find.byType(Navigator).last)).go(address);
    await settle(tester);
  }

  Future<String> addMary(DriftRecords records, {String from = ''}) async {
    if (from.isNotEmpty) await records.saveSenderName(from);
    final id = await records.addPerson(
      const PersonDetails(
        name: 'Mary Wanjiru',
        phone: '+254700000000',
        address: 'Blue gate',
      ),
    );
    await records.logVisit(
      NewVisit(
        personId: id,
        outcome: VisitOutcome.met,
        discussed: 'Garden',
        next: const LocalSlot(2027, 1, 3, 14, 0),
      ),
    );
    return id;
  }

  Future<PersonStatus> status(DriftRecords records, String id) async =>
      (await records.watchPerson(id).first)!.summary.status;

  Future<void> tick(WidgetTester tester) async {
    await reach(tester, find.byType(RsTick));
    await tester.tap(find.byType(RsTick));
    await settle(tester);
  }

  /// Makes a link on one phone and leaves the address in [sender].
  Future<void> linkFrom(
    WidgetTester tester,
    Future<void> Function(DriftRecords records, String id) act, {
    required String Function(String id) at,
  }) async {
    late String id;
    final records = await pumpReal(
      tester,
      seed: (r) async => id = await addMary(r, from: 'Daniel'),
      overrides: on(),
    );
    await go(tester, at(id));
    await act(records, id);
    await closeReal(tester, records);
  }

  Future<void> handOverLink(WidgetTester tester) =>
      linkFrom(tester, (records, id) async {
        await tick(tester);
        await tap(tester, 'Create link');
        await tap(tester, 'Send');
        await tap(tester, 'Yes, sent');
        expect(await status(records, id), PersonStatus.handedOver);
      }, at: Routes.handOver);

  Future<DriftRecords> friend(
    WidgetTester tester, {
    Future<void> Function(DriftRecords records)? seed,
    List<Override> more = const [],
  }) async {
    final records = await pumpReal(
      tester,
      at: Routes.pasteLink,
      seed: seed,
      overrides: on(more),
    );
    await tester.enterText(find.byType(EditableText), sender.address!);
    await tap(tester, 'Open');
    return records;
  }

  testWidgets('share: the tick starts empty, and starts again', (tester) async {
    setScreen(tester);
    late String id;
    final records = await pumpReal(
      tester,
      seed: (r) async => id = await addMary(r, from: 'Daniel'),
      overrides: on(),
    );
    await go(tester, Routes.share(id));
    expect(find.text('Share Mary'), findsOneWidget);
    expect(
      find.text('Mary agreed that I can share these details.'),
      findsOneWidget,
    );
    await tap(tester, 'Create link');
    expect(find.text('Your link is ready'), findsNothing);
    await tick(tester);
    await tap(tester, 'Notes from visits');
    expect(tester.widget<RsTick>(find.byType(RsTick)).ticked, isFalse);
    await tick(tester);

    relay.offline = true;
    await tap(tester, 'Create link');
    expect(
      find.text(
        'You’re offline. Your choices are saved. Try again when you’re '
        'connected.',
      ),
      findsOneWidget,
    );
    // Kept after leaving, but not the tick.
    await go(tester, Routes.today);
    await go(tester, Routes.share(id));
    expect(tester.widget<RsTick>(find.byType(RsTick)).ticked, isFalse);
    expect((await records.unsent(id))!['parts'], contains('notes'));

    relay.offline = false;
    await tick(tester);
    await tap(tester, 'Create link');
    expect(find.text('Your link is ready'), findsOneWidget);
    await tap(tester, 'Send');
    expect(sender.address, startsWith('https://resow.lensor.tech/s/'));
    // A share changes nothing here, so nothing is asked.
    expect(find.text('Did you send the link?'), findsNothing);
    expect(await status(records, id), PersonStatus.active);
    await tap(tester, 'Cancel share');
    expect(relay.rows.values.single.package, isNull);
    await closeReal(tester, records);
  });

  testWidgets('hand over: grey only after "Yes, sent"', (tester) async {
    setScreen(tester);
    late String id;
    final records = await pumpReal(
      tester,
      seed: (r) async => id = await addMary(r, from: 'Daniel'),
      overrides: on(),
    );
    await go(tester, Routes.handOver(id));
    await tester.enterText(find.byType(EditableText).first, 'Ruth');
    await tick(tester);
    await tap(tester, 'Create link');
    await tap(tester, 'Send');
    expect(
      find.text('Mary will turn grey here, and the reminders stop.'),
      findsOneWidget,
    );
    await tap(tester, 'Not yet');
    expect(await status(records, id), PersonStatus.active);
    await tap(tester, 'Send');
    await tap(tester, 'Yes, sent');
    expect(await status(records, id), PersonStatus.handedOver);
    expect(find.text('With Ruth'), findsOneWidget);
    await tap(tester, 'Mary Wanjiru');
    await tap(tester, 'Take back');
    expect(await status(records, id), PersonStatus.active);
    expect(relay.rows.values.single.package, isNull);
    await closeReal(tester, records);
  });

  testWidgets('two phones: hand over, how long, hand back, add', (
    tester,
  ) async {
    setScreen(tester);
    await handOverLink(tester);
    final theirs = await friend(tester);
    await tap(tester, 'Open');
    expect(
      find.text('Daniel wants to share Mary’s details with you'),
      findsOneWidget,
    );
    expect(await theirs.watchPeople().first, isEmpty);
    await tap(tester, 'Accept');
    expect(find.text('How long will you visit Mary?'), findsOneWidget);
    expect(find.text('Until Daniel returns'), findsOneWidget);
    await tap(tester, 'Change the number');
    await tap(tester, '6\u00A0weeks');
    await tap(tester, 'Save');
    final mary = (await theirs.watchPeople().first).single;
    expect(mary.coveringFor, 'Daniel');
    expect(relay.rows.values.single.package, isNull);

    await theirs.logVisit(
      NewVisit(
        personId: mary.id,
        outcome: VisitOutcome.met,
        discussed: 'She got the job',
      ),
    );
    await go(tester, Routes.handBack(mary.id));
    expect(find.text('Hand Mary back to Daniel'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Ruth');
    await tap(tester, 'Create link');
    await tap(tester, 'Send');
    await tap(tester, 'Yes, sent');
    expect(await status(theirs, mary.id), PersonStatus.handedOver);
    await go(tester, Routes.takeBack(mary.id));
    expect(find.text('Handed back to Daniel'), findsWidgets);
    expect(
      find.text('This copy deletes itself on 10\u00A0January.'),
      findsOneWidget,
    );
    await closeReal(tester, theirs);

    // A third phone, which has never heard of Mary.
    final other = await friend(tester);
    await tap(tester, 'Open');
    expect(find.text('Mary is not here now'), findsOneWidget);
    await closeReal(tester, other);
  });

  testWidgets('back with the owner', (tester) async {
    setScreen(tester);
    late String id;
    final records = await pumpReal(
      tester,
      seed: (r) async {
        id = await addMary(r);
        await r.markHandedOver([id], friend: 'Ruth');
      },
      overrides: on(),
    );
    final back = SharePackage(
      kind: ShareKind.handBack,
      from: 'Ruth',
      people: [
        SharedPerson(
          id: id,
          name: 'Mary Wanjiru',
          visits: [
            PastVisit(
              id: '3b241101-e2bb-4255-8caf-4136c566a962',
              happenedAt: DateTime.utc(2026, 12, 20, 9),
              timeZone: 'Africa/Nairobi',
              outcome: VisitOutcome.met,
              discussed: 'She got the job.',
            ),
          ],
        ),
      ],
    );
    final other = FakeSender();
    await tester.runAsync(() async {
      other.address = await makeLink(relay, back);
    });
    await go(tester, Routes.pasteLink);
    await tester.enterText(find.byType(EditableText), other.address!);
    await tap(tester, 'Open');
    await tap(tester, 'Open');
    expect(find.text('Ruth handed Mary back'), findsOneWidget);
    expect(find.text('1\u00A0new visit'), findsOneWidget);
    expect(find.text('20\u00A0December, by Ruth'), findsOneWidget);
    expect(await status(records, id), PersonStatus.handedOver);
    await tap(tester, 'Add to Mary');
    expect(await status(records, id), PersonStatus.active);
    expect((await records.watchPerson(id).first)!.visits, hasLength(2));
    await closeReal(tester, records);
  });

  testWidgets('someone who is here already', (tester) async {
    setScreen(tester);
    late String address;
    late String id;
    final records = await pumpReal(
      tester,
      at: Routes.pasteLink,
      seed: (r) async => id = await addMary(r),
      overrides: on(),
    );
    await tester.runAsync(() async {
      address = await makeLink(
        relay,
        SharePackage(
          kind: ShareKind.share,
          from: 'Daniel',
          people: [SharedPerson(id: id, name: 'Mary Atieno')],
        ),
      );
    });
    await tester.enterText(find.byType(EditableText), address);
    await tap(tester, 'Open');
    await tap(tester, 'Open');
    await tap(tester, 'Accept');
    expect(find.text('Mary is already here'), findsOneWidget);
    await tap(tester, 'Keep both');
    expect(await records.watchPeople().first, hasLength(2));
    await closeReal(tester, records);
  });

  testWidgets('links that do not open say why', (tester) async {
    setScreen(tester);
    await handOverLink(tester);
    final whole = sender.address!;
    sender.address = whole.substring(0, 60);
    final records = await friend(tester);
    expect(
      find.text(
        'Part of this link is missing. Copy the whole link and try again.',
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byType(EditableText), 'See $whole now');
    await tap(tester, 'Open');
    relay.offline = true;
    await tap(tester, 'Open');
    expect(
      find.text('You’re offline. Try again when you’re connected.'),
      findsOneWidget,
    );
    relay
      ..offline = false
      ..rows.clear();
    await tap(tester, 'Open');
    expect(find.text('This link has expired or was cancelled'), findsOneWidget);
    await tap(tester, 'Go to Today');
    await go(tester, Routes.openShared);
    expect(find.text('There is no link to open'), findsOneWidget);
    await closeReal(tester, records);
  });

  testWidgets('without a server, sharing says so', (tester) async {
    setScreen(tester);
    late String id;
    final records = await pumpReal(
      tester,
      seed: (r) async => id = await addMary(r),
    );
    for (final address in [Routes.share(id), Routes.handOver(id)]) {
      await go(tester, address);
      expect(find.textContaining('Sharing isn’t switched on'), findsOneWidget);
      expect(find.text('Create link'), findsNothing);
      expect(find.byType(RsTick), findsNothing);
    }
    await closeReal(tester, records);
  });

  testWidgets('in Safari, the link is copied into the app', (tester) async {
    setScreen(tester);
    sender.address = 'https://resow.lensor.tech/s/${'a' * 43}#${'b' * 42}A';
    final records = await pumpReal(
      tester,
      at: '/s/open',
      overrides: on([
        webHostProvider.overrideWithValue(
          FakeWeb(isIphone: true, link: sender.address),
        ),
      ]),
    );
    await settle(tester);
    expect(find.text('Open this link in Resow to see who.'), findsOneWidget);
    final whole = sender.address;
    sender.address = null;
    await tap(tester, 'Copy link');
    expect(sender.address, whole);
    expect(relay.heard, isEmpty);
    await closeReal(tester, records);
  });

  testWidgets('everything fits at 320 wide with large text', (tester) async {
    final handle = tester.ensureSemantics();
    setScreen(tester, width: 320, height: 640, scale: 2);
    void fits(String reason) =>
        expectTextFits(tester, reason: reason, shrunk: longButtons);
    late String id;
    var records = await pumpReal(
      tester,
      seed: (r) async => id = await addMary(r),
      overrides: on(),
    );
    await go(tester, Routes.share(id));
    fits('share');
    await go(tester, Routes.handOver(id));
    fits('hand over');
    await tick(tester);
    await tap(tester, 'Create link');
    fits('link ready');
    await tap(tester, 'Send');
    await tap(tester, 'Yes, sent');
    fits('with a friend');
    await go(tester, Routes.takeBack(id));
    fits('take back');
    await closeReal(tester, records);

    records = await friend(tester);
    fits('opened');
    await tap(tester, 'Open');
    fits('accept');
    await tap(tester, 'Accept');
    fits('how long');
    await tap(tester, 'Save');
    await go(tester, Routes.handBack(id));
    fits('hand back');
    await closeReal(tester, records);
    handle.dispose();
  });
}

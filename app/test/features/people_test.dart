import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/device/place_finder.dart';
import 'package:resow/features/people/person_picture.dart';

import '../widgets/devices.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';

void main() {
  setUpAll(loadFonts);

  late FakeDevice device;
  late DriftRecords records;
  setUp(() => device = FakeDevice());

  /// The invented people of the trial, at Sunday 27 December 2026, 1:00 pm.
  Future<void> open(
    WidgetTester tester, {
    String at = '/people',
    bool sample = true,
    Future<void> Function(DriftRecords records)? seed,
    List<Override> overrides = const [],
  }) async {
    setScreen(tester);
    records = await pumpReal(
      tester,
      at: at,
      sample: sample,
      seed: seed,
      overrides: [...device.overrides, ...overrides],
    );
  }

  /// Opens someone's page from the list.
  Future<void> openPerson(WidgetTester tester, String name) async {
    await open(tester);
    await tester.scrollUntilVisible(find.text(name), 200);
    await tester.tapText(name);
  }

  Future<PersonWithVisits> person(String name) async =>
      (await records.watchPerson(await idOf(records, name)).first)!;

  String where(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(RichText).first)).state.uri
          .toString();

  group('Studies', () {
    testWidgets('lists everyone by what is next', (tester) async {
      await open(tester);
      for (final line in [
        'Overdue since Tuesday',
        'Today, 2:00\u00A0pm',
        'Study on Wednesday, 6:00\u00A0pm',
        'Monday, 11:00\u00A0am, for Daniel',
      ]) {
        expect(find.text(line), findsOneWidget, reason: line);
      }
      expect(find.text('Samuel Kiptoo'), findsNothing);
      await tester.scrollUntilVisible(find.text('1 with a friend'), 200);
      await tester.tapText('1 with a friend');
      expect(where(tester), '/with-friends');
      await closeReal(tester, records);
    });

    testWidgets('nobody yet leads to Add study', (tester) async {
      await open(tester, sample: false);
      expect(find.text('No studies yet'), findsOneWidget);
      await tester.tapText('Add study');
      expect(find.text('New study'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('search finds a name, a place and a note', (tester) async {
      await open(tester);
      await tester.tapText('Search');
      Future<void> search(String words) =>
          tester.write('Name, place or note', words);
      await search('pharmacy');
      expect(find.text('Mary Wanjiru'), findsOneWidget);
      expect(
        find.text('Green gate after the pharmacy, Ngong Road'),
        findsOneWidget,
      );
      expect(find.text('Peter Otieno'), findsNothing);
      await search('interview');
      expect(find.text('Grace Achieng'), findsOneWidget);
      await search('harbour');
      expect(find.text('No match'), findsOneWidget);
      await tester.tapNamed('Close search');
      expect(find.text('Studies'), findsWidgets);
      await closeReal(tester, records);
    });
  });

  group('Add study', () {
    testWidgets('only needs a name, and opens the new page', (tester) async {
      await open(tester, sample: false, at: '/people/add');
      await tester.tapText('Save');
      expect(
        find.text('Add a name, or anything that helps you remember.'),
        findsOneWidget,
      );
      await tester.write(
        'Name, or anything that helps you remember',
        'Mary, green door',
      );
      await tester.tapText('Save');
      expect(find.text('Mary, green door'), findsOneWidget);
      expect(find.text('Nothing planned'), findsOneWidget);
      expect(await records.watchPeople().first, hasLength(1));
      await closeReal(tester, records);
    });

    testWidgets('more details are stored', (tester) async {
      await open(tester, sample: false, at: '/people/add?lat=-1.3&lng=36.78');
      expect(find.text('Added'), findsOneWidget);
      await tester.write('Name, or anything that helps you remember', 'Brian');
      await tester.tapText('Add more details');
      await tester.write('How to find them', 'Coffee cart');
      await tester.write('Phone', '+254 700 000 009');

      await tester.tapText('Best time');
      await tester.tapText('Saturday');
      await tester.tapText('2:00\u00A0pm');
      expect(find.text('Saturday, 2:00\u00A0pm'), findsOneWidget);

      await tester.tapText('First met');
      await tester.tapText('20');
      expect(find.text('20\u00A0December'), findsOneWidget);
      await tester.tapText('Gender');
      await tester.tapText('Man');
      await tester.tapText('Kind');
      await tester.tapText('Bible study');
      await tester.tapText('Save');

      final saved = await person('Brian');
      expect(saved.summary.stage, Stage.study);
      expect(saved.details.address, 'Coffee cart');
      expect(saved.details.phone, '+254 700 000 009');
      expect(saved.details.pin, (latitude: -1.3, longitude: 36.78));
      expect(saved.details.bestDay, DateTime.saturday);
      expect(saved.details.bestTime, (hour: 14, minute: 0));
      expect(saved.details.firstVisitOn!.day, 20);
      expect(saved.details.gender, Gender.male);
      await closeReal(tester, records);
    });

    testWidgets('a picture is an emoji, any other emoji, or a photo', (
      tester,
    ) async {
      await open(tester, sample: false, at: '/people/add');
      await tester.write('Name, or anything that helps you remember', 'Ann');
      await tester.tapText('Picture');
      await tester.tapNamed('Sunflower');
      expect(find.text('🌻'), findsOneWidget);

      await tester.tapText('Picture');
      await tester.tapText('Another emoji');
      await tester.write('One emoji from your keyboard', 'abc');
      await tester.tapText('Choose');
      expect(find.text('Type an emoji, such as 🌻.'), findsOneWidget);
      await tester.write('One emoji from your keyboard', 'a👩🏾‍🌾');
      await tester.tapText('Choose');
      expect(find.text('👩🏾‍🌾'), findsOneWidget);

      await tester.tapText('Picture');
      await tester.tapText('A picture');
      expect(
        find.text('That picture could not be opened. Try another one.'),
        findsOneWidget,
      );
      device.picture = Uint8List.fromList([9, 9]);
      await tester.tapText('Picture');
      await tester.tapText('A picture');
      expect(find.text('A picture'), findsOneWidget);
      await tester.tapText('Save');
      final avatar = (await person('Ann')).details.avatar!;
      expect(avatar.kind, AvatarKind.photo);
      expect(await records.readMedia(avatar.value), [9, 9]);
      await closeReal(tester, records);
    });

    testWidgets('closing asks before typed words are lost', (tester) async {
      await open(tester, sample: false);
      await tester.tapText('Add study');
      await tester.write('Name, or anything that helps you remember', 'Ann');
      await tester.tapNamed('Close');
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tester.tapText('Keep editing');
      expect(find.text('Ann'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tapText('Leave');
      expect(find.text('No studies yet'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('a location is chosen on top of the form', (tester) async {
      final finder = FakeFinder()
        ..yes = true
        ..place = const Place(-1.3, 36.78, metres: 6);
      await open(
        tester,
        sample: false,
        at: '/people/add',
        overrides: [placeFinderProvider.overrideWithValue(finder)],
      );
      expect(finder.following, 1, reason: 'ready before the map opens');
      await tester.write('Name, or anything that helps you remember', 'Ann');
      await tester.tapText('Add location');
      expect(finder.started, 1, reason: 'handed over, not searched again');
      await tester.tapText('Add location');
      expect(find.text('Ann'), findsOneWidget);
      expect(find.text('Added'), findsOneWidget);
      expect(finder.following, 0, reason: 'nothing left to look for');
      await tester.tapText('Save');
      final pin = (await records.watchPins().first).single.pin;
      expect(pin.latitude, closeTo(-1.3, 1e-6));
      expect(pin.longitude, closeTo(36.78, 1e-6));
      await closeReal(tester, records);
    });
  });

  group('a person', () {
    testWidgets('planned: what to say, who to call, what came before', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await openPerson(tester, 'Mary Wanjiru');
      expect(find.text('Today, 2:00\u00A0pm'), findsOneWidget);
      expect(
        find.text('Pick up at why we can trust the Bible.'),
        findsOneWidget,
      );
      expect(find.semantics.byLabel('Met 3 times, not at home once'), findsOne);
      expect(find.text('6\u00A0December, not at home'), findsOneWidget);
      expect(find.text('Plan a visit'), findsNothing);

      await tester.tapText('Call');
      await tester.tapText('Message');
      await tester.tapText('Directions');
      expect(device.opened.map((a) => a.scheme), ['tel', 'sms', 'geo']);
      expect('${device.opened.last}', isNot(contains('Mary')));
      device.opens = false;
      await tester.tapText('Call');
      expect(find.text('No app here can open this.'), findsOneWidget);

      await tester.pump(const Duration(seconds: 11));
      await tester.tapText('All 4 visits');
      expect(find.text('21\u00A0November'), findsOneWidget);
      handle.dispose();
      await closeReal(tester, records);
    });

    testWidgets('nothing planned offers to plan, and hides what is missing', (
      tester,
    ) async {
      await openPerson(tester, 'Lady with the garden');
      expect(find.text('Nothing planned'), findsOneWidget);
      for (final link in ['Call', 'Message', 'Directions']) {
        expect(find.text(link), findsNothing, reason: link);
      }
      await tester.tapText('Plan a visit');
      expect(where(tester), startsWith('/plan/'));
      await closeReal(tester, records);
    });

    testWidgets('covered for a friend: hand back instead of passing on', (
      tester,
    ) async {
      await openPerson(tester, 'Esther Naliaka');
      expect(find.text('Monday, 11:00\u00A0am, for Daniel'), findsOneWidget);
      await tester.tapNamed('More choices for Esther');
      expect(find.text('Hand over'), findsNothing);
      expect(find.text('Share'), findsNothing);
      await tester.tapText('Your visits go along');
      expect(where(tester), endsWith('/hand-back'));
      await closeReal(tester, records);
    });

    testWidgets('with a friend: nothing but taking back', (tester) async {
      await open(tester);
      final id = await idOf(records, 'Samuel');
      GoRouter.of(tester.element(find.byType(RichText).first))
          .go('/person/$id');
      await tester.pumpAndSettle();
      expect(find.text('With Ruth'), findsOneWidget);
      expect(find.text('Log visit'), findsNothing);
      await tester.tapText('Take back');
      expect(where(tester), endsWith('/take-back'));
      await closeReal(tester, records);
    });

    testWidgets('do not return keeps the notes, and can be undone', (
      tester,
    ) async {
      await openPerson(tester, 'Mary Wanjiru');
      await tester.tapNamed('More choices for Mary');
      await tester.tapText('Do not return');
      expect(find.text('You stopped visiting'), findsOneWidget);
      expect(find.text('Log visit'), findsNothing);
      expect(find.text('All 4 visits'), findsOneWidget);
      await tester.tapText('Start visiting again');
      expect(find.text('Today, 2:00\u00A0pm'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('do not call asks, deletes the notes, and can be undone', (
      tester,
    ) async {
      await openPerson(tester, 'Mary Wanjiru');
      final id = await idOf(records, 'Mary');
      await tester.tapNamed('More choices for Mary');
      await tester.tapText('Do not call');
      expect(
        find.text(
          'This deletes Mary’s notes for good and keeps only the place, so '
          'nobody calls by mistake.',
        ),
        findsOneWidget,
      );
      await tester.tapText('Cancel');
      expect((await person('Mary')).visits, hasLength(4));

      await tester.tapNamed('More choices for Mary');
      await tester.tapText('Do not call');
      await tester.tapText('Delete notes');
      expect(find.text('Mary Wanjiru'), findsNothing);
      expect(
        find.text('Asked on 27\u00A0December. The notes are deleted.'),
        findsOneWidget,
      );
      final erased = (await records.watchPerson(id).first)!;
      expect(erased.visits, isEmpty);
      expect(erased.details.phone, isNull);

      await tester.tapText('Undo');
      await tester.write(
        'Name, or anything that helps you remember',
        'Lady at the green gate',
      );
      await tester.tapText('Save');
      expect(find.text('Lady at the green gate'), findsOneWidget);
      expect(find.text('Nothing planned'), findsOneWidget);
      expect((await records.watchPerson(id).first)!.details.pin, isNotNull);
      await closeReal(tester, records);
    });

    testWidgets('someone who no longer exists', (tester) async {
      await open(tester, at: '/person/nobody');
      expect(
        find.text('This study is no longer in your records.'),
        findsOneWidget,
      );
      await tester.tapText('Go to Studies');
      expect(find.text('Mary Wanjiru'), findsOneWidget);
      await closeReal(tester, records);
    });
  });

  group('edit', () {
    testWidgets('turns a return visit into a study, keeping the history', (
      tester,
    ) async {
      await openPerson(tester, 'Mary Wanjiru');
      await tester.tapNamed('More choices for Mary');
      await tester.tapText('Edit');
      await tester.tapText('Bible study');
      await tester.tapText('Save');
      expect((await person('Mary')).summary.stage, Stage.study);
      expect((await person('Mary')).visits, hasLength(4));

      await tester.tapText('Lesson');
      await tester.write('Studying', 'Bible course');
      await tester.write('Lesson', '1');
      await tester.write('How it is going', 'Eager');
      await tester.tapText('Save');
      expect(find.text('Lesson 1'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('a failed save says so and keeps the words', (tester) async {
      await openPerson(tester, 'Mary Wanjiru');
      await tester.tapNamed('More choices for Mary');
      await tester.tapText('Edit');
      await tester.write('Name', 'Mary W.');
      await records.close();
      await tester.tapText('Save');
      expect(
        find.text('This did not save. Your words are still here. Try again.'),
        findsOneWidget,
      );
      expect(find.text('Mary W.'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('deleting a person is held, then asked', (tester) async {
      await openPerson(tester, 'Mary Wanjiru');
      await tester.tapNamed('More choices for Mary');
      await tester.tapText('Edit');
      await tester.holdToDelete();
      expect(
        find.text('Delete Mary, with every visit, note and recording?'),
        findsOneWidget,
      );
      await tester.tapText('Cancel');
      await tester.holdToDelete();
      await tester.tapText('Delete');
      expect(find.text('Mary Wanjiru', skipOffstage: false), findsNothing);
      expect(find.text('Peter Otieno', skipOffstage: false), findsOneWidget);
      await closeReal(tester, records);
    });
  });

  group('a visit', () {
    Future<void> openVisit(WidgetTester tester, String who, String day) async {
      await openPerson(tester, who);
      await tester.tapText(day);
    }

    testWidgets('can be corrected', (tester) async {
      await openVisit(tester, 'Mary Wanjiru', '19\u00A0December');
      await tester.write('What you talked about', 'Read Psalm 37.');
      await tester.tapText('Save');
      expect(find.text('Read Psalm 37.'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('typed words outlive a browser going back unasked', (
      tester,
    ) async {
      await openVisit(tester, 'Mary Wanjiru', '19\u00A0December');
      await tester.write('For next time', 'Ask about hope');
      final router = GoRouter.of(tester.element(find.byType(RichText).first));
      final page = where(tester);
      router.go('/people');
      await tester.pumpAndSettle();
      router.go(page);
      await tester.pumpAndSettle();
      expect(find.text('Ask about hope'), findsOneWidget);

      await tester.tapNamed('Close');
      await tester.tapText('Leave');
      router.go(page);
      await tester.pumpAndSettle();
      expect(find.text('Ask about hope'), findsNothing);
      await closeReal(tester, records);
    });

    testWidgets('is held, then asked, before it goes', (tester) async {
      await openVisit(tester, 'Mary Wanjiru', '19\u00A0December');
      await tester.holdToDelete();
      expect(find.text('Delete this visit?'), findsOneWidget);
      await tester.tapText('Delete');
      expect((await person('Mary')).visits, hasLength(3));
      expect(find.text('Today, 2:00\u00A0pm'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('what was left or shown, and where they stopped', (
      tester,
    ) async {
      await openVisit(tester, 'Mary Wanjiru', '6\u00A0December, not at home');
      expect(find.text('Nothing'), findsOneWidget);
      await tester.tapText('Left or shown');
      expect(find.text('Last time: Up to the second question'), findsOneWidget);
      await tester.tapText('Why can we hope?');
      await tester.write(
        'Add a title or paste a link',
        'https://example.org/family',
      );
      await tester.tapText('Add');
      expect(find.text('Used before'), findsNothing);

      await tester.tapText('Why can we hope?');
      await tester.write('What you covered', 'All of it');
      await tester.tapText('Save');
      expect(find.text('All of it'), findsOneWidget);

      await tester.tapText('Why can we hope?');
      await tester.tapText('Take off this visit');
      await tester.tapText('Take off');
      expect(find.text('Used before'), findsOneWidget);
      await tester.tapNamed('Back');
      expect(find.text('1 item'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('its voice note plays, stops and can be deleted', (
      tester,
    ) async {
      await openVisit(tester, 'Joseph Kamau', 'Voice note, 0:03');
      await tester.tapText('Voice note');
      await tester.tapText('Play');
      expect(device.playing, hasLength(24044));
      expect(find.text('Stop'), findsOneWidget);
      device.onDone!();
      await tester.pumpAndSettle();
      expect(find.text('Play'), findsOneWidget);
      await tester.tapText('Delete recording');
      await tester.tapText('Delete');
      expect(find.text('Voice note'), findsNothing);
      await closeReal(tester, records);
    });
  });

  testWidgets('a photo is shown, and a broken one leaves no error', (
    tester,
  ) async {
    await open(
      tester,
      sample: false,
      seed: (records) => records.savePerson(
        const PersonDetails(name: 'Ann'),
        picture: Uint8List.fromList([1, 2, 3]),
      ),
    );
    expect(find.byType(PersonPicture), findsOneWidget);
    expect(tester.takeException(), isNull);
    await closeReal(tester, records);
  });

  testWidgets('the third miss in a row suggests another time', (tester) async {
    await openPerson(tester, 'Peter Otieno');
    await tester.tapText('Log visit');
    await tester.tapText('Not at home');
    await tester.tapText('Not at home');
    expect(find.text('Try Peter at another time?'), findsOneWidget);
    await tester.tapText('Not now');
    expect(find.text('Undo'), findsOneWidget);
    expect((await person('Peter')).visits.first.outcome, VisitOutcome.notHome);
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    await closeReal(tester, records);
  });

  group('the lock', () {
    testWidgets('is offered once, after five people', (tester) async {
      await open(tester, at: '/');
      expect(find.text('You have a few studies here now'), findsOneWidget);
      await tester.tapText('Not now');
      await tester.tapText('Studies');
      await tester.tapText('Today');
      expect(find.text('You have a few studies here now'), findsNothing);
      expect(await records.readSetting('lock_asked'), isNotNull);
      await closeReal(tester, records);
    });

    testWidgets('is not offered to someone with four', (tester) async {
      await open(
        tester,
        at: '/',
        sample: false,
        seed: (records) async {
          for (final name in ['A', 'B', 'C', 'D']) {
            await records.addPerson(PersonDetails(name: name));
          }
        },
      );
      expect(find.text('You have a few studies here now'), findsNothing);
      await closeReal(tester, records);
    });
  });
}

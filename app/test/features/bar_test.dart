import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/core/widgets/rs_buttons.dart';
import 'package:resow/core/widgets/rs_page.dart';
import 'package:resow/core/widgets/rs_person_row.dart';
import 'package:resow/core/widgets/rs_tab_bar.dart';
import 'package:resow/core/widgets/rs_tap.dart';
import 'package:resow/core/widgets/rs_toast.dart';

import '../widgets/devices.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';
import 'safety_support.dart';

final _bar = find.byType(RsTabBar);

Finder _tab(String label) =>
    find.descendant(of: _bar, matching: find.text(label));

String? _chosen(WidgetTester tester) {
  final tap = find.descendant(
    of: _bar,
    matching: find.byWidgetPredicate((w) => w is RsTap && w.selected == true),
  );
  final label = find.descendant(of: tap, matching: find.byType(Text));
  return tester.widget<Text>(label).data;
}

void main() {
  setUpAll(loadFonts);

  Future<DriftRecords> open(
    WidgetTester tester, {
    String at = '/',
    bool sample = true,
    int people = 0,
    FontChoice font = FontChoice.modern,
  }) => pumpReal(
    tester,
    at: at,
    // Five or more would bring up the question about a lock.
    sample: sample && people == 0,
    seed: (records) => addPeople(records, people),
    font: font,
    overrides: FakeDevice().overrides,
  );

  group('the bar', () {
    testWidgets('stays on every page, and shows where it is', (tester) async {
      setScreen(tester);
      final records = await open(tester);
      final mary = await idOf(records, 'Mary');
      final place = tester.getRect(_bar);
      for (final (at, tab) in [
        ('/person/$mary', 'Studies'),
        ('/people/add', 'Studies'),
        ('/log/$mary', 'Studies'),
        ('/person/$mary/edit', 'Studies'),
        ('/person/$mary/share', 'Studies'),
        ('/hand-over', 'Studies'),
        ('/with-friends', 'Studies'),
        ('/plan', 'Schedule'),
        ('/hours/2026-12-27', 'Schedule'),
        ('/more/reminders', 'More'),
        ('/more/backup', 'More'),
        ('/more/about/privacy', 'More'),
        ('/paste', 'More'),
      ]) {
        goTo(tester, at);
        await tester.pumpAndSettle();
        expect(_bar, findsOneWidget, reason: at);
        expect(tester.getRect(_bar), place, reason: at);
        expect(_chosen(tester), tab, reason: at);
      }
      await closeReal(tester, records);
    });

    testWidgets('keeps the tab a page was opened from', (tester) async {
      setScreen(tester);
      final records = await open(tester, people: 1);
      final mary = await idOf(records, 'Mary');
      final router = GoRouter.of(tester.element(_bar));
      for (final tab in ['Today', 'Schedule', 'More', 'Studies']) {
        await tester.tap(_tab(tab));
        await tester.pumpAndSettle();
        router.push('/person/$mary').ignore();
        await tester.pump();
        // It does not move with the page.
        await tester.pump(const Duration(milliseconds: 60));
        expect(tester.getRect(_bar).bottom, 844);
        await tester.pumpAndSettle();
        expect(find.text('Mary Wanjiru'), findsOneWidget, reason: tab);
        expect(_chosen(tester), tab);
      }
      // The phone's own Back button closes the page, not the app.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(RsSearchButton), findsOneWidget);
      router.push('/person/$mary').ignore();
      await tester.pumpAndSettle();
      expect(find.byType(RsSearchButton), findsNothing);
      // Tapping a tab leaves the page, for the start of that tab.
      await tester.tap(_tab('Studies'));
      await tester.pumpAndSettle();
      expect(find.byType(RsSearchButton), findsOneWidget);
      expect(router.canPop(), isFalse);
      await closeReal(tester, records);
    });

    testWidgets('makes room for the keyboard', (tester) async {
      setScreen(tester);
      final records = await open(tester, at: '/people/add');
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(_bar, findsNothing);
      expect(tester.getRect(find.text('Save')).bottom, lessThan(544));
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(_bar, findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('keeps clear of the bottom edge, once', (tester) async {
      setScreen(tester);
      tester.view.padding = const FakeViewPadding(bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      final records = await open(tester, at: '/people/add');
      final bar = tester.getRect(_bar);
      expect(bar.bottom, 844);
      expect(tester.getRect(_tab('Today')).bottom, lessThanOrEqualTo(844 - 34));
      expect(tester.getRect(find.byType(RsPage)).bottom, bar.top);
      expect(
        bar.top - tester.getRect(find.byType(RsButton)).bottom,
        closeTo(32, 0.5),
      );
      await closeReal(tester, records);
    });
  });

  group('typed words outlive a tap on a tab', () {
    testWidgets('a new study', (tester) async {
      setScreen(tester);
      final records = await open(tester, at: '/people', sample: false);
      await tester.tapText('Add study');
      const name = 'Name, or anything that helps you remember';
      await tester.write(name, 'Mama Wairimu');
      await tester.tap(_tab('Today'));
      await tester.pumpAndSettle();
      expect(field(name), findsNothing);
      await tester.tap(_tab('Studies'));
      await tester.pumpAndSettle();
      await tester.tapText('Add study');
      expect(find.text('Mama Wairimu'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('a visit', (tester) async {
      setScreen(tester);
      final records = await open(tester, people: 1);
      final mary = await idOf(records, 'Mary');
      goTo(tester, '/log/$mary');
      await tester.pumpAndSettle();
      await tester.write('What you talked about', 'Psalm 37');
      await tester.tap(_tab('Schedule'));
      await tester.pumpAndSettle();
      goTo(tester, '/log/$mary');
      await tester.pumpAndSettle();
      expect(find.text('Psalm 37'), findsOneWidget);
      await closeReal(tester, records);
    });

    testWidgets('hours', (tester) async {
      setScreen(tester);
      final records = await open(tester, at: '/hours/2026-12-27');
      await tester.write('Note', 'Market');
      await tester.tap(_tab('More'));
      await tester.pumpAndSettle();
      goTo(tester, '/hours/2026-12-27');
      await tester.pumpAndSettle();
      expect(find.text('Market'), findsOneWidget);
      // Closing it means no.
      await tester.tapNamed('Close');
      goTo(tester, '/hours/2026-12-27');
      await tester.pumpAndSettle();
      expect(find.text('Market'), findsNothing);
      await closeReal(tester, records);
    });
  });

  group('Add study', () {
    for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0)]) {
      for (final font in FontChoice.values) {
        testWidgets('is large and never in the way: ${font.name}, $width', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          setScreen(tester, width: width, height: 640, scale: scale);
          final records = await open(tester, at: '/people', font: font);
          final button = find.byType(RsAddButton);
          final place = tester.getRect(button);
          expect(place.height, greaterThanOrEqualTo(60));
          expect(place.right, closeTo(width - 20, 0.5));
          expect(place.bottom, closeTo(tester.getRect(_bar).top - 20, 0.5));
          await tester.drag(
            find.byType(CustomScrollView).last,
            const Offset(0, -9000),
          );
          await tester.pumpAndSettle();
          expect(tester.getRect(button), place, reason: 'it does not scroll');
          for (final part in [
            find.byType(RsPersonRow).last,
            find.text('1 with a friend'),
          ]) {
            expect(
              tester.getRect(part).bottom,
              lessThanOrEqualTo(place.top),
              reason: 'the last row is clear of it',
            );
          }
          await expectReachable(tester);
          handle.dispose();
          await closeReal(tester, records);
        });
      }
    }

    testWidgets('is alone when there is nobody', (tester) async {
      setScreen(tester);
      final records = await open(tester, at: '/people', sample: false);
      for (final tab in ['Studies', 'Today']) {
        await tester.tap(_tab(tab));
        await tester.pumpAndSettle();
        expect(find.byType(RsAddButton), findsOneWidget, reason: tab);
        expect(find.byType(RsSearchButton), findsNothing, reason: tab);
      }
      await closeReal(tester, records);
    });

    testWidgets('stays in reach under a message', (tester) async {
      setScreen(tester);
      final records = await open(tester, at: '/people');
      ProviderScope.containerOf(tester.element(_bar))
          .read(toastProvider.notifier)
          .show(const Toast('Saved'));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(RsToast)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(RsAddButton)).top),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await closeReal(tester, records);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resow/core/data/people_repository.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/core/widgets/rs_page.dart';

import 'package:resow/features/log_visit/voice_button.dart';

import '../widgets/devices.dart';
import '../widgets/harness.dart';
import '../widgets/real_app.dart';

/// Every page about people, on the smallest screen with the largest text.
void main() {
  setUpAll(loadFonts);

  for (final font in FontChoice.values) {
    for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0)]) {
      testWidgets('fits: ${font.name}, $width wide, ${scale * 100} %', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        setScreen(tester, width: width, height: 2400, scale: scale);
        final device = FakeDevice();
        final records = await pumpReal(
          tester,
          at: '/people',
          sample: true,
          font: font,
          overrides: [
            ...device.overrides,
            tapToRecordProvider.overrideWithValue(true),
          ],
        );
        final mary = await idOf(records, 'Mary');
        final joseph = await idOf(records, 'Joseph');
        final erased = (await records.watchPeople().first)
            .firstWhere((p) => p.status == PersonStatus.doNotCall)
            .id;
        Future<String> visit(String id) async =>
            (await records.watchPerson(id).first)!.visits.first.id;

        // A sheet lies over other words, so only a page is checked for words
        // that touch.
        Future<void> check(String what, {bool sheet = true}) async {
          expect(tester.takeException(), isNull, reason: what);
          if (!sheet) expectTextFits(tester, reason: what);
          await expectReachable(tester);
        }

        Future<void> go(String to) async {
          GoRouter.of(tester.element(find.byType(RsPage).first)).go(to);
          await tester.pumpAndSettle();
          await check(to, sheet: false);
        }

        await check('/people', sheet: false);
        for (final to in [
          '/people/search',
          '/person/$joseph',
          '/person/${await idOf(records, 'Esther')}',
          '/person/${await idOf(records, 'Samuel')}',
          '/person/$erased',
          '/person/nobody',
          '/person/$joseph/visits',
          '/person/$joseph/visit/${await visit(joseph)}',
          '/person/$joseph/lesson',
          '/person/$mary/visit/${await visit(mary)}/items',
        ]) {
          await go(to);
        }

        // "Start visiting again" is wider than the smallest screen at 200 %.
        // Button text never wraps, so it becomes a little smaller there.
        GoRouter.of(tester.element(find.byType(RsPage).first))
            .go('/person/${await idOf(records, 'Alice')}');
        await tester.pumpAndSettle();
        await check('stopped visiting', sheet: scale > 1);

        await go('/person/$mary/edit');
        await tester.tapText('Picture');
        await check('pictures');
        await tester.tapText('Another emoji');
        await check('another emoji', sheet: false);
        await tester.tapNamed('Close');
        await tester.tapText('Best time');
        await check('best time');
        await tester.tapText('Saturday');
        await check('time');
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tapText('First met');
        expect(tester.takeException(), isNull);
        expectTextFits(tester, reason: 'first met');
        await tester.tapNamed('Close');
        await tester.holdToDelete();
        await check('delete');
        await tester.tapText('Cancel');

        await go('/people/add');
        await tester.tapText('Add more details');
        await check('more details', sheet: false);

        await go('/person/$mary');
        await tester.tapNamed('More choices for Mary');
        await check('choices');
        await tester.tapText('Do not call');
        await check('do not call');
        await tester.tapText('Cancel');

        await go('/log/$mary');
        await tester.tapNamed('Hold to record a voice note');
        await check('microphone');
        await tester.tapText('Continue');
        await tester.tapText('Start recording');
        await check('recording');
        await tester.tapText('Stop and keep');
        await tester.tapText('Voice note');
        await check('voice note');

        handle.dispose();
        await closeReal(tester, records);
      });
    }
  }
}

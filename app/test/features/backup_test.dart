import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:resow/core/crypto/slow_key.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/theme/type.dart';
import 'package:resow/features/backup/backup_page.dart';
import 'package:resow/features/backup/files.dart';

import '../widgets/harness.dart';
import '../widgets/real_app.dart';
import 'safety_support.dart';

class FakeFiles implements Files {
  FakeFiles([this.stored]);

  Uint8List? stored;
  String name = 'resow-24-december.resow';
  bool refuses = false;
  bool cancels = false;

  @override
  bool get canSend => true;
  @override
  Future<PickedFile?> pick() async =>
      stored == null ? null : (name: name, read: () async => stored!);
  @override
  Future<bool> save(String name, Uint8List bytes) async {
    if (refuses) throw StateError('full');
    if (cancels) return false;
    this.name = name;
    stored = bytes;
    return true;
  }

  @override
  Future<bool> send(String name, Uint8List bytes) => save(name, bytes);
}

void main() {
  setUpAll(loadFonts);

  overrides(FakeFiles files) => [
    filesProvider.overrideWithValue(files),
    backupCostProvider.overrideWithValue(
      const KeyCost(memory: 1024, passes: 1),
    ),
  ];

  /// The locking runs beside the test, in real time.
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(finder, findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, String words) async {
    await tester.ensureVisible(find.text(words));
    await tester.tap(find.text(words));
    await tester.pumpAndSettle();
  }

  Finder field(int i) => find.byType(EditableText).at(i);

  Future<FakeFiles> madeFrom(WidgetTester tester, int people) async {
    final files = FakeFiles();
    final records = await pumpReal(
      tester,
      at: '/more/backup',
      seed: (records) => addPeople(records, people),
      overrides: overrides(files),
    );
    await tester.enterText(field(0), 'blue gate kiosk');
    await tester.enterText(field(1), 'blue gate kiosk');
    await tap(tester, 'Continue');
    await waitFor(tester, find.text('Save file'));
    await tap(tester, 'Save file');
    await closeReal(tester, records);
    return files;
  }

  Future<void> open(WidgetTester tester, String passphrase) async {
    await tester.enterText(field(0), passphrase);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
  }

  testWidgets('make a backup', (tester) async {
    setScreen(tester);
    final files = FakeFiles();
    final records = await pumpReal(
      tester,
      at: '/more/backup',
      seed: (records) => addPeople(records, 2),
      overrides: overrides(files),
    );
    expect(find.text('Never saved'), findsOneWidget);
    await tester.enterText(field(0), 'short');
    await tap(tester, 'Continue');
    expect(find.textContaining('at least 10 letters'), findsOneWidget);
    await tester.enterText(field(0), 'blue gate kiosk');
    await tester.enterText(field(1), 'blue gate kiosl');
    await tap(tester, 'Continue');
    expect(find.textContaining('The two are different'), findsOneWidget);
    await tester.enterText(field(1), 'blue gate kiosk');
    await tap(tester, 'Continue');
    await waitFor(tester, find.text('Your backup is ready'));

    files.cancels = true;
    await tap(tester, 'Save file');
    expect((await records.watchSafety().first).lastBackup, isNull);
    files
      ..cancels = false
      ..refuses = true;
    await tap(tester, 'Save file');
    expect(find.textContaining('The file was not saved.'), findsOneWidget);
    files.refuses = false;
    await tap(tester, 'Save file');
    expect(find.text('Your backup is saved'), findsOneWidget);
    expect(files.name, 'resow-27-december.resow');
    expect((await records.watchSafety().first).lastBackup, isNotNull);
    await closeReal(tester, records);
  });

  testWidgets('import into an empty phone', (tester) async {
    setScreen(tester);
    final files = await madeFrom(tester, 3);
    final records = await pumpReal(
      tester,
      at: '/more/import',
      overrides: overrides(files),
    );
    await tap(tester, 'Choose a file');
    await open(tester, 'wrong words here');
    await waitFor(
      tester,
      find.text(
        'That passphrase doesn’t open this backup. Nothing has changed.',
      ),
    );
    expect(find.text('Try again'), findsOneWidget);
    await open(tester, 'blue gate kiosk');
    await waitFor(tester, find.text('3\u00A0studies, 0\u00A0visits'));
    await tap(tester, 'Add to what is here');
    await waitFor(tester, find.text('Your backup is in'));
    expect(await records.watchPeople().first, hasLength(3));
    await closeReal(tester, records);
  });

  testWidgets('Replace asks first', (tester) async {
    setScreen(tester);
    final files = await madeFrom(tester, 1);
    final records = await pumpReal(
      tester,
      at: '/more/import',
      seed: (records) => addPeople(records, 2),
      overrides: overrides(files),
    );
    await tap(tester, 'Choose a file');
    await open(tester, 'blue gate kiosk');
    await waitFor(tester, find.text('Replace everything'));
    await tap(tester, 'Replace everything');
    expect(
      find.text(
        'Your 2\u00A0studies and their visits will be deleted. This cannot be '
        'undone.',
      ),
      findsOneWidget,
    );
    await tap(tester, 'Cancel');
    expect(await records.watchPeople().first, hasLength(2));
    await tap(tester, 'Replace everything');
    await tap(tester, 'Replace');
    await waitFor(tester, find.text('Your backup is in'));
    expect(await records.watchPeople().first, hasLength(1));
    await closeReal(tester, records);
  });

  testWidgets('someone deleted here is asked about', (tester) async {
    setScreen(tester);
    final files = FakeFiles();
    final records = await pumpReal(
      tester,
      at: '/more/backup',
      seed: (records) => addPeople(records, 2),
      overrides: overrides(files),
    );
    await tester.enterText(field(0), 'blue gate kiosk');
    await tester.enterText(field(1), 'blue gate kiosk');
    await tap(tester, 'Continue');
    await waitFor(tester, find.text('Save file'));
    await tap(tester, 'Save file');
    final gone = (await records.watchPeople().first).first.id;
    await records.deletePerson(gone);
    GoRouter.of(tester.element(find.text('Done'))).go('/more/import');
    await tester.pumpAndSettle();
    await tap(tester, 'Choose a file');
    await open(tester, 'blue gate kiosk');
    await waitFor(
      tester,
      find.text(
        'This backup includes 1\u00A0person you deleted or marked Do not call.',
      ),
    );
    await tap(tester, 'Bring back');
    await tap(tester, 'Add to what is here');
    await waitFor(tester, find.text('Your backup is in'));
    expect(await records.watchPeople().first, hasLength(2));
    await closeReal(tester, records);
  });

  testWidgets('other files are refused in words', (tester) async {
    setScreen(tester);
    final records = await pumpReal(
      tester,
      at: '/more/import',
      overrides: overrides(FakeFiles(Uint8List(500))),
    );
    await tap(tester, 'Choose a file');
    await open(tester, 'blue gate kiosk');
    await waitFor(
      tester,
      find.text('This file is not a Resow backup. Nothing has changed.'),
    );
    await closeReal(tester, records);
  });

  testWidgets('it all fits at 320 wide with large text', (tester) async {
    final handle = tester.ensureSemantics();
    // Only a file name may be cut between lines: it can be one endless word.
    final files = await madeFrom(tester, 2)
      ..name = 'mine.resow';
    late DriftRecords records;
    await expectFits(tester, (FontChoice font) async {
      records = await pumpReal(
        tester,
        at: '/more/backup',
        font: font,
        overrides: overrides(files),
      );
    }, reason: 'Back up');
    await closeReal(tester, records);
    setScreen(tester, width: 320, height: 1600, scale: 2);
    records = await pumpReal(
      tester,
      at: '/more/import',
      seed: (records) => addPeople(records, 1),
      overrides: overrides(files),
    );
    expectTextFits(tester, reason: 'choose');
    await tap(tester, 'Choose a file');
    await open(tester, 'blue gate kiosk');
    await waitFor(tester, find.text('Replace everything'));
    expectTextFits(
      tester,
      reason: 'inside',
      shrunk: {'Add to what is here', 'Replace everything'},
    );
    await tap(tester, 'Add to what is here');
    await waitFor(tester, find.text('Your backup is in'));
    expectTextFits(tester, reason: 'done');
    await closeReal(tester, records);
    handle.dispose();
  });
}

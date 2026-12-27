import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/models.dart';
import 'package:resow/core/data/people_repository.dart';

import '../widgets/harness.dart';
import '../widgets/real_app.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('Today shows what the real records hold', (tester) async {
    setScreen(tester);
    final records = await pumpReal(
      tester,
      seed: (records) async {
        final id = await records.addPerson(
          const PersonDetails(name: 'Mary Wanjiru'),
        );
        await records.logVisit(
          NewVisit(
            personId: id,
            outcome: VisitOutcome.met,
            next: const LocalSlot(2026, 12, 27, 14, 0),
          ),
        );
      },
    );
    expect(find.text('Mary Wanjiru'), findsOneWidget);
    await closeReal(tester, records);
  });
}

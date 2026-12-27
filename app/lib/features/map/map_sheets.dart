import 'package:flutter/widgets.dart';

import '../../core/data/people_repository.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_sheet.dart';

/// Our own question, before the system's. True only for "Continue".
Future<bool> askForPlace(BuildContext context, {required String title}) async =>
    await showRsSheet<bool>(
      context,
      title: title,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const RsText(
              'Resow uses your location to save this spot and show where you '
              'are on the map. Only while the app is open.',
              tone: Tone.soft,
            ),
            const SizedBox(height: Space.s20),
            RsButton('Continue', onTap: () => Navigator.of(context).pop(true)),
            const SizedBox(height: Space.s4),
            RsWordButton(
              'Not now',
              onTap: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    ) ??
    false;

/// Null when closed. [person] is null for someone new.
Future<({PersonSummary? person})?> askWhoLivesHere(
  BuildContext context,
  List<PersonSummary> people,
) => showRsSheet<({PersonSummary? person})>(
  context,
  title: 'Who lives here?',
  builder: (context) => ListView.builder(
    shrinkWrap: true,
    padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
    itemCount: people.length + 1,
    itemBuilder: (context, i) => RsChoiceRow(
      label: i == 0 ? 'Someone new' : people[i - 1].name,
      chosen: false,
      onTap: () =>
          Navigator.of(context).pop((person: i == 0 ? null : people[i - 1])),
    ),
  ),
);

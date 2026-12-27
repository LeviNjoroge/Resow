import 'package:flutter/widgets.dart';

import '../../core/data/people_repository.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_sheet.dart';
import 'person_words.dart';

enum PersonChoice {
  edit('Edit', 'Name, place, phone and picture'),
  share('Share', 'A link that works once'),
  handOver('Hand over', 'A friend visits for a while'),
  handBack('Hand back', 'Your visits go along'),
  doNotReturn('Do not return', 'Stop visiting, keep the notes'),
  visitAgain('Start visiting again', 'Their plans come back'),
  doNotCall('Do not call', 'Delete the notes, keep the place');

  const PersonChoice(this.label, this.line);

  final String label;
  final String line;
}

/// Someone who belongs to a friend is handed back, not passed on.
List<PersonChoice> choicesFor(PersonSummary person) => [
  PersonChoice.edit,
  if (person.coveringFor != null)
    PersonChoice.handBack
  else ...[
    PersonChoice.share,
    if (person.status == PersonStatus.active) PersonChoice.handOver,
  ],
  if (person.status == PersonStatus.doNotReturn)
    PersonChoice.visitAgain
  else
    PersonChoice.doNotReturn,
  PersonChoice.doNotCall,
];

Future<PersonChoice?> showPersonMenu(
  BuildContext context,
  PersonSummary person,
) => showRsSheet<PersonChoice>(
  context,
  title: 'Choices for ${shortName(person.name)}',
  showTitle: false,
  builder: (context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
    child: Column(
      children: [
        for (final choice in choicesFor(person))
          RsListRow(
            name: choice.label,
            line: choice.line,
            onTap: () => Navigator.of(context).pop(choice),
          ),
      ],
    ),
  ),
);

import 'package:flutter/widgets.dart';

import '../../core/data/models.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_sheet.dart';
import '../when.dart';

enum NextVisitChoice { suggested, keep, another, later }

/// The suggestion, the day already chosen if it is a different one, another
/// day, or later. Null when closed without choosing.
Future<NextVisitChoice?> showNextVisitSheet(
  BuildContext context, {
  required When when,
  required LocalSlot suggested,
  required LocalSlot? chosen,
  required bool decideLater,
}) => showRsSheet<NextVisitChoice>(
  context,
  title: 'Next visit',
  builder: (context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s32),
    child: Column(
      children: [
        for (final (label, ticked, choice) in [
          (
            when.planned(suggested),
            chosen == null && !decideLater,
            NextVisitChoice.suggested,
          ),
          if (chosen != null)
            (when.planned(chosen), !decideLater, NextVisitChoice.keep),
          ('Another day or time', false, NextVisitChoice.another),
          ('Decide later', decideLater, NextVisitChoice.later),
        ])
          RsChoiceRow(
            label: label,
            chosen: ticked,
            onTap: () => Navigator.of(context).pop(choice),
          ),
      ],
    ),
  ),
);

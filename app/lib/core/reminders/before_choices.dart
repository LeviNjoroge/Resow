import 'package:flutter/widgets.dart';

import '../data/plans.dart';
import '../theme/look.dart';
import '../widgets/rs_rows.dart';
import '../widgets/rs_sheet.dart';
import 'reminder_rules.dart';

/// What "Add another" offers, in minutes before the visit.
const _more = [
  15,
  30,
  2 * 60,
  3 * 60,
  2 * ReminderChoices.oneDay,
  3 * ReminderChoices.oneDay,
  7 * ReminderChoices.oneDay,
];

/// How long before a visit to remind. A length that was added and then turned
/// off stays in the list until the screen closes, so a slip is easy to undo.
class BeforeChoices extends StatefulWidget {
  const BeforeChoices({
    super.key,
    required this.chosen,
    required this.onChanged,
  });

  final List<int> chosen;
  final ValueChanged<List<int>> onChanged;

  @override
  State<BeforeChoices> createState() => _BeforeChoicesState();
}

class _BeforeChoicesState extends State<BeforeChoices> {
  final _shown = {ReminderChoices.oneDay, ReminderChoices.oneHour};

  void _set(int minutes, bool on) => widget.onChanged(
    ({...widget.chosen.where((m) => m != minutes), if (on) minutes}.toList())
      ..sort((a, b) => b.compareTo(a)),
  );

  Future<void> _add() async {
    final minutes = await showRsSheet<int>(
      context,
      title: 'Remind me',
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
        children: [
          for (final minutes in _more)
            if (!_shown.contains(minutes))
              RsChoiceRow(
                label: '${lengthWords(minutes)} before',
                chosen: false,
                onTap: () => Navigator.of(context).pop(minutes),
              ),
        ],
      ),
    );
    if (minutes != null && mounted) _set(minutes, true);
  }

  @override
  Widget build(BuildContext context) {
    _shown.addAll(widget.chosen);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final minutes in _shown.toList()..sort((a, b) => b.compareTo(a)))
          RsChoiceRow(
            label: '${lengthWords(minutes)} before',
            chosen: widget.chosen.contains(minutes),
            onTap: () => _set(minutes, !widget.chosen.contains(minutes)),
          ),
        if (!_shown.containsAll(_more))
          RsChoiceRow(label: 'Add another', chosen: false, onTap: _add),
      ],
    );
  }
}

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../when.dart';

/// "December", or "December 2025" when a month alone could mean two years.
String monthName(DateTime month, DateTime now) {
  final away = (month.year - now.year) * 12 + month.month - now.month;
  final name = months[month.month - 1];
  return away.abs() < 12 ? name : '$name ${month.year}';
}

/// The arrows to the month before and the month after.
class MonthArrows extends StatelessWidget {
  const MonthArrows({super.key, required this.month, required this.onTurn});

  final DateTime month;
  final ValueChanged<int> onTurn;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (by, glyph) in const [
        (-1, Glyph.chevronLeft),
        (1, Glyph.chevronRight),
      ])
        RsTool(
          glyph,
          name: months[(month.month - 1 + by) % 12],
          onTap: () => onTurn(by),
        ),
    ],
  );
}

/// The month as the page's title, with its tools. They drop below a long name
/// in large text.
class MonthTitle extends StatelessWidget {
  const MonthTitle({
    super.key,
    required this.month,
    required this.now,
    required this.onTurn,
    required this.extra,
  });

  final DateTime month;
  final DateTime now;
  final ValueChanged<int> onTurn;
  final Widget extra;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.s12, bottom: Space.s4),
    child: LayoutBuilder(
      // Slightly wider than the text, so the last picture lines up with it
      // and not its larger button.
      builder: (context, box) => OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        alignment: AlignmentDirectional.centerStart,
        minWidth: box.maxWidth + Space.s12,
        maxWidth: box.maxWidth + Space.s12,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: LargeTitle(monthName(month, now)),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MonthArrows(month: month, onTurn: onTurn),
                extra,
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

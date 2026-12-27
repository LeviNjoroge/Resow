import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

import '../../features/when.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'rs_tap.dart';

/// A month of days, Monday first.
class RsMonth extends StatelessWidget {
  const RsMonth({
    super.key,
    required this.month,
    this.from,
    this.until,
    this.marked = const {},
    required this.chosen,
    required this.onChosen,
  });

  final DateTime month;

  /// Days before this one cannot be chosen.
  final DateTime? from;

  /// Days after this one cannot be chosen.
  final DateTime? until;

  /// Days of the month with a dot under them.
  final Set<int> marked;
  final DateTime chosen;
  final ValueChanged<DateTime> onChosen;

  @override
  Widget build(BuildContext context) {
    final blanks = month.weekday - 1;
    final length = DateTime.utc(month.year, month.month + 1, 0).day;
    return LayoutBuilder(
      // Slightly wider than the text, so the numbers line up with its edges.
      builder: (context, box) => OverflowBox(
        fit: OverflowBoxFit.deferToChild,
        maxWidth: box.maxWidth + 12,
        child: Column(
          children: [
            Row(
              children: [
                for (final name in weekdays)
                  Expanded(
                    child: RsText(
                      name[0],
                      spoken: name,
                      role: TextRole.weekday,
                      tone: Tone.soft,
                      align: TextAlign.center,
                    ),
                  ),
              ],
            ),
            for (var first = 1 - blanks; first <= length; first += 7)
              Row(
                children: [
                  for (var d = first; d < first + 7; d++)
                    Expanded(
                      child: d < 1 || d > length
                          ? const SizedBox(height: Space.s48)
                          : _day(DateTime.utc(month.year, month.month, d)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _day(DateTime day) => _Day(
    day: day,
    chosen: day == chosen,
    marked: marked.contains(day.day),
    onTap:
        (from != null && day.isBefore(from!)) ||
            (until != null && day.isAfter(until!))
        ? null
        : () => onChosen(day),
  );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.chosen,
    required this.marked,
    required this.onTap,
  });

  final DateTime day;
  final bool chosen;
  final bool marked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    label:
        '${weekdays[day.weekday - 1]} ${day.day} ${months[day.month - 1]} '
        '${day.year}${marked ? ', has visits' : ''}',
    selected: chosen,
    // Seven columns come before 48 px on the narrowest phones.
    minWidth: 0,
    align: Alignment.center,
    child: SizedBox(
      height: Space.s48,
      width: double.infinity,
      child: CustomPaint(
        foregroundPainter: marked
            ? _Dot(Look.of(context).palette.accent)
            : null,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: chosen
                ? ShapeDecoration(
                    color: Look.of(context).palette.accent,
                    shape: const CircleBorder(),
                  )
                : null,
            child: RsText(
              '${day.day}',
              role: chosen ? TextRole.dayChosen : TextRole.day,
              tone: chosen
                  ? Tone.onAccent
                  : onTap == null
                  ? Tone.soft
                  : Tone.ink,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Dot extends CustomPainter {
  const _Dot(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    Offset(size.width / 2, size.height - 3.5),
    2.5,
    Paint()..color = colour,
  );

  @override
  bool shouldRepaint(_Dot old) => old.colour != colour;
}

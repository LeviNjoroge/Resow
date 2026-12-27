import 'package:flutter/widgets.dart';

import '../../core/theme/look.dart';
import '../../core/widgets/rs_tap.dart';
import 'schedule_state.dart';

/// "31 of 50 hours" over a bar. Numbers only: no praise and no warnings.
class HoursMeter extends StatelessWidget {
  const HoursMeter({
    super.key,
    required this.minutes,
    required this.goal,
    required this.onTap,
  });

  final int minutes;

  /// In hours. Without one there is no bar.
  final int? goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    final hours = hoursNumber(minutes);
    final words = goal == null
        ? '$hours hour${hours == '1' ? '' : 's'}'
        : '$hours of $goal hours';
    return RsTap(
      onTap: onTap,
      label: '$words. Add hours',
      minWidth: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RsText(words),
          if (goal case final goal? when goal > 0) ...[
            const SizedBox(height: Space.s12),
            Container(
              height: 6,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              alignment: AlignmentDirectional.centerStart,
              decoration: ShapeDecoration(
                color: palette.surfaceTint,
                shape: const StadiumBorder(),
              ),
              foregroundDecoration: ShapeDecoration(
                shape: StadiumBorder(side: BorderSide(color: palette.control)),
              ),
              child: FractionallySizedBox(
                widthFactor: (minutes / 60 / goal).clamp(0, 1),
                child: ColoredBox(
                  color: palette.accent,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

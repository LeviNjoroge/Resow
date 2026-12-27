import 'package:flutter/widgets.dart';

import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_month.dart';
import '../../core/widgets/rs_page.dart';
import '../when.dart';

/// A day up to today. Tapping one answers with it.
class ChooseDayPage extends StatefulWidget {
  const ChooseDayPage({
    super.key,
    required this.title,
    required this.start,
    required this.today,
  });

  final String title;
  final DateTime start;
  final DateTime today;

  @override
  State<ChooseDayPage> createState() => _ChooseDayPageState();
}

class _ChooseDayPageState extends State<ChooseDayPage> {
  late DateTime _month = DateTime.utc(widget.start.year, widget.start.month);
  late final _today = DateTime.utc(
    widget.today.year,
    widget.today.month,
    widget.today.day,
  );

  RsTool _turn(Glyph glyph, int by) {
    final month = DateTime.utc(_month.year, _month.month + by);
    return RsTool(
      glyph,
      name: months[month.month - 1],
      onTap: () => setState(() => _month = month),
    );
  }

  @override
  Widget build(BuildContext context) {
    final after = DateTime.utc(_month.year, _month.month + 1);
    final name = months[_month.month - 1];
    return RsPage(
      tools: (
        RsTool(
          Glyph.x,
          name: 'Close',
          onTap: () => Navigator.of(context).pop(),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _turn(Glyph.chevronLeft, -1),
            // Keeps its place, so the other arrow does not jump.
            if (after.isAfter(_today))
              const SizedBox(width: Space.s48)
            else
              _turn(Glyph.chevronRight, 1),
          ],
        ),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: Space.s4),
              Semantics(
                liveRegion: true,
                child: LargeTitle(
                  _month.year == _today.year ? name : '$name ${_month.year}',
                ),
              ),
              const SizedBox(height: Space.s8),
              RsText(widget.title, tone: Tone.soft),
              const SizedBox(height: Space.s12),
              RsMonth(
                month: _month,
                until: _today,
                chosen: DateTime.utc(
                  widget.start.year,
                  widget.start.month,
                  widget.start.day,
                ),
                onChosen: (day) => Navigator.of(context).pop(day),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

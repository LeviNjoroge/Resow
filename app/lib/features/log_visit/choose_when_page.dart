import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

import '../../core/data/models.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_tap.dart';
import '../when.dart';
import 'time_sheet.dart';

/// A month, a time and one button. Answers with the chosen day and time.
class ChooseWhenPage extends StatefulWidget {
  const ChooseWhenPage({
    super.key,
    required this.name,
    required this.start,
    required this.now,
  });

  final String name;
  final LocalSlot start;
  final DateTime now;

  @override
  State<ChooseWhenPage> createState() => _ChooseWhenPageState();
}

class _ChooseWhenPageState extends State<ChooseWhenPage> {
  late DateTime _day = widget.start.dayUtc;
  late int _hour = widget.start.hour;
  late int _minute = widget.start.minute;
  late DateTime _month = DateTime.utc(_day.year, _day.month);

  late final _today = DateTime.utc(
    widget.now.year,
    widget.now.month,
    widget.now.day,
  );

  void _turn(int by) =>
      setState(() => _month = DateTime.utc(_month.year, _month.month + by));

  String _nameOf(DateTime month) => months[month.month - 1];

  Future<void> _chooseTime() async {
    final time = await showTimeSheet(
      context,
      when: When.of(context, widget.now),
      hour: _hour,
      minute: _minute,
    );
    if (time == null || !mounted) return;
    setState(() {
      _hour = time.$1;
      _minute = time.$2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final when = When.of(context, widget.now);
    final before = DateTime.utc(_month.year, _month.month - 1);
    final after = DateTime.utc(_month.year, _month.month + 1);
    final canGoBack = _month.isAfter(_today);
    // A month name is enough until it could mean two different years.
    final monthsAhead =
        (_month.year - _today.year) * 12 + _month.month - _today.month;
    final title = monthsAhead < 12
        ? _nameOf(_month)
        : '${_nameOf(_month)} ${_month.year}';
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
            Visibility(
              visible: canGoBack,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: RsTool(
                Glyph.chevronLeft,
                name: _nameOf(before),
                onTap: canGoBack ? () => _turn(-1) : null,
              ),
            ),
            RsTool(
              Glyph.chevronRight,
              name: _nameOf(after),
              onTap: () => _turn(1),
            ),
          ],
        ),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.s4),
              Semantics(liveRegion: true, child: LargeTitle(title)),
              const SizedBox(height: Space.s8),
              RsText(widget.name, tone: Tone.soft),
              const SizedBox(height: Space.s12),
              _Month(
                month: _month,
                today: _today,
                chosen: _day,
                onChosen: (day) => setState(() => _day = day),
              ),
              const SizedBox(height: Space.s20),
              RsSettingRow(
                label: 'Time',
                value: when.time(_hour, _minute),
                onTap: _chooseTime,
              ),
            ],
          ),
        ),
      ],
      bottomGap: Space.s16,
      bottom: RsButton(
        'Choose',
        wide: true,
        onTap: () => Navigator.of(context)
            .pop(LocalSlot(_day.year, _day.month, _day.day, _hour, _minute)),
      ),
    );
  }
}

class _Month extends StatelessWidget {
  const _Month({
    required this.month,
    required this.today,
    required this.chosen,
    required this.onChosen,
  });

  final DateTime month;
  final DateTime today;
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
    onTap: day.isBefore(today) ? null : () => onChosen(day),
  );
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.chosen, required this.onTap});

  final DateTime day;
  final bool chosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    label:
        '${weekdays[day.weekday - 1]} ${day.day} ${months[day.month - 1]} '
        '${day.year}',
    selected: chosen,
    // Seven columns come before 48 px on the narrowest phones.
    minWidth: 0,
    align: Alignment.center,
    child: SizedBox(
      height: Space.s48,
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
  );
}

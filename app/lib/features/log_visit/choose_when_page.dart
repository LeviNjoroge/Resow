import 'package:flutter/widgets.dart';

import '../../core/data/models.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_month.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../when.dart';
import 'time_sheet.dart';

/// A month, a time and one button. Answers with the chosen day and time, or
/// hands it to [onDone].
class ChooseWhenPage extends StatefulWidget {
  const ChooseWhenPage({
    super.key,
    required this.name,
    required this.start,
    required this.now,
    this.action = 'Choose',
    this.onDone,
    this.onClose,
    this.more = const [],
    this.above,
    this.below,
  });

  final String name;
  final LocalSlot start;
  final DateTime now;
  final String action;
  final ValueChanged<LocalSlot>? onDone;
  final VoidCallback? onClose;

  /// Rows under the time.
  final List<Widget> more;

  /// Around the button.
  final Widget? above;
  final Widget? below;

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
    final slot = LocalSlot(_day.year, _day.month, _day.day, _hour, _minute);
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
          onTap: widget.onClose ?? () => Navigator.of(context).pop(),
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
              RsMonth(
                month: _month,
                from: _today,
                chosen: _day,
                onChosen: (day) => setState(() => _day = day),
              ),
              const SizedBox(height: Space.s20),
              RsSettingRow(
                label: 'Time',
                value: when.time(_hour, _minute),
                onTap: _chooseTime,
              ),
              ...widget.more,
            ],
          ),
        ),
      ],
      bottomGap: Space.s16,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?widget.above,
          RsButton(
            widget.action,
            wide: true,
            onTap: () => widget.onDone == null
                ? Navigator.of(context).pop(slot)
                : widget.onDone!(slot),
          ),
          ?widget.below,
        ],
      ),
    );
  }
}

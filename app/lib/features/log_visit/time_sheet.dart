import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/theme/look.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_sheet.dart';
import '../when.dart';

/// Every quarter of an hour in one list, opened at the current time. One tap
/// chooses, with no wheel to steer.
Future<(int, int)?> showTimeSheet(
  BuildContext context, {
  required When when,
  required int hour,
  required int minute,
}) {
  final chosen = hour * 60 + minute;
  final times = {for (var t = 0; t < 24 * 60; t += 15) t, chosen}.toList()
    ..sort();
  final row = math.max(
    52.0,
    Look.of(context).scaler.scale(17) * 24 / 17 + Space.s16,
  );
  return showRsSheet(
    context,
    title: 'Time',
    builder: (context) => SizedBox(
      height: MediaQuery.heightOf(context) * 0.5,
      child: _Times(times: times, chosen: chosen, row: row, when: when),
    ),
  );
}

class _Times extends StatefulWidget {
  const _Times({
    required this.times,
    required this.chosen,
    required this.row,
    required this.when,
  });

  final List<int> times;
  final int chosen;
  final double row;
  final When when;

  @override
  State<_Times> createState() => _TimesState();
}

class _TimesState extends State<_Times> {
  late final _scroll = ScrollController(
    // A little above, so it is clear that earlier times exist.
    initialScrollOffset: math.max(
      0,
      (widget.times.indexOf(widget.chosen) - 2) * widget.row,
    ),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView.builder(
    controller: _scroll,
    padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s32),
    itemExtent: widget.row,
    itemCount: widget.times.length,
    itemBuilder: (context, i) {
      final t = widget.times[i];
      return RsChoiceRow(
        label: widget.when.time(t ~/ 60, t % 60),
        chosen: t == widget.chosen,
        onTap: () => Navigator.of(context).pop((t ~/ 60, t % 60)),
      );
    },
  );
}

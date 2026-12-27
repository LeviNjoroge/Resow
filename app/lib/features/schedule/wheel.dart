import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/theme/look.dart';
import '../../core/theme/type.dart';

/// Three values under each other, the middle one chosen. Drag it, tap a
/// neighbour, use the arrow keys, or raise and lower it with a screen reader.
class Wheel extends StatefulWidget {
  const Wheel({
    super.key,
    required this.name,
    required this.values,
    required this.unit,
    required this.chosen,
    required this.onChosen,
  });

  final String name;
  final List<int> values;

  /// The word after the chosen number.
  final String Function(int value) unit;
  final int chosen;
  final ValueChanged<int> onChosen;

  @override
  State<Wheel> createState() => _WheelState();
}

class _WheelState extends State<Wheel> {
  late final _scroll = FixedExtentScrollController(
    initialItem: widget.values.indexOf(widget.chosen),
  );
  var _focused = false;

  int get _index => widget.values.indexOf(widget.chosen);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (index < 0 || index >= widget.values.length) return;
    final duration = Motion.of(context);
    if (duration == Duration.zero) return _scroll.jumpToItem(index);
    _scroll.animateToItem(index, duration: duration, curve: Motion.curve);
  }

  String _words(int value) => '$value\u00A0${widget.unit(value)}';

  double _width(BuildContext context, TextStyle style) {
    var widest = 0.0;
    for (final value in {widget.values.first, 1, widget.values.last}) {
      final painter = TextPainter(
        text: TextSpan(text: _words(value), style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    return widest + 2;
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final row = math.max(Space.s48, look.scaler.scale(26) + Space.s16);
    final i = _index;
    return Semantics(
      container: true,
      label: widget.name,
      value: _words(widget.chosen),
      increasedValue: i + 1 < widget.values.length
          ? _words(widget.values[i + 1])
          : null,
      decreasedValue: i > 0 ? _words(widget.values[i - 1]) : null,
      onIncrease: i + 1 < widget.values.length ? () => _go(i + 1) : null,
      onDecrease: i > 0 ? () => _go(i - 1) : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowUp): _Step(-1),
          SingleActivator(LogicalKeyboardKey.arrowDown): _Step(1),
        },
        actions: {
          _Step: CallbackAction<_Step>(
            onInvoke: (step) => _go(_index + step.by),
          ),
        },
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: _focused
                ? Border.all(
                    color: look.palette.accent,
                    width: 3,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  )
                : null,
          ),
          child: SizedBox(
            width: _width(context, look.style(TextRole.title)),
            height: row * 3,
            child: ListWheelScrollView.useDelegate(
              controller: _scroll,
              itemExtent: row,
              // Flat, like the drawing.
              diameterRatio: 100,
              perspective: 0.0001,
              physics: const FixedExtentScrollPhysics(),
              onSelectedItemChanged: (i) => widget.onChosen(widget.values[i]),
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: widget.values.length,
                builder: (context, i) {
                  final value = widget.values[i];
                  final chosen = value == widget.chosen;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _go(i),
                    child: Center(
                      child: RsText(
                        chosen ? _words(value) : '$value',
                        role: chosen ? TextRole.title : TextRole.body,
                        tone: chosen ? Tone.ink : Tone.soft,
                        wrap: false,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends Intent {
  const _Step(this.by);

  final int by;
}

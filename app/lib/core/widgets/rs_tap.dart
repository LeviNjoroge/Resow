import 'package:flutter/widgets.dart';

import '../theme/look.dart';

/// Everything that can be tapped goes through here: at least 48 by 48, one
/// spoken node, keyboard activation, and a focus ring that is never removed.
class RsTap extends StatefulWidget {
  const RsTap({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.selected,
    this.radius = 12,
    this.minHeight = Space.s48,
    this.minWidth = Space.s48,
    this.ring = Tone.accent,
    this.align = AlignmentDirectional.centerStart,
  });

  /// Null while the control cannot be used.
  final VoidCallback? onTap;
  final Widget child;

  /// Spoken instead of the text inside.
  final String? label;

  /// Whether this is the chosen one of a group. Null when there is no choice.
  final bool? selected;
  final double radius;
  final double minHeight;
  final double minWidth;
  final Tone ring;
  final AlignmentGeometry align;

  @override
  State<RsTap> createState() => _RsTapState();
}

class _RsTapState extends State<RsTap> {
  var _pressed = false;
  var _focused = false;

  void _press(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  Object? _activate(Intent _) {
    widget.onTap?.call();
    return null;
  }

  late final _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _activate),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
      onInvoke: _activate,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        actions: _actions,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: enabled ? (_) => _press(true) : null,
          onTapUp: enabled ? (_) => _press(false) : null,
          onTapCancel: enabled ? () => _press(false) : null,
          child: CustomPaint(
            foregroundPainter: _focused
                ? _Ring(Look.of(context).colour(widget.ring), widget.radius)
                : null,
            child: AnimatedOpacity(
              opacity: _pressed ? 0.86 : 1,
              duration: Motion.of(context),
              curve: Motion.curve,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: widget.minHeight,
                  minWidth: widget.minWidth,
                ),
                child: Align(
                  alignment: widget.align,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ExcludeSemantics(
                    excluding: widget.label != null,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 3 px wide, 3 px outside the control.
class _Ring extends CustomPainter {
  const _Ring(this.colour, this.radius);

  final Color colour;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).inflate(4.5);
    final corner = radius.clamp(0, rect.shortestSide / 2 - 4.5) + 4.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(corner)),
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_Ring old) => old.colour != colour || old.radius != radius;
}

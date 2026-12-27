import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';
import 'rs_tap.dart';

/// Two choices side by side, or stacked when their words do not fit.
class RsSwitch extends StatelessWidget {
  const RsSwitch({
    super.key,
    required this.name,
    required this.options,
    required this.chosen,
    required this.onChosen,
  });

  /// Spoken before the choices.
  final String name;
  final List<String> options;
  final int chosen;

  /// Null while a choice cannot be made.
  final ValueChanged<int>? onChosen;

  static const _gap = 4.0;

  double _width(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final styles = [
      for (var i = 0; i < options.length; i++)
        i == chosen
            ? look.style(TextRole.chosen)
            : look.style(TextRole.body, Tone.soft),
    ];
    final widths = [
      for (var i = 0; i < options.length; i++)
        _width(options[i], styles[i]) + Space.s12 * 2,
    ];
    final natural = widths.fold(0.0, (a, b) => a + b);

    Widget option(int i) => _Option(
      label: options[i],
      chosen: i == chosen,
      onTap: onChosen == null ? null : () => onChosen!(i),
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: name,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: look.palette.surfaceTint,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_gap),
          child: LayoutBuilder(
            builder: (context, box) {
              final spare =
                  box.maxWidth - natural - _gap * (options.length - 1);
              return Flex(
                direction: spare >= 0 ? Axis.horizontal : Axis.vertical,
                spacing: _gap,
                children: [
                  for (var i = 0; i < options.length; i++)
                    SizedBox(
                      width: spare >= 0
                          ? widths[i] + spare / options.length
                          : box.maxWidth,
                      child: option(i),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.chosen,
    required this.onTap,
  });

  final String label;
  final bool chosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    return RsTap(
      onTap: onTap,
      selected: chosen,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: chosen ? palette.surface : null,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          border: chosen
              ? Border.all(
                  color: palette.control,
                  width: 1.5,
                  strokeAlign: BorderSide.strokeAlignOutside,
                )
              : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: Space.s48,
            minWidth: double.infinity,
          ),
          child: Center(
            heightFactor: 1,
            child: RsText(
              label,
              role: chosen ? TextRole.chosen : TextRole.body,
              tone: chosen ? Tone.ink : Tone.soft,
              wrap: false,
            ),
          ),
        ),
      ),
    );
  }
}

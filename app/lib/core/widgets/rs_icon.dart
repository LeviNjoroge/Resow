import 'package:flutter/widgets.dart';

import '../theme/icons.g.dart';
import '../theme/look.dart';

/// A Lucide outline at 24 px with a 1.75 px line. Never grows with the text.
/// Silent to screen readers: the control around it carries the name.
class RsIcon extends StatelessWidget {
  const RsIcon(this.glyph, {super.key, this.tone = Tone.ink});

  final Glyph glyph;
  final Tone tone;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(24),
    painter: _IconPainter(glyph, Look.of(context).colour(tone)),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.glyph, this.colour);

  final Glyph glyph;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    pathOf(glyph),
    Paint()
      ..color = colour
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.glyph != glyph || old.colour != colour;
}

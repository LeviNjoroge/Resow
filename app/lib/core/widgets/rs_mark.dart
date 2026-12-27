import 'package:flutter/widgets.dart';

import '../theme/look.dart';

/// The Resow mark, from brand/resow-mark.svg, in the accent colour. Silent to
/// screen readers.
class RsMark extends StatelessWidget {
  const RsMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(Look.of(context).palette.accent),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 128)
    ..drawPath(_mark, Paint()..color = colour);

  @override
  bool shouldRepaint(_MarkPainter old) => old.colour != colour;
}

/// On a 128 by 128 grid.
final _mark = Path()
  ..fillType = PathFillType.evenOdd
  ..moveTo(63.00, 74.13)
  ..cubicTo(62.42, 67.30, 59.25, 61.18, 63.47, 55.73)
  ..cubicTo(70.98, 46.04, 96.07, 53.30, 97.34, 15.55)
  ..cubicTo(97.38, 14.31, 96.97, 13.93, 95.87, 14.18)
  ..cubicTo(87.40, 16.06, 78.90, 15.85, 70.62, 18.62)
  ..cubicTo(64.82, 20.56, 59.39, 23.85, 55.54, 28.66)
  ..cubicTo(45.52, 41.18, 51.37, 52.03, 56.64, 64.03)
  ..cubicTo(58.56, 68.42, 59.54, 71.22, 60.64, 75.91)
  ..cubicTo(60.68, 76.09, 60.72, 76.26, 60.77, 76.44)
  ..cubicTo(60.85, 76.78, 61.04, 77.11, 61.36, 77.11)
  ..cubicTo(61.77, 77.11, 62.19, 77.11, 62.60, 77.11)
  ..cubicTo(62.93, 77.11, 63.23, 76.79, 63.20, 76.44)
  ..cubicTo(63.13, 75.67, 63.07, 74.90, 63.00, 74.13)
  ..close()
  ..moveTo(57.43, 52.29)
  ..cubicTo(56.21, 39.69, 66.19, 31.73, 77.38, 28.86)
  ..cubicTo(77.80, 28.75, 77.93, 29.11, 77.56, 29.32)
  ..cubicTo(67.39, 35.15, 62.01, 41.01, 58.06, 52.13)
  ..cubicTo(57.87, 52.66, 57.49, 52.85, 57.43, 52.29)
  ..close()
  ..moveTo(44.98, 47.56)
  ..cubicTo(44.54, 45.38, 44.42, 44.99, 43.61, 42.91)
  ..cubicTo(43.15, 41.70, 42.49, 41.40, 41.28, 41.83)
  ..cubicTo(10.93, 52.58, 9.85, 90.64, 34.97, 108.09)
  ..cubicTo(42.64, 113.42, 51.53, 116.08, 60.84, 116.27)
  ..cubicTo(72.94, 116.52, 85.61, 112.34, 94.51, 103.99)
  ..cubicTo(104.70, 94.43, 110.06, 79.28, 103.95, 66.08)
  ..cubicTo(101.89, 61.61, 98.72, 57.83, 94.50, 55.25)
  ..cubicTo(90.06, 52.54, 81.36, 49.92, 76.92, 53.79)
  ..cubicTo(74.38, 56.00, 73.85, 58.98, 77.67, 60.37)
  ..cubicTo(78.35, 60.61, 82.45, 60.53, 84.11, 60.92)
  ..cubicTo(90.84, 62.50, 95.22, 67.56, 96.35, 74.31)
  ..cubicTo(99.50, 93.12, 78.91, 107.41, 60.82, 106.85)
  ..cubicTo(27.47, 105.80, 13.49, 64.99, 43.38, 49.76)
  ..cubicTo(44.71, 49.09, 45.16, 48.47, 44.98, 47.56)
  ..close()
  ..moveTo(81.88, 93.45)
  ..cubicTo(70.11, 75.42, 53.82, 75.33, 42.23, 93.51)
  ..cubicTo(41.55, 94.57, 41.64, 95.27, 42.54, 95.99)
  ..cubicTo(54.13, 105.25, 69.98, 105.34, 81.53, 95.92)
  ..cubicTo(82.45, 95.17, 82.54, 94.48, 81.88, 93.45)
  ..close();

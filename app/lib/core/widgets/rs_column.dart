import 'package:flutter/widgets.dart';

/// Keeps a phone layout comfortable on a tablet or in a wide browser window:
/// a centred column, with the page's own colour on both sides.
class RsColumn extends StatelessWidget {
  const RsColumn({
    super.key,
    this.alignment = Alignment.topCenter,
    required this.child,
  });

  static const width = 560.0;

  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}

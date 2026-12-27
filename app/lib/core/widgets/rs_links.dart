import 'package:flutter/widgets.dart';

import 'rs_buttons.dart';

/// A few words that each do something, side by side while they fit.
class RsLinks extends StatelessWidget {
  const RsLinks(this.links, {super.key});

  final List<(String, VoidCallback)> links;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 28,
    children: [
      for (final (label, onTap) in links) RsWordButton(label, onTap: onTap),
    ],
  );
}

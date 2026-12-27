import 'package:flutter/widgets.dart';

import '../routing/routes.dart';
import '../theme/icons.g.dart';
import '../theme/look.dart';
import 'rs_buttons.dart';

/// Back, or close, at the top left of a page.
(Widget, Widget?) backTool(
  BuildContext context, {
  String name = 'Back',
  bool close = false,
  VoidCallback? onTap,
}) => (
  RsTool(
    close ? Glyph.x : Glyph.chevronLeft,
    name: name,
    onTap: onTap ?? () => leave(context),
  ),
  null,
);

/// The title of a page and the line under it.
class RsHead extends StatelessWidget {
  const RsHead(this.title, {super.key, this.line});

  final String title;
  final String? line;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.s4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LargeTitle(title),
        if (line case final line?) ...[
          const SizedBox(height: Space.s8),
          RsText(line, tone: Tone.soft),
        ],
      ],
    ),
  );
}

/// A page whose content rests in the middle of the screen, with no bar.
class RsMoment extends StatelessWidget {
  const RsMoment({
    super.key,
    required this.title,
    this.line,
    this.children = const [],
  });

  final String title;
  final String? line;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(flex: 4),
          RsHead(title, line: line),
          ...children,
          const Spacer(flex: 6),
        ],
      ),
    ),
  );
}

/// A sentence that a screen reader says as soon as it appears.
class RsAlert extends StatelessWidget {
  const RsAlert(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, liveRegion: true, child: RsText(text));
}

import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';

/// A link inside a sentence. Unlike a tappable span, it can be reached with a
/// keyboard and shows the focus ring.
class RsInlineLink extends StatefulWidget {
  const RsInlineLink(
    this.text, {
    super.key,
    required this.onTap,
    this.role = TextRole.body,
  });

  final String text;
  final VoidCallback onTap;
  final TextRole role;

  /// To place it in a `Text.rich`.
  static InlineSpan span(
    String text, {
    required VoidCallback onTap,
    TextRole role = TextRole.body,
  }) => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: RsInlineLink(text, onTap: onTap, role: role),
  );

  /// The words that come after a link. A full stop there must not start the
  /// next line, which a word joiner prevents.
  static String after(String text) =>
      text.startsWith(RegExp('[.,;:?!)]')) ? '\u2060$text' : text;

  @override
  State<RsInlineLink> createState() => _RsInlineLinkState();
}

class _RsInlineLinkState extends State<RsInlineLink> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      link: true,
      container: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              border: _focused
                  ? Border.all(
                      color: look.palette.accent,
                      width: 3,
                      strokeAlign: BorderSide.strokeAlignOutside,
                    )
                  : null,
            ),
            child: RsText(
              widget.text,
              role: widget.role,
              tone: Tone.accent,
              underline: true,
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/icons.g.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'rs_icon.dart';
import 'rs_tap.dart';

const _round = 999.0;

/// A label that never wraps. If even one line is wider than the phone, it is
/// drawn a little smaller, so nothing leaves the screen.
class _Label extends StatelessWidget {
  const _Label(this.text, this.tone, {this.underline = false});

  final String text;
  final Tone tone;
  final bool underline;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: RsText(
      text,
      role: TextRole.button,
      tone: tone,
      wrap: false,
      underline: underline,
    ),
  );
}

/// The one filled button a screen may have.
class RsButton extends StatelessWidget {
  const RsButton(
    this.label, {
    super.key,
    required this.onTap,
    this.wide = false,
    this.off = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool wide;

  /// Pale, and does nothing, until something else on the screen is done.
  final bool off;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: off ? null : onTap,
    radius: _round,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: off
            ? Look.of(context).palette.surfaceTint
            : Look.of(context).palette.accent,
        shape: const StadiumBorder(),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: Space.s48,
          minWidth: wide ? double.infinity : Space.s48,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: _Label(label, off ? Tone.soft : Tone.onAccent),
          ),
        ),
      ),
    ),
  );
}

/// The large button that adds something: filled, with a plus and words.
class RsAddButton extends StatelessWidget {
  const RsAddButton(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback onTap;

  static double _height(BuildContext context) {
    final style = Look.of(context).style(TextRole.button);
    return math.max(60, style.fontSize! * style.height! + 2 * Space.s16);
  }

  /// What it covers at the foot of a page when it floats there, with the space
  /// around it.
  static double room(BuildContext context) => _height(context) + 2 * Space.s20;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    final dark = palette.ground.computeLuminance() < 0.5;
    return RsTap(
      onTap: onTap,
      radius: _round,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: palette.accent,
          shape: const StadiumBorder(),
          shadows: [
            BoxShadow(
              color: dark
                  ? palette.ground.withValues(alpha: 0.72)
                  : palette.accent.withValues(alpha: 0.28),
              offset: const Offset(0, 4),
              blurRadius: 16,
            ),
          ],
        ),
        child: SizedBox(
          height: _height(context),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 24, end: 28),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const RsIcon(Glyph.plus, tone: Tone.onAccent),
                const SizedBox(width: Space.s12),
                Flexible(child: _Label(label, Tone.onAccent)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Looks like the field it opens.
class RsSearchButton extends StatelessWidget {
  const RsSearchButton(this.label, {super.key, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    return RsTap(
      onTap: onTap,
      radius: _round,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: palette.surface,
          shape: StadiumBorder(
            side: BorderSide(color: palette.control, width: 1.5),
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 52,
            minWidth: double.infinity,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.s20,
              vertical: Space.s12,
            ),
            child: Row(
              children: [
                const RsIcon(Glyph.search, tone: Tone.soft),
                const SizedBox(width: Space.s12),
                Expanded(child: RsText(label, tone: Tone.soft)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A button that is only a word.
class RsWordButton extends StatelessWidget {
  const RsWordButton(
    this.label, {
    super.key,
    required this.onTap,
    this.tone = Tone.accent,
    this.underline = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Tone tone;
  final bool underline;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    ring: tone,
    align: underline ? Alignment.center : AlignmentDirectional.centerStart,
    child: _Label(label, tone, underline: underline),
  );
}

/// A small tool at the top of a screen. It has no word, so it has to be named.
class RsTool extends StatelessWidget {
  const RsTool(
    this.glyph, {
    super.key,
    required this.name,
    required this.onTap,
    this.tone = Tone.ink,
  });

  final Glyph glyph;
  final String name;

  /// [Tone.accent] for the screen's main tool.
  final Tone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    label: name,
    radius: _round,
    align: Alignment.center,
    child: RsIcon(glyph, tone: tone),
  );
}

import 'package:flutter/widgets.dart';

import 'emoji.dart';
import 'palette.dart';
import 'type.dart';

/// Spaces from the design system.
abstract final class Space {
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s32 = 32.0;
  static const s48 = 48.0;
}

/// Movement lasts 150 to 250 ms and eases out, or does not happen at all.
abstract final class Motion {
  static const _duration = Duration(milliseconds: 220);
  static const curve = Curves.easeOutCubic;

  static Duration of(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : _duration;
}

enum Tone { ink, soft, accent, onAccent, ground, danger }

/// The colours and type in use, for everything below it.
class Look extends InheritedWidget {
  Look({
    super.key,
    required this.palette,
    required this.font,
    required this.scaler,
    required super.child,
  });

  final Palette palette;
  final FontChoice font;
  final TextScaler scaler;
  final _styles = <TextRole, TextStyle>{};

  static Look of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Look>()!;

  TextStyle style(TextRole role, [Tone tone = Tone.ink]) => _styles
      .putIfAbsent(role, () => resolveType(font, role, scaler))
      .copyWith(color: colour(tone));

  Color colour(Tone tone) => switch (tone) {
    Tone.ink => palette.ink,
    Tone.soft => palette.inkSoft,
    Tone.accent => palette.accent,
    Tone.onAccent => palette.onAccent,
    Tone.ground => palette.ground,
    Tone.danger => palette.danger,
  };

  @override
  bool updateShouldNotify(Look old) =>
      old.palette != palette || old.font != font || old.scaler != scaler;
}

/// Text in one of the design system's roles. Never scaled a second time.
class RsText extends StatelessWidget {
  const RsText(
    this.text, {
    super.key,
    this.role = TextRole.body,
    this.tone = Tone.ink,
    this.wrap = true,
    this.underline = false,
    this.align,
    this.spoken,
  });

  final String text;
  final TextRole role;
  final Tone tone;
  final bool wrap;
  final bool underline;
  final TextAlign? align;

  /// What a screen reader says instead of [text].
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    var style = Look.of(context).style(role, tone);
    if (isOffered(text)) {
      style = style.copyWith(
        fontFamilyFallback: [...?style.fontFamilyFallback, ...emojiFonts(text)],
      );
    }
    if (underline) {
      style = style.copyWith(
        decoration: TextDecoration.underline,
        decorationColor: style.color,
      );
    }
    return Text(
      text,
      style: style,
      textAlign: align,
      softWrap: wrap,
      maxLines: wrap ? null : 1,
      semanticsLabel: spoken,
      textScaler: TextScaler.noScaling,
    );
  }
}

/// The screen's one large title.
class LargeTitle extends StatelessWidget {
  const LargeTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    headingLevel: 1,
    child: RsText(text, role: TextRole.largeTitle),
  );
}

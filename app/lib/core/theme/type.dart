import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

enum FontChoice { modern, rounded, classic, easy }

/// How each font is set. This is the only place that names a font.
class _Setting {
  const _Setting(
    this.family, {
    this.file,
    required this.large,
    required this.strong,
    required this.small,
    required this.trackLarge,
    required this.trackTitle,
    this.opticalMin,
    this.opticalMax,
  });

  final String family;

  /// Loaded when chosen. Null for the font that is always there.
  final String? file;
  final FontWeight large;
  final FontWeight strong;
  final FontWeight small;

  /// Letter spacing in em.
  final double trackLarge;
  final double trackTitle;

  /// The range of the optical size axis, when the font has one.
  final double? opticalMin;
  final double? opticalMax;
}

const _fallback = 'Inter';

const _settings = <FontChoice, _Setting>{
  FontChoice.modern: _Setting(
    'Inter',
    large: FontWeight.w700,
    strong: FontWeight.w600,
    small: FontWeight.w500,
    trackLarge: -0.022,
    trackTitle: -0.012,
    opticalMin: 14,
    opticalMax: 32,
  ),
  FontChoice.rounded: _Setting(
    'Nunito',
    file: 'Nunito.ttf',
    large: FontWeight.w800,
    strong: FontWeight.w700,
    small: FontWeight.w600,
    trackLarge: -0.012,
    trackTitle: 0,
  ),
  FontChoice.classic: _Setting(
    'Source Serif 4',
    file: 'SourceSerif4.ttf',
    large: FontWeight.w700,
    strong: FontWeight.w600,
    small: FontWeight.w500,
    trackLarge: -0.016,
    trackTitle: -0.004,
    opticalMin: 8,
    opticalMax: 60,
  ),
  FontChoice.easy: _Setting(
    'Atkinson Hyperlegible Next',
    file: 'AtkinsonHyperlegibleNext.ttf',
    large: FontWeight.w700,
    strong: FontWeight.w600,
    small: FontWeight.w500,
    trackLarge: -0.012,
    trackTitle: 0,
  ),
};

/// The family name, for the few system menus that style their own text.
String familyOf(FontChoice font) => _settings[font]!.family;

final _loads = <FontChoice, Future<void>>{};

/// Makes a font ready to draw. Await it before the first frame that uses the
/// font, or the text changes shape in front of the reader.
Future<void> loadFont(FontChoice font) {
  final setting = _settings[font]!;
  final file = setting.file;
  if (file == null) return Future.value();
  return _loads[font] ??=
      (FontLoader(setting.family)
            ..addFont(rootBundle.load('assets/fonts/$file')))
          .load()
          .onError<Object>((error, stack) {
            // Offline, perhaps. The next choice tries again.
            _loads.remove(font);
            Error.throwWithStackTrace(error, stack);
          });
}

/// What a piece of text is for. Sizes are at 100% text size.
enum TextRole {
  largeTitle(32, 38 / 32, cap: 48),
  title(20, 26 / 20),
  body(17, 24 / 17),

  /// The chosen option in a list or switch.
  chosen(17, 24 / 17),
  button(17, 22 / 17),
  small(15, 20 / 15),
  tab(12, 1.3, cap: 16),
  weekday(15, 1.5, cap: 20),
  day(17, 24 / 17, cap: 22),
  dayChosen(17, 24 / 17, cap: 22);

  const TextRole(this.size, this.height, {this.cap = double.infinity});

  final double size;

  /// Line height as a multiple of the size.
  final double height;

  /// Where this text stops growing.
  final double cap;
}

/// Turns a role into a finished style at the reader's text size. Draw the
/// result with [TextScaler.noScaling]: the size is already final, because
/// letter spacing and optical size have to follow it.
TextStyle resolveType(FontChoice font, TextRole role, TextScaler scaler) {
  final setting = _settings[font]!;
  final size = math.min(scaler.scale(role.size), role.cap);
  final weight = switch (role) {
    TextRole.largeTitle => setting.large,
    TextRole.title ||
    TextRole.button ||
    TextRole.chosen ||
    TextRole.dayChosen => setting.strong,
    TextRole.small || TextRole.tab || TextRole.weekday => setting.small,
    TextRole.body || TextRole.day => FontWeight.w400,
  };
  final track = switch (role) {
    TextRole.largeTitle => setting.trackLarge,
    TextRole.title => setting.trackTitle,
    _ => 0.0,
  };
  return TextStyle(
    inherit: false,
    fontFamily: setting.family,
    fontFamilyFallback: const [_fallback],
    fontSize: size,
    height: role.height,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: weight,
    letterSpacing: track * size,
    textBaseline: TextBaseline.alphabetic,
    fontVariations: setting.opticalMin == null
        ? null
        : [
            FontVariation(
              'opsz',
              size.clamp(setting.opticalMin!, setting.opticalMax!),
            ),
          ],
    fontFeatures: role == TextRole.day || role == TextRole.dayChosen
        ? const [FontFeature.tabularFigures()]
        : null,
  );
}

/// The files in assets/licences for the fonts above, by the font's name.
const fontLicences = {
  'Atkinson Hyperlegible Next': 'AtkinsonHyperlegibleNext-OFL',
  'Inter': 'Inter-OFL',
  'Noto Color Emoji': 'NotoColorEmoji-OFL',
  'Nunito': 'Nunito-OFL',
  'Source Serif 4': 'SourceSerif4-OFL',
};

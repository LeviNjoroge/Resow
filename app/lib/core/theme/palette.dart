import 'dart:ui';

enum ColourTheme { green, brown, blue, purple, pink }

/// The plain colour names of the design system. Widgets use only these.
class Palette {
  const Palette({
    required this.ground,
    required this.surface,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.control,
    required this.sprout,
    required this.surfaceTint,
    required this.accent,
    required this.onAccent,
    required this.danger,
  });

  /// The page behind everything.
  final Color ground;

  /// Sheets and the chosen side of a switch.
  final Color surface;
  final Color ink;
  final Color inkSoft;
  final Color line;

  /// Borders of fields and choices.
  final Color control;

  /// Artwork only, never text.
  final Color sprout;

  /// The track behind a switch, and nothing else.
  final Color surfaceTint;
  final Color accent;
  final Color onAccent;

  /// Only for the words "Hold to delete" and "Delete".
  final Color danger;
}

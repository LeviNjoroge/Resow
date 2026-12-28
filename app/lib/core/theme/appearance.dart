import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'palette.dart';
import 'type.dart';

enum AppearanceMode { system, light, dark }

/// The look until someone chooses. The web app is light. `web/index.html` has
/// to agree, because it paints the ground before the app starts.
const usualMode = kIsWeb ? AppearanceMode.light : AppearanceMode.system;

@immutable
class Appearance {
  const Appearance({
    this.mode = usualMode,
    this.colour = ColourTheme.green,
    this.font = FontChoice.modern,
  });

  final AppearanceMode mode;
  final ColourTheme colour;
  final FontChoice font;

  Appearance copyWith({
    AppearanceMode? mode,
    ColourTheme? colour,
    FontChoice? font,
  }) => Appearance(
    mode: mode ?? this.mode,
    colour: colour ?? this.colour,
    font: font ?? this.font,
  );

  @override
  bool operator ==(Object other) =>
      other is Appearance &&
      other.mode == mode &&
      other.colour == colour &&
      other.font == font;

  @override
  int get hashCode => Object.hash(mode, colour, font);
}

/// Where the choice is kept. Read synchronously, so the first frame already has
/// the right colours: load it before `runApp` and override
/// [appearanceStoreProvider].
abstract interface class AppearanceStore {
  Appearance get saved;
  void save(Appearance appearance);
}

class MemoryAppearanceStore implements AppearanceStore {
  MemoryAppearanceStore([this.saved = const Appearance()]);

  @override
  Appearance saved;

  @override
  void save(Appearance appearance) => saved = appearance;
}

final appearanceStoreProvider = Provider<AppearanceStore>(
  (ref) => MemoryAppearanceStore(),
);

final appearanceProvider = NotifierProvider<AppearanceNotifier, Appearance>(
  AppearanceNotifier.new,
);

class AppearanceNotifier extends Notifier<Appearance> {
  @override
  Appearance build() => ref.watch(appearanceStoreProvider).saved;

  void _set(Appearance next) {
    if (next == state) return;
    state = next;
    ref.read(appearanceStoreProvider).save(next);
  }

  void setMode(AppearanceMode mode) => _set(state.copyWith(mode: mode));
  void setColour(ColourTheme colour) => _set(state.copyWith(colour: colour));

  /// Completes once the text has changed. Throws, and changes nothing, when the
  /// font cannot be fetched.
  Future<void> setFont(FontChoice font) async {
    await loadFont(font);
    if (ref.mounted) _set(state.copyWith(font: font));
  }
}

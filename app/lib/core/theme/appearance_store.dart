import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import 'appearance.dart';
import 'palette.dart';
import 'type.dart';

const appearanceKeys = {'mode', 'colour', 'font'};

/// Keeps the reader's choices on this device, outside the records, so that the
/// first frame is right even before the records open.
class SavedAppearance implements AppearanceStore {
  SavedAppearance._(this._prefs, this.saved);

  /// A chosen font that does not load now, such as a first start without
  /// internet, waits for the next start.
  static Future<SavedAppearance> load(
    SharedPreferencesWithCache prefs, {
    AppearanceMode usual = usualMode,
  }) async {
    T read<T extends Enum>(List<T> values, String key, [T? otherwise]) =>
        values.asNameMap()[prefs.getString(key)] ?? otherwise ?? values.first;

    var font = read(FontChoice.values, 'font');
    try {
      await loadFont(font);
    } on Object {
      font = FontChoice.modern;
    }
    return SavedAppearance._(
      prefs,
      Appearance(
        mode: read(AppearanceMode.values, 'mode', usual),
        colour: read(ColourTheme.values, 'colour'),
        font: font,
      ),
    );
  }

  final SharedPreferencesWithCache _prefs;

  @override
  Appearance saved;

  @override
  void save(Appearance next) {
    // Only what changed, so that a font still waiting is not forgotten.
    if (next.mode != saved.mode) unawaited(_write('mode', next.mode));
    if (next.colour != saved.colour) unawaited(_write('colour', next.colour));
    if (next.font != saved.font) unawaited(_write('font', next.font));
    saved = next;
  }

  Future<void> _write(String key, Enum value) async {
    try {
      await _prefs.setString(key, value.name);
    } on Object {
      // The choice still holds until the app closes.
    }
  }
}

import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/theme/appearance.dart';
import 'package:resow/core/theme/appearance_store.dart';
import 'package:resow/core/theme/palettes.g.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Prefs extends Fake implements SharedPreferencesWithCache {
  final kept = <String, String>{};

  @override
  String? getString(String key) => kept[key];

  @override
  Future<void> setString(String key, String value) async => kept[key] = value;
}

void main() {
  Future<Appearance> look(_Prefs prefs, {required bool web}) async =>
      (await SavedAppearance.load(
        prefs,
        usual: web ? AppearanceMode.light : AppearanceMode.system,
      )).saved;

  test('the web app starts light, and the phone app like the phone', () async {
    expect((await look(_Prefs(), web: true)).mode, AppearanceMode.light);
    expect((await look(_Prefs(), web: false)).mode, AppearanceMode.system);
    expect(usualMode, AppearanceMode.system, reason: 'tests are no browser');
  });

  test('a saved choice wins', () async {
    final prefs = _Prefs();
    final store = await SavedAppearance.load(
      prefs,
      usual: AppearanceMode.light,
    );
    for (final mode in [
      AppearanceMode.system,
      AppearanceMode.dark,
      AppearanceMode.light,
    ]) {
      store.save(store.saved.copyWith(mode: mode));
      expect((await look(prefs, web: true)).mode, mode);
    }
  });

  test('web/index.html paints the same grounds as the app', () {
    final page = File('web/index.html').readAsStringSync();
    String hex(Color colour) =>
        '#${colour.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
    for (final MapEntry(key: colour, value: pair) in palettes.entries) {
      expect(
        page,
        contains(
          "${colour.name}: ['${hex(pair.light.ground)}', "
          "'${hex(pair.dark.ground)}'],",
        ),
      );
    }
  });
}

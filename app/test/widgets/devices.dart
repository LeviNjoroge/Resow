import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/data/drift_records.dart';
import 'package:resow/core/device/outside.dart';
import 'package:resow/core/device/picture.dart';
import 'package:resow/core/device/place_finder.dart';
import 'package:resow/core/device/voice_player.dart';
import 'package:resow/core/device/voice_recorder.dart';
import 'package:resow/core/widgets/rs_tap.dart';

/// Stand-ins for what only a real phone or browser has.
class FakeDevice implements VoiceRecorder, VoicePlayer {
  var allowed = false;
  var saysYes = true;
  var asked = 0;
  var recording = false;
  var failsToStart = false;
  Duration recorded = const Duration(seconds: 12);

  Uint8List? playing;
  void Function()? onDone;

  Uint8List? picture;
  final opened = <Uri>[];
  var opens = true;

  List<Override> get overrides => [
    voiceRecorderProvider.overrideWithValue(this),
    voicePlayerProvider.overrideWithValue(this),
    choosePictureProvider.overrideWithValue(() async {
      if (picture == null) throw const NotAPicture();
      return picture;
    }),
    openOutsideProvider.overrideWithValue((address) async {
      opened.add(address);
      return opens;
    }),
  ];

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> askToRecord() async {
    asked++;
    return allowed = saysYes;
  }

  @override
  Future<void> start() async {
    if (failsToStart) throw StateError('No microphone');
    recording = true;
  }

  @override
  Future<void> play(
    Uint8List bytes, {
    required String ending,
    required void Function() onDone,
  }) async {
    playing = bytes;
    this.onDone = onDone;
  }

  /// For both the recorder and the player.
  @override
  Future<Recording?> stop() async {
    playing = null;
    if (!recording) return null;
    recording = false;
    return Recording(
      Uint8List.fromList([1, 2, 3]),
      length: recorded,
      ending: 'aac',
    );
  }

  @override
  Future<void> dispose() async {}
}

/// Where the reader is. Without a [place] it cannot be found.
class FakeFinder implements PlaceFinder {
  FakeFinder({this.yes = false, this.answer = true, this.place});

  bool yes;
  bool answer;
  Place? place;

  /// Neither finds nor fails.
  var silent = false;
  var asked = 0;
  var following = 0;
  var started = 0;
  StreamController<Place>? _places;

  void say(Place place) => _places!.add(place);

  @override
  Future<bool> allowed() async => yes;

  @override
  Future<bool> ask() async {
    asked++;
    return yes = answer;
  }

  @override
  Stream<Place> follow() {
    late final StreamController<Place> places;
    places = _places = StreamController(
      onListen: () {
        following++;
        started++;
        if (place case final place?) {
          places.add(place);
        } else if (!silent) {
          places.addError(StateError('no place'));
        }
      },
      onCancel: () => following--,
    );
    return places.stream;
  }
}

/// Something to tap, found by what a screen reader calls it.
Finder named(String label) =>
    find.byWidgetPredicate((w) => w is RsTap && w.label == label);

extension Taps on WidgetTester {
  Future<void> tapText(String text) => _tap(find.text(text).last);

  Future<void> tapNamed(String label) => _tap(named(label));

  Future<void> _tap(Finder finder) async {
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await pumpAndSettle();
  }

  /// Types into the field below [label].
  Future<void> write(String label, String words) async {
    await enterText(field(label), words);
    await pumpAndSettle();
  }

  /// Presses "Hold to delete" for as long as it asks.
  Future<void> holdToDelete() async {
    await ensureVisible(find.text('Hold to delete'));
    await pumpAndSettle();
    final finger = await startGesture(getCenter(find.text('Hold to delete')));
    await pump(const Duration(seconds: 1));
    await pump(const Duration(seconds: 2));
    await finger.up();
    await pumpAndSettle();
  }
}

Finder field(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == 'RsNoteField' && _label(w) == label,
  ),
  matching: find.byType(EditableText),
);

String _label(Widget field) => (field as dynamic).label as String;

/// The id of the first person whose name starts with [name].
Future<String> idOf(DriftRecords records, String name) async =>
    (await records.watchPeople().first)
        .firstWhere((p) => p.name.startsWith(name))
        .id;

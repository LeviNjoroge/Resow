import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

import 'files_native.dart' if (dart.library.js_interop) 'files_web.dart';

/// A finished recording, held in memory. It never touches the disk unlocked.
class Recording {
  const Recording(this.bytes, {required this.length, required this.ending});

  final Uint8List bytes;
  final Duration length;

  /// A file ending that says what kind of sound this is, such as `aac`.
  final String ending;
}

/// The microphone. Tests use a stand-in.
abstract interface class VoiceRecorder {
  /// Whether recording may start without asking.
  Future<bool> isAllowed();

  /// Asks for the microphone. Call only after saying what it is for.
  Future<bool> askToRecord();

  Future<void> start();

  /// Null when nothing was recorded.
  Future<Recording?> stop();

  Future<void> dispose();
}

final voiceRecorderProvider = Provider.autoDispose<VoiceRecorder>((ref) {
  final recorder = _DeviceRecorder();
  ref.onDispose(recorder.dispose);
  return recorder;
});

class _DeviceRecorder implements VoiceRecorder {
  AudioRecorder? _made;
  AudioRecorder get _recorder => _made ??= AudioRecorder();

  final _watch = Stopwatch();
  final _heard = BytesBuilder(copy: false);
  Future<void>? _streamed;
  var _allowed = false;

  @override
  Future<bool> isAllowed() async =>
      _allowed = _allowed || await _recorder.hasPermission(request: false);

  @override
  Future<bool> askToRecord() async =>
      _allowed = await _recorder.hasPermission();

  /// One channel, and enough detail for a voice: five minutes is about 2 MB.
  static const _voice = RecordConfig(numChannels: 1, bitRate: 48000);

  @override
  Future<void> start() async {
    _heard.clear();
    if (kIsWeb) {
      await _recorder.start(
        _voice.copyWith(encoder: await _browserEncoder()),
        path: '',
      );
    } else {
      // Streamed into memory, because a file would lie there unlocked.
      final done = Completer<void>();
      _streamed = done.future;
      (await _recorder.startStream(_voice))
          .listen(_heard.add, onError: (Object _) {}, onDone: done.complete);
    }
    _watch
      ..reset()
      ..start();
  }

  Future<AudioEncoder> _browserEncoder() async {
    for (final encoder in [AudioEncoder.aacLc, AudioEncoder.opus]) {
      if (await _recorder.isEncoderSupported(encoder)) return encoder;
    }
    return AudioEncoder.wav;
  }

  @override
  Future<Recording?> stop() async {
    _watch.stop();
    final address = await _recorder.stop();
    final Uint8List bytes;
    final String ending;
    if (kIsWeb) {
      if (address == null) return null;
      (bytes, ending) = await takeRecording(address);
    } else {
      await _streamed?.timeout(const Duration(seconds: 2), onTimeout: () {});
      (bytes, ending) = (_heard.takeBytes(), 'aac');
    }
    if (bytes.isEmpty) return null;
    return Recording(bytes, length: _watch.elapsed, ending: ending);
  }

  @override
  Future<void> dispose() async => _made?.dispose();
}

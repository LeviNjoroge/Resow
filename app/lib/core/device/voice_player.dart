import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Plays one voice note at a time, straight from memory.
abstract interface class VoicePlayer {
  /// Completes when it starts. [onDone] is called when it reaches the end.
  Future<void> play(
    Uint8List bytes, {
    required String ending,
    required void Function() onDone,
  });

  Future<void> stop();

  Future<void> dispose();
}

final voicePlayerProvider = Provider.autoDispose<VoicePlayer>((ref) {
  final player = _DevicePlayer();
  ref.onDispose(player.dispose);
  return player;
});

class _DevicePlayer implements VoicePlayer {
  AudioPlayer? _player;
  StreamSubscription<void>? _done;

  @override
  Future<void> play(
    Uint8List bytes, {
    required String ending,
    required void Function() onDone,
  }) async {
    await stop();
    final player = _player ??= AudioPlayer();
    _done = player.onPlayerComplete.listen((_) => onDone());
    await player.play(
      BytesSource(
        bytes,
        mimeType: switch (ending) {
          'm4a' => 'audio/mp4',
          'wav' => 'audio/wav',
          'webm' => 'audio/webm',
          'ogg' => 'audio/ogg',
          _ => 'audio/aac',
        },
      ),
    );
  }

  @override
  Future<void> stop() async {
    await _done?.cancel();
    _done = null;
    await _player?.stop();
  }

  @override
  Future<void> dispose() async {
    await _done?.cancel();
    await _player?.dispose();
  }
}

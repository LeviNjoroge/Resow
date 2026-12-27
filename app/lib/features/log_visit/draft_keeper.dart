import 'dart:async';

import '../../core/data/models.dart';

/// Writes drafts one at a time, newest last, while someone types.
class DraftKeeper {
  DraftKeeper(this._write);

  final Future<void> Function(VisitDraft draft) _write;

  /// Typing is saved at least this often, not only when it stops.
  static const _every = Duration(milliseconds: 300);

  VisitDraft? _waiting;
  Future<bool>? _writing;
  Timer? _timer;
  var _paused = false;

  void change(VisitDraft draft) {
    _waiting = draft;
    if (!_paused) _timer ??= Timer(_every, flush);
  }

  /// Writes what is waiting. False when it could not be stored; it is then
  /// kept, and tried again with the next change.
  Future<bool> flush() {
    _timer?.cancel();
    _timer = null;
    return _writing ??= _drain().whenComplete(() => _writing = null);
  }

  Future<bool> _drain() async {
    while (_waiting != null && !_paused) {
      final draft = _waiting!;
      _waiting = null;
      try {
        await _write(draft);
      } on Object {
        _waiting ??= draft;
        return false;
      }
    }
    return true;
  }

  /// Stops writing while the visit itself is saved, so an old draft can never
  /// come back after the visit has cleared it.
  Future<void> pause() async {
    _paused = true;
    _timer?.cancel();
    _timer = null;
    await _writing;
  }

  void resume() {
    _paused = false;
    if (_waiting != null) _timer ??= Timer(_every, flush);
  }
}

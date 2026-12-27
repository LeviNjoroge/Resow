import 'dart:async';

import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import 'rs_buttons.dart';

/// A word that has to be held for a moment, so a slip cannot start it. What it
/// opens still asks first. A screen reader or keyboard activates it as usual.
class RsHoldButton extends StatefulWidget {
  const RsHoldButton(this.label, {super.key, required this.onHeld});

  final String label;
  final VoidCallback onHeld;

  @override
  State<RsHoldButton> createState() => _RsHoldButtonState();
}

class _RsHoldButtonState extends State<RsHoldButton> {
  Timer? _timer;
  var _touching = false;

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) {
      _touching = true;
      _timer = Timer(const Duration(milliseconds: 600), widget.onHeld);
    },
    onPointerUp: (_) {
      _stop();
      // The tap below arrives after this, in the same moment.
      Future(() => _touching = false);
    },
    onPointerCancel: (_) {
      _stop();
      _touching = false;
    },
    child: RsWordButton(
      widget.label,
      tone: Tone.danger,
      onTap: () {
        if (!_touching) widget.onHeld();
      },
    ),
  );
}

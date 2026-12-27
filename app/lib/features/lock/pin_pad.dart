import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_tap.dart';
import '../counting.dart';
import 'app_lock.dart';

const pinLength = 4;

/// Four numbers, entered with large keys or a keyboard.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onPin,
    this.problem,
    this.busy = false,
    this.below,
  });

  final String title;

  /// Called with the whole PIN. The dots are empty again by then.
  final ValueChanged<String> onPin;
  final String? problem;
  final bool busy;
  final Widget? below;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  var _pin = '';

  void _add(int digit) {
    if (widget.busy) return;
    final pin = '$_pin$digit';
    if (pin.length < pinLength) {
      setState(() => _pin = pin);
      return;
    }
    setState(() => _pin = '');
    widget.onPin(pin);
  }

  void _clear() => setState(() => _pin = '');

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _clear();
      return KeyEventResult.handled;
    }
    final digit = int.tryParse(event.character ?? '');
    if (digit == null) return KeyEventResult.ignored;
    _add(digit);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    // The words above and below can be tall, so they scroll. The keys do not
    // grow with the text: they are already large.
    return Focus(
      autofocus: true,
      onKeyEvent: _key,
      child: Column(
        children: [
          Semantics(
            header: true,
            headingLevel: 1,
            child: RsText(
              widget.title,
              role: TextRole.largeTitle,
              align: TextAlign.center,
            ),
          ),
          const SizedBox(height: Space.s32),
          _Dots(filled: widget.busy ? pinLength : _pin.length),
          const SizedBox(height: Space.s20),
          Semantics(
            container: true,
            liveRegion: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: widget.problem == null
                  ? null
                  : RsText(widget.problem!, align: TextAlign.center),
            ),
          ),
          const SizedBox(height: Space.s12),
          for (final row in const [
            [1, 2, 3],
            [4, 5, 6],
            [7, 8, 9],
          ])
            _row([for (final n in row) _Key(n, onTap: () => _add(n))]),
          _row([
            const SizedBox(),
            _Key(0, onTap: () => _add(0)),
            RsWordButton('Clear', onTap: _clear),
          ]),
          ?widget.below,
        ],
      ),
    );
  }

  Widget _row(List<Widget> keys) => Padding(
    padding: const EdgeInsets.only(bottom: Space.s16),
    child: SizedBox(
      width: 300,
      child: Row(
        children: [for (final key in keys) Expanded(child: Center(child: key))],
      ),
    ),
  );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.filled});

  final int filled;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    return Semantics(
      image: true,
      label: '$filled of $pinLength numbers entered',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Space.s16,
        children: [
          for (var i = 0; i < pinLength; i++)
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < filled ? palette.accent : null,
                border: Border.all(
                  color: i < filled ? palette.accent : palette.control,
                  width: 1.5,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(this.digit, {required this.onTap});

  final int digit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    radius: 999,
    minWidth: 72,
    minHeight: 72,
    align: Alignment.center,
    label: '$digit',
    child: Text(
      '$digit',
      textScaler: TextScaler.noScaling,
      style: Look.of(context)
          .style(TextRole.day)
          .copyWith(fontSize: 28, height: 1),
    ),
  );
}

/// Asks for the PIN in use, and counts and slows wrong tries.
class PinCheck extends ConsumerStatefulWidget {
  const PinCheck({super.key, required this.onRight, this.below});

  final VoidCallback onRight;
  final Widget? below;

  @override
  ConsumerState<PinCheck> createState() => _PinCheckState();
}

class _PinCheckState extends ConsumerState<PinCheck> {
  var _busy = false;
  String? _problem;
  Timer? _second;

  @override
  void initState() {
    super.initState();
    _wait();
  }

  @override
  void dispose() {
    _second?.cancel();
    super.dispose();
  }

  /// Counts down in words. They change only once a minute until the last one,
  /// so a screen reader is not talking all the time.
  void _wait() {
    _second?.cancel();
    final left = ref.read(appLockProvider.notifier).waitLeft();
    if (left <= Duration.zero) return;
    final minutes = (left.inSeconds / 60).ceil();
    _problem =
        'Too many tries. Try again in '
        '${left.inSeconds < 60 ? 'less than a minute' : count(minutes, 'minute')}.';
    _second = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _problem = null;
        _wait();
      });
    });
  }

  Future<void> _try(String pin) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    final answer = await ref.read(appLockProvider.notifier).tryPin(pin);
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (answer) {
        case PinAnswer.right:
          break;
        case PinAnswer.wrong:
          _problem = 'That is not the PIN. Try again.';
        case PinAnswer.wait:
          _wait();
        case PinAnswer.failed:
          _problem = 'The PIN could not be checked. Try again.';
      }
    });
    if (answer == PinAnswer.right) widget.onRight();
  }

  @override
  Widget build(BuildContext context) => PinPad(
    title: 'Enter your PIN',
    busy: _busy,
    problem: _problem,
    onPin: _try,
    below: widget.below,
  );
}

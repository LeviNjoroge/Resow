import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/voice_recorder.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_column.dart';
import '../../core/widgets/rs_toast.dart';
import '../people/person_words.dart';

/// Whether a tap may start a recording, for people who cannot hold a button.
/// Off, because the privacy policy and the microphone question say that Resow
/// records only while the button is held. Change those words first.
final tapToRecordProvider = Provider((_) => false);

/// The microphone. Hold it to record and let go to stop. With
/// [tapToRecordProvider], a tap offers buttons to start and stop.
class VoiceButton extends ConsumerStatefulWidget {
  const VoiceButton({super.key, required this.onRecorded});

  final ValueChanged<Recording> onRecorded;

  @override
  ConsumerState<VoiceButton> createState() => VoiceButtonState();
}

enum _Phase { still, starting, recording, stopping }

class VoiceButtonState extends ConsumerState<VoiceButton> {
  static const _longest = Duration(minutes: 5);

  late final VoiceRecorder _recorder = ref.read(voiceRecorderProvider);
  late final AppLifecycleListener _lifecycle;
  final _seconds = ValueNotifier(0);
  Timer? _press;
  Timer? _clock;
  OverlayEntry? _panel;
  var _phase = _Phase.still;

  /// From the moment a press counts as holding until its finger has gone.
  var _held = false;

  /// Let go before the microphone was ready.
  var _letGo = false;
  Future<void>? _finishing;

  @override
  void initState() {
    super.initState();
    // Nothing is recorded once the app is not in front.
    _lifecycle = AppLifecycleListener(onInactive: finish);
  }

  @override
  void dispose() {
    _press?.cancel();
    _clock?.cancel();
    _panel?.remove();
    _panel = null;
    _lifecycle.dispose();
    _seconds.dispose();
    super.dispose();
  }

  void _say(String words) => ref
      .read(toastProvider.notifier)
      .show(Toast(words, place: ToastPlace.page));

  void _down(PointerDownEvent _) {
    _letGo = false;
    _press?.cancel();
    _press = Timer(const Duration(milliseconds: 250), () {
      _held = true;
      _hold();
    });
  }

  void _up(PointerEvent _) {
    _press?.cancel();
    _letGo = true;
    if (_held && _phase == _Phase.recording) finish();
    // The tap arrives after this, in the same moment.
    Future(() => _held = false);
  }

  Future<bool> _isAllowed() async {
    try {
      return await _recorder.isAllowed();
    } catch (_) {
      return false;
    }
  }

  Future<void> _hold() async {
    if (_phase != _Phase.still) return;
    if (!await _isAllowed()) {
      if (mounted && await _explain()) _say('Hold the microphone to record.');
      return;
    }
    if (mounted && !_letGo) await _start(holding: true);
  }

  Future<void> _tap() async {
    if (_held || _phase != _Phase.still) return;
    if (!await _isAllowed() && (!mounted || !await _explain())) {
      return;
    }
    if (!mounted) return;
    if (!ref.read(tapToRecordProvider)) {
      _say('Hold the microphone to record.');
      return;
    }
    final start = await askFirst(
      context,
      title: 'Record a voice note',
      body:
          'Hold the microphone while you speak. Or start here, and stop when '
          'you are done.',
      yes: 'Start recording',
      no: 'Not now',
    );
    if (start && mounted) await _start(holding: false);
  }

  /// Says what the microphone is for, then asks for it.
  Future<bool> _explain() async {
    final go = await askFirst(
      context,
      title: 'Record a voice note',
      body:
          'Resow records only while you hold the button. Recordings stay on '
          'this phone.',
      yes: 'Continue',
      no: 'Not now',
    );
    if (!go || !mounted) return false;
    var allowed = false;
    try {
      allowed = await _recorder.askToRecord();
    } catch (_) {}
    if (!mounted) return false;
    if (!allowed) {
      _say('The microphone is off for Resow. You can allow it in settings.');
    }
    return allowed;
  }

  Future<void> _start({required bool holding}) async {
    _phase = _Phase.starting;
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      await _recorder.start();
    } catch (_) {
      _phase = _Phase.still;
      if (mounted) _say('The microphone did not start. Try again.');
      return;
    }
    _phase = _Phase.recording;
    if (!mounted) return unawaited(_recorder.stop());
    _seconds.value = 0;
    _clock = Timer.periodic(const Duration(seconds: 1), (clock) {
      _seconds.value = clock.tick;
      if (clock.tick >= _longest.inSeconds) {
        _say('A voice note can last five minutes. This one is kept.');
        finish();
      }
    });
    _panel = OverlayEntry(
      builder: (_) => _Panel(
        seconds: _seconds,
        holding: holding,
        onStop: finish,
        onDrop: () => finish(keep: false),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_panel!);
    if (holding && _letGo) await finish();
  }

  /// Stops, if it is recording, and hands the recording over.
  Future<void> finish({bool keep = true}) =>
      _finishing ??= _finish(keep).whenComplete(() {
        _finishing = null;
      });

  Future<void> _finish(bool keep) async {
    if (_phase != _Phase.recording) return;
    _phase = _Phase.stopping;
    _clock?.cancel();
    _panel?.remove();
    _panel = null;
    Recording? recording;
    try {
      recording = await _recorder.stop();
    } catch (_) {
      if (mounted) _say('This recording could not be kept. Try again.');
      return;
    } finally {
      _phase = _Phase.still;
    }
    if (!mounted || !keep) return;
    if (recording == null || recording.length < const Duration(seconds: 1)) {
      _say('Hold the microphone while you speak.');
      return;
    }
    widget.onRecorded(recording);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(voiceRecorderProvider); // Keeps it alive with this page.
    return Listener(
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: RsTool(
        Glyph.mic,
        name: 'Hold to record a voice note',
        onTap: _tap,
      ),
    );
  }
}

/// Looks like a sheet. It is not a route, because opening one would end the
/// touch that is holding the button.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.seconds,
    required this.holding,
    required this.onStop,
    required this.onDrop,
  });

  final ValueListenable<int> seconds;
  final bool holding;
  final VoidCallback onStop;
  final VoidCallback onDrop;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    final dark = palette.ground.computeLuminance() < 0.5;
    return BlockSemantics(
      child: ColoredBox(
        color: dark
            ? const Color(0x9E000000)
            : palette.ink.withValues(alpha: 0.38),
        child: RsColumn(
          alignment: Alignment.bottomCenter,
          child: ColoredBox(
            color: palette.surface,
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.s20,
                    Space.s20,
                    Space.s20,
                    Space.s32,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: ValueListenableBuilder(
                          valueListenable: seconds,
                          // Spoken once, not every second.
                          builder: (_, seconds, _) => RsText(
                            'Recording, ${length(seconds)}',
                            spoken: 'Recording',
                            role: TextRole.title,
                          ),
                        ),
                      ),
                      if (holding) ...[
                        const SizedBox(height: Space.s8),
                        const RsText('Let go to save.', tone: Tone.soft),
                      ] else ...[
                        const SizedBox(height: Space.s20),
                        RsButton('Stop and keep', onTap: onStop),
                        const SizedBox(height: Space.s4),
                        RsWordButton('Do not keep', onTap: onDrop),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

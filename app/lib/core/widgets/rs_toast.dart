import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/look.dart';
import 'rs_buttons.dart';

/// Which screen a message belongs to, so it never shows on two at once.
enum ToastPlace { tabs, page }

@immutable
class Toast {
  const Toast(
    this.text, {
    this.place = ToastPlace.tabs,
    this.action = 'Undo',
    this.onUndo,
  });

  final String text;
  final ToastPlace place;

  /// The word that does [onUndo].
  final String action;
  final VoidCallback? onUndo;
}

final toastProvider = NotifierProvider<ToastNotifier, Toast?>(
  ToastNotifier.new,
);

class ToastNotifier extends Notifier<Toast?> {
  Timer? _timer;

  @override
  Toast? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(Toast toast) {
    _timer?.cancel();
    state = toast;
    // Undo stays longer, because someone has to read it, decide and reach it.
    _timer = Timer(Duration(seconds: toast.onUndo == null ? 4 : 10), hide);
  }

  void hide() {
    _timer?.cancel();
    state = null;
  }
}

/// Shows the current message for one place.
class ToastHost extends ConsumerWidget {
  const ToastHost(this.place, {super.key});

  final ToastPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toast = ref.watch(
      toastProvider.select((t) => t?.place == place ? t : null),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: AnimatedSwitcher(
        duration: Motion.of(context),
        switchInCurve: Motion.curve,
        switchOutCurve: Motion.curve,
        child: toast == null
            ? const SizedBox(width: double.infinity)
            : RsToast(key: ObjectKey(toast), toast),
      ),
    );
  }
}

class RsToast extends ConsumerWidget {
  const RsToast(this.toast, {super.key});

  final Toast toast;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DecoratedBox(
    decoration: BoxDecoration(
      color: Look.of(context).palette.ink,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
    ),
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: 52,
        minWidth: double.infinity,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.s20, vertical: 2),
        child: Align(
          heightFactor: 1,
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Space.s16,
              children: [
                RsText(toast.text, tone: Tone.ground),
                if (toast.onUndo != null)
                  RsWordButton(
                    toast.action,
                    tone: Tone.ground,
                    underline: true,
                    onTap: () {
                      ref.read(toastProvider.notifier).hide();
                      toast.onUndo!();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

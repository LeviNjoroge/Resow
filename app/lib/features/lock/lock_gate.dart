import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../web_app/web_host.dart';
import 'app_lock.dart';
import 'lock_record.dart';
import 'pin_pad.dart';

/// Covers the whole app while it is locked. What is underneath stays as it was,
/// out of sight and out of reach, so nothing half written is lost.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
  AppLock get _lock => ref.read(appLockProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Before the router's own observer, so that Back cannot reach the pages.
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _lock.left();
      // On the way back this comes first, before anything is drawn.
      case AppLifecycleState.inactive || AppLifecycleState.resumed:
        _lock.returned();
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  Future<bool> didPopRoute() async => ref.read(appLockProvider).locked;

  @override
  Widget build(BuildContext context) {
    final locked = ref.watch(appLockProvider.select((s) => s.locked));
    if (locked) FocusManager.instance.primaryFocus?.unfocus();
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: locked,
          child: ExcludeFocus(
            excluding: locked,
            child: TickerMode(enabled: !locked, child: widget.child),
          ),
        ),
        if (locked) const _LockScreen(),
      ],
    );
  }
}

/// Above the app's own navigator, so it brings one for its sheet.
class _LockScreen extends StatelessWidget {
  const _LockScreen();

  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateRoute: (_) =>
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => const _Unlock()),
  );
}

class _Unlock extends ConsumerStatefulWidget {
  const _Unlock();

  @override
  ConsumerState<_Unlock> createState() => _UnlockState();
}

class _UnlockState extends ConsumerState<_Unlock> {
  @override
  void initState() {
    super.initState();
    if (ref.read(appLockProvider).kind == LockKind.fingerprint) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fingerprint());
    }
  }

  void _fingerprint() {
    if (!mounted) return;
    unawaited(ref.read(appLockProvider.notifier).tryFingerprint());
  }

  Future<void> _forgotten() => askFirst(
    context,
    title: 'Forgotten PIN',
    body: ref.read(webHostProvider).isWeb
        ? 'Nobody can reset it, not even us. Clear the data your browser keeps '
              'for Resow, which deletes your records here. Then only a backup '
              'can bring them back.'
        : 'Nobody can reset it, not even us. Remove Resow and install it '
              'again, which deletes the records on this phone. Then only a '
              'backup can bring them back.',
    yes: 'Close',
    no: null,
  );

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    if (lock.unreadable) {
      return RsPage(
        slivers: [
          RsMoment(
            title: 'Resow is locked',
            line:
                'Your phone did not answer when Resow asked for the lock. '
                'Nothing was deleted.',
            children: [
              const SizedBox(height: Space.s32),
              RsButton(
                'Try again',
                onTap: ref.read(appLockProvider.notifier).readAgain,
              ),
            ],
          ),
        ],
      );
    }
    return RsPage(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.s20),
            child: Column(
              children: [
                const Spacer(flex: 5),
                PinCheck(
                  onRight: () {},
                  below: Column(
                    children: [
                      if (lock.kind == LockKind.fingerprint)
                        RsWordButton('Use fingerprint', onTap: _fingerprint),
                      if ((lock.record?.wrong ?? 0) >= 5)
                        RsWordButton('Forgotten PIN', onTap: _forgotten),
                    ],
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ],
      bottomEdge: 0,
    );
  }
}

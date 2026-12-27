import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/routing/transitions.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_sheet.dart';
import '../../core/widgets/rs_switch.dart';
import '../../core/widgets/rs_toast.dart';
import '../web_app/web_host.dart';
import 'app_lock.dart';
import 'lock_device.dart';
import 'lock_record.dart';
import 'pin_pad.dart';

const _afters = [
  (Duration.zero, 'Straight away'),
  (Duration(minutes: 1), '1\u00A0minute'),
  (Duration(minutes: 5), '5\u00A0minutes'),
  (Duration(minutes: 15), '15\u00A0minutes'),
];

final _hasFingerprintProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(fingerprintProvider).available(),
);

class AppLockPage extends ConsumerWidget {
  const AppLockPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lock = ref.watch(appLockProvider);
    final web = ref.watch(webHostProvider).isWeb;
    final kinds = [
      LockKind.off,
      LockKind.pin,
      if (!web &&
          (lock.kind == LockKind.fingerprint ||
              (ref.watch(_hasFingerprintProvider).value ?? false)))
        LockKind.fingerprint,
    ];
    return RsPage(
      tools: backTool(context, name: 'Back to More'),
      toast: const ToastHost(ToastPlace.page),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const RsHead('App lock'),
              const SizedBox(height: 24),
              RsSwitch(
                name: 'Lock with',
                options: [for (final kind in kinds) kind.words],
                chosen: kinds.indexOf(lock.kind),
                onChosen: (i) => _choose(context, ref, kinds[i]),
              ),
              if (lock.record case final record?) ...[
                const SizedBox(height: Space.s20),
                RsSettingRow(
                  label: 'Change PIN',
                  value: '',
                  onTap: () => _change(context, ref),
                ),
                RsSettingRow(
                  label: 'Lock after',
                  value: _afters.firstWhere((a) => a.$1 == record.after).$2,
                  onTap: () => _chooseAfter(context, ref, record.after),
                ),
              ],
              const SizedBox(height: Space.s16),
              const RsText(
                'If you forget the PIN, only a backup can bring your records '
                'back.',
                tone: Tone.soft,
              ),
              if (web) ...[
                const SizedBox(height: Space.s12),
                const RsText(
                  'In a browser, the lock only hides the screen. Someone who '
                  'can use this device may still be able to read your records, '
                  'so keep it locked too.',
                  tone: Tone.soft,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Anything that weakens the lock asks for the PIN first.
  Future<bool> _isOwner(BuildContext context) async =>
      await Navigator.of(context).push(
        risingRoute<bool>(
          context,
          (context) => _PinPage(
            child: PinCheck(onRight: () => Navigator.of(context).pop(true)),
          ),
        ),
      ) ??
      false;

  Future<String?> _newPin(BuildContext context) =>
      Navigator.of(context)
          .push(risingRoute<String>(context, (context) => const _NewPin()));

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    LockKind kind,
  ) async {
    final lock = ref.read(appLockProvider.notifier);
    final now = ref.read(appLockProvider).kind;
    if (kind == now) return;
    if (kind == LockKind.off) {
      if (await _isOwner(context) && context.mounted) {
        await _keep(ref, lock.turnOff);
      }
      return;
    }
    if (kind == LockKind.fingerprint &&
        !await ref.read(fingerprintProvider).check()) {
      ref
          .read(toastProvider.notifier)
          .show(
            const Toast(
              'The fingerprint was not checked. Nothing has changed.',
              place: ToastPlace.page,
            ),
          );
      return;
    }
    if (!context.mounted) return;
    if (now != LockKind.off) {
      await _keep(ref, () => lock.setKind(kind));
      return;
    }
    final pin = await _newPin(context);
    if (pin != null) await _keep(ref, () => lock.setPin(pin, kind));
  }

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    if (!await _isOwner(context) || !context.mounted) return;
    final pin = await _newPin(context);
    if (pin == null) return;
    final lock = ref.read(appLockProvider);
    await _keep(
      ref,
      () => ref.read(appLockProvider.notifier).setPin(pin, lock.kind),
    );
  }

  Future<void> _chooseAfter(
    BuildContext context,
    WidgetRef ref,
    Duration chosen,
  ) async {
    final after = await showRsSheet<Duration>(
      context,
      title: 'Lock after',
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
        children: [
          for (final (after, words) in _afters)
            RsChoiceRow(
              label: words,
              chosen: after == chosen,
              onTap: () => Navigator.of(context).pop(after),
            ),
        ],
      ),
    );
    if (after == null || after == chosen) return;
    await _keep(ref, () => ref.read(appLockProvider.notifier).setAfter(after));
  }

  Future<void> _keep(WidgetRef ref, Future<void> Function() change) async {
    final toasts = ref.read(toastProvider.notifier);
    try {
      await change();
    } on Object {
      toasts.show(
        const Toast(
          'The lock was not saved. Nothing has changed.',
          place: ToastPlace.page,
        ),
      );
    }
  }
}

class _PinPage extends StatelessWidget {
  const _PinPage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => RsPage(
    tools: backTool(
      context,
      name: 'Close',
      close: true,
      onTap: () => Navigator.of(context).pop(),
    ),
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.only(top: Space.s48),
        sliver: SliverToBoxAdapter(child: child),
      ),
    ],
  );
}

class _NewPin extends StatefulWidget {
  const _NewPin();

  @override
  State<_NewPin> createState() => _NewPinState();
}

class _NewPinState extends State<_NewPin> {
  String? _first;
  String? _problem;

  void _enter(String pin) {
    if (_first == null) {
      setState(() {
        _first = pin;
        _problem = null;
      });
    } else if (_first == pin) {
      Navigator.of(context).pop(pin);
    } else {
      setState(() {
        _first = null;
        _problem = 'The two PINs were different. Choose one again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => _PinPage(
    child: PinPad(
      title: _first == null ? 'Choose a PIN' : 'Type it again',
      problem: _problem,
      onPin: _enter,
    ),
  );
}

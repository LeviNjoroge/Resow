import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/safety.dart';
import '../../core/routing/routes.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_toast.dart';
import '../lock/app_lock.dart';
import '../lock/lock_record.dart';
import '../more/more_page.dart';
import '../records.dart';
import '../web_app/web_host.dart';

/// Off in tests and previews, so that no sheet opens by itself there.
final nudgesOnProvider = Provider<bool>((ref) => false);

enum Nudge { lock, backup }

/// What to suggest now, if anything. A browser forgets more easily than a
/// phone, so there it starts with the first person and comes back sooner.
Nudge? dueNudge(
  SafetyView safety, {
  required bool web,
  required bool locked,
  required DateTime now,
}) {
  final last = [
    ?safety.lastBackup,
    ?safety.askedBackup,
  ].fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
  if (safety.people >= (web ? 1 : 5) &&
      (last == null || now.difference(last).inDays >= (web ? 14 : 30))) {
    return Nudge.backup;
  }
  if (!locked && !safety.askedLock && safety.people >= 5) return Nudge.lock;
  return null;
}

/// Around the five tabs: suggests a backup or a lock, one at most each time
/// Resow is opened, and says when a new version of the web app is ready.
class Nudges extends ConsumerStatefulWidget {
  const Nudges({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<Nudges> createState() => _NudgesState();
}

class _NudgesState extends ConsumerState<Nudges> {
  late final WebHost _host = ref.read(webHostProvider);
  var _asked = false;
  var _saidUpdate = false;

  @override
  void initState() {
    super.initState();
    _host.updateReady.addListener(_look);
  }

  @override
  void dispose() {
    _host.updateReady.removeListener(_look);
    super.dispose();
  }

  /// After this frame, and only while the tabs are what the reader sees.
  void _look() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _suggest())
      ..ensureVisualUpdate();
  }

  void _suggest() {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final lock = ref.read(appLockProvider);
    if (lock.locked) return;
    if (_host.updateReady.value && !_saidUpdate) _sayUpdate();
    final safety = ref.read(safetyProvider).value;
    if (_asked || safety == null || !ref.read(nudgesOnProvider)) return;
    final nudge = dueNudge(
      safety,
      web: _host.isWeb,
      locked: lock.kind != LockKind.off,
      now: ref.read(clockProvider)(),
    );
    if (nudge == null) return;
    _asked = true;
    unawaited(_ask(nudge));
  }

  Future<void> _ask(Nudge nudge) async {
    final records = await ref.read(localRecordsProvider.future);
    try {
      await records.rememberAsked(lock: nudge == Nudge.lock);
    } on Object {
      return; // Better not to ask than to ask every time.
    }
    if (!mounted) return;
    final yes = switch (nudge) {
      Nudge.lock => askFirst(
        context,
        title: 'You have a few people here now',
        body: 'Would you like to lock the app?',
        yes: 'Set a lock',
        no: 'Not now',
      ),
      Nudge.backup => askFirst(
        context,
        title: 'Save a backup',
        body: _host.isWeb
            ? 'Your records are only in this browser. Clearing its data '
                  'deletes them.'
            : 'Your records are only on this phone. If you lose it, a backup '
                  'brings them back.',
        yes: 'Back up',
        no: 'Not now',
      ),
    };
    if (await yes && mounted) {
      unawaited(
        context.push(nudge == Nudge.lock ? Routes.lock : Routes.backup),
      );
    }
  }

  void _sayUpdate() {
    _saidUpdate = true;
    ref
        .read(toastProvider.notifier)
        .show(
          Toast(
            'A new version is ready',
            action: 'Update',
            onUndo: () {
              if (!mounted) return;
              unawaited(
                askFirst(
                  context,
                  title: 'Close Resow, then open it again',
                  body:
                      'If it is open in more than one tab, close them all. '
                      'Your records stay as they are.',
                  yes: 'Close',
                  no: null,
                ),
              );
            },
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    // Looks again when a page on top of the tabs closes.
    ModalRoute.isCurrentOf(context);
    if (ref.watch(nudgesOnProvider)) {
      ref.listen(safetyProvider, (_, _) => _look());
    }
    ref.listen(appLockProvider, (_, _) => _look());
    _look();
    return widget.child;
  }
}

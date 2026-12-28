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
import '../more/more_page.dart';
import '../more/policy.dart';
import '../records.dart';
import '../sharing/sharing.dart';
import '../web_app/web_host.dart';

/// Off in tests and previews, so that no sheet opens by itself there.
final nudgesOnProvider = Provider<bool>((ref) => false);

/// One question of Resow's own each time it is opened, never two in a row.
class OneQuestion {
  var asked = false;
}

final oneQuestionProvider = Provider<OneQuestion>((ref) => OneQuestion());

/// Whether to suggest a backup now. A browser forgets more easily than a
/// phone, so there it starts with the first person and comes back sooner.
bool backupIsDue(
  SafetyView safety, {
  required bool web,
  required DateTime now,
}) {
  final last = [
    ?safety.lastBackup,
    ?safety.askedBackup,
  ].fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
  return safety.people >= (web ? 1 : 5) &&
      (last == null || now.difference(last).inDays >= (web ? 14 : 30));
}

/// Whether nothing lies over the page and the bar together, such as a sheet.
class InFront extends InheritedWidget {
  const InFront({super.key, required this.value, required super.child});

  final bool value;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InFront>()?.value ?? true;

  @override
  bool updateShouldNotify(InFront old) => old.value != value;
}

/// Around the five tabs: suggests a backup, once at most each time Resow is
/// opened, and says when a new version of the web app is ready.
class Nudges extends ConsumerStatefulWidget {
  const Nudges({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<Nudges> createState() => _NudgesState();
}

class _NudgesState extends ConsumerState<Nudges> {
  late final WebHost _host = ref.read(webHostProvider);
  late final AppLifecycleListener _life;
  DateTime? _settled;
  var _saidUpdate = false;
  var _inFront = false;

  @override
  void initState() {
    super.initState();
    _host.updateReady.addListener(_look);
    _life = AppLifecycleListener(onResume: _settle);
    _settle();
  }

  @override
  void dispose() {
    _host.updateReady.removeListener(_look);
    _life.dispose();
    super.dispose();
  }

  /// Once a day: ends covers that are over and deletes copies whose time has
  /// come. Also erases packages from the server that it still holds.
  void _settle() {
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    if (today == _settled) return;
    _settled = today;
    unawaited(() async {
      try {
        await (await ref.read(localRecordsProvider.future)).settleCovers();
        await ref.read(sharingProvider)?.confirmSaved();
      } on Object {
        _settled = null; // Tried again the next time.
      }
    }());
  }

  /// After this frame, and only while the tabs are what the reader sees.
  void _look() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _suggest())
      ..ensureVisualUpdate();
  }

  void _suggest() {
    if (!mounted || !_inFront) return;
    if (ref.read(appLockProvider).locked) return;
    if (_host.updateReady.value && !_saidUpdate) _sayUpdate();
    // That the policy has changed goes first, on Today.
    if (ref.read(policySeenProvider).changed) return;
    final safety = ref.read(safetyProvider).value;
    final question = ref.read(oneQuestionProvider);
    if (question.asked || safety == null || !ref.read(nudgesOnProvider)) return;
    if (!backupIsDue(
      safety,
      web: _host.isWeb,
      now: ref.read(clockProvider)(),
    )) {
      return;
    }
    question.asked = true;
    unawaited(_suggestBackup());
  }

  Future<void> _suggestBackup() async {
    final records = await ref.read(localRecordsProvider.future);
    try {
      await records.rememberAsked();
    } on Object {
      return; // Better not to ask than to ask every time.
    }
    if (!mounted) return;
    final yes = await askFirst(
      context,
      title: 'Save a backup',
      body: _host.isWeb
          ? 'Your records are only in this browser. Clearing its data deletes '
                'them.'
          : 'Your records are only on this phone. If you lose it, a backup '
                'brings them back.',
      yes: 'Back up',
      no: 'Not now',
    );
    if (yes && mounted) unawaited(context.push(Routes.backup));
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
                  body: 'Close every tab it is open in. Your records stay.',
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
    // Looks again when a page or a sheet on top of the tabs closes.
    _inFront =
        (ModalRoute.isCurrentOf(context) ?? false) && InFront.of(context);
    if (ref.watch(nudgesOnProvider)) {
      ref.listen(safetyProvider, (_, _) {
        _settle();
        _look();
      });
    }
    ref.listen(appLockProvider, (_, _) => _look());
    _look();
    return widget.child;
  }
}

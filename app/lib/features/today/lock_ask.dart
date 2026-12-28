import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/routing/routes.dart';
import '../../core/widgets/rs_ask.dart';
import '../lock/app_lock.dart';
import '../lock/lock_record.dart';
import '../more/more_page.dart';
import '../more/policy.dart';
import '../records.dart';
import '../web_app/web_host.dart';
import '../welcome/nudges.dart';

/// How many people make a lock worth asking about.
const _enough = 5;
const _asked = 'lock_asked';

final _dueProvider = StreamProvider.autoDispose<bool>((ref) async* {
  final records = await ref.watch(recordsProvider.future);
  if (records is! DriftRecords) return;
  if (await records.readSetting(_asked) != null) return;
  yield* records.watchPeopleCount().map((people) => people >= _enough);
});

/// Asks once, ever, whether to lock the app, when Today is in view and enough
/// people are in it.
class LockAsk extends ConsumerStatefulWidget {
  const LockAsk({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockAsk> createState() => _LockAskState();
}

class _LockAskState extends ConsumerState<LockAsk> {
  var _done = false;

  Future<void> _ask() async {
    if (_done || !mounted || !TickerMode.valuesOf(context).enabled) return;
    if (_isCovered()) return;
    // A changed policy and a backup matter more, so they go first.
    if (ref.read(policySeenProvider).changed) return;
    final question = ref.read(oneQuestionProvider);
    final safety = ref.read(safetyProvider).value;
    if (question.asked || safety == null) return;
    if (ref.read(nudgesOnProvider) &&
        backupIsDue(
          safety,
          web: ref.read(webHostProvider).isWeb,
          now: ref.read(clockProvider)(),
        )) {
      return;
    }
    _done = question.asked = true;
    final records = await ref.read(localRecordsProvider.future);
    try {
      // First, so that it is never asked twice.
      await records.saveSetting(_asked, 'yes');
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final router = GoRouter.of(context);
    final lock = await askFirst(
      context,
      title: 'You have a few studies here now',
      body: 'Would you like to lock the app?',
      yes: 'Set a lock',
      no: 'Not now',
    );
    if (lock) unawaited(router.push(Routes.lock));
  }

  /// Whether a sheet is open over Today.
  bool _isCovered() {
    var covered = false;
    Navigator.of(context, rootNavigator: true).popUntil((route) {
      covered = route is PopupRoute;
      return true;
    });
    return covered;
  }

  @override
  Widget build(BuildContext context) {
    final due =
        ref.watch(appLockProvider).kind == LockKind.off &&
        (ref.watch(_dueProvider).value ?? false);
    // Looks again once it is known whether a backup is due.
    ref.watch(safetyProvider);
    if (due && !_done && TickerMode.valuesOf(context).enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
    }
    return widget.child;
  }
}

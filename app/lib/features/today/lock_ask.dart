import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/routing/routes.dart';
import '../../core/widgets/rs_ask.dart';
import '../records.dart';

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
    _done = true;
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
      title: 'You have a few people here now',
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
    final due = ref.watch(_dueProvider).value ?? false;
    if (due && !_done && TickerMode.valuesOf(context).enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
    }
    return widget.child;
  }
}

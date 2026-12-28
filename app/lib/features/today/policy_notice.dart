import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/widgets/rs_ask.dart';
import '../more/policy.dart';
import '../records.dart';
import '../welcome/nudges.dart';

/// Says once that the privacy policy has changed, when Today is in view. The
/// policy promises this, so it goes before Resow's own questions, which wait
/// until Resow is opened again.
class PolicyNotice extends ConsumerStatefulWidget {
  const PolicyNotice({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PolicyNotice> createState() => _PolicyNoticeState();
}

class _PolicyNoticeState extends ConsumerState<PolicyNotice> {
  /// Not behind the lock, another page or a sheet.
  bool _inView() => TickerMode.valuesOf(context).enabled && InFront.of(context);

  Future<void> _tell() async {
    if (!mounted || !_inView()) return;
    final policy = ref.read(policySeenProvider);
    final question = ref.read(oneQuestionProvider);
    if (question.asked || !policy.changed) return;
    question.asked = true;
    final router = GoRouter.of(context);
    final read = await askFirst(
      context,
      title: 'Our privacy policy has changed',
      body: 'You can always find it in More, under About.',
      yes: 'Read it',
      no: 'Close',
    );
    // Only now, so that it comes back if Resow was closed before an answer.
    policy.finish();
    if (read) unawaited(router.push(Routes.document('privacy')));
  }

  @override
  Widget build(BuildContext context) {
    // After the people of today, never over an empty page.
    final ready = ref.watch(todayProvider).hasValue;
    if (_inView() && ready && ref.watch(policySeenProvider).changed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tell());
    }
    return widget.child;
  }
}

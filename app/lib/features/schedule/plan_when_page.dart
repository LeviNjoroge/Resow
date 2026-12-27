import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/models.dart';
import '../../core/data/plans.dart';
import '../../core/reminders/before_choices.dart';
import '../../core/reminders/reminder_ask.dart';
import '../../core/reminders/reminders.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_sheet.dart';
import '../../core/widgets/rs_toast.dart';
import '../log_visit/choose_when_page.dart';
import '../records.dart';
import '../records_problem.dart';

typedef _About = ({LogContext person, OpenPlan? plan, ReminderChoices usual});

final _aboutProvider = FutureProvider.autoDispose.family<_About?, String>((
  ref,
  personId,
) async {
  final records = await ref.watch(localRecordsProvider.future);
  final person = await records.logContext(personId);
  if (person == null) return null;
  return (
    person: person,
    plan: await records.openPlan(personId),
    usual: await records.watchReminderChoices().first,
  );
});

/// Plans a visit with someone, or moves or cancels the one already planned.
/// Answers true when something changed.
class PlanWhenPage extends ConsumerWidget {
  const PlanWhenPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final about = ref.watch(_aboutProvider(personId));
    if (about.value case final value?) return _Form(value);
    return RsPage(
      tools: (
        RsTool(Glyph.x, name: 'Close', onTap: () => leave(context)),
        null,
      ),
      slivers: [
        if (about.hasError)
          const SliverToBoxAdapter(child: RecordsProblem())
        else if (about.hasValue)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: Space.s4),
              child: RsText('This person is no longer in your records.'),
            ),
          ),
      ],
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.about);

  final _About about;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late List<int>? _before = widget.about.plan?.before;
  var _choseReminders = false;
  var _busy = false;
  String? _problem;

  Future<void> _chooseReminders() async {
    await showRsSheet<void>(
      context,
      title: 'Remind me',
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Space.s20,
            0,
            Space.s20,
            Space.s20,
          ),
          child: BeforeChoices(
            chosen: _before ?? widget.about.usual.before,
            onChanged: (before) {
              setState(() {
                _before = before;
                _choseReminders = true;
              });
              refresh(() {});
            },
          ),
        ),
      ),
    );
  }

  /// Runs [change], then closes. Keeps everything on the screen if it fails.
  Future<bool> _change(
    Future<void> Function(DriftRecords records) change,
    String done,
  ) async {
    if (_busy) return false;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await change(await ref.read(localRecordsProvider.future));
      if (!mounted) return false;
      ref.read(toastProvider.notifier).show(Toast(done));
      context.canPop() ? context.pop(true) : context.go(Routes.schedule);
      return true;
    } on Object catch (error) {
      if (!mounted) return false;
      setState(() {
        _busy = false;
        _problem =
            error is SaveFailed && error.problem == SaveProblem.storageFull
            ? 'This did not save because the phone is full. Free some space, '
                  'then try again.'
            : 'This did not save. Try again.';
      });
      return false;
    }
  }

  Future<void> _save(LocalSlot slot) async {
    final router = GoRouter.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    final saved = await _change(
      (records) => records.planVisit(
        widget.about.person.personId,
        slot,
        before: _before,
      ),
      'Visit planned',
    );
    if (saved) {
      await offerReminders(
        router,
        container,
        again: _choseReminders && _before!.isNotEmpty,
      );
    }
  }

  Future<void> _cancel(OpenPlan plan) async {
    final sure = await askFirst(
      context,
      title: 'Cancel this visit?',
      body: 'The person stays in your records.',
      yes: 'Cancel visit',
      no: 'Keep it',
      danger: true,
    );
    if (sure && mounted) {
      await _change(
        (records) => records.cancelPlan(plan.id),
        'Visit cancelled',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final (:person, :plan, :usual) = widget.about;
    final now = ref.read(clockProvider)();
    final today = DateTime.utc(now.year, now.month, now.day);
    final open = plan?.slot;
    final canRemind = ref.watch(reminderDeviceProvider).available;
    return ChooseWhenPage(
      name: person.name,
      start: open != null && !open.dayUtc.isBefore(today)
          ? open
          : person.suggestedNext,
      now: now,
      action: 'Save',
      onDone: (slot) => unawaited(_save(slot)),
      onClose: () => leave(context),
      more: [
        if (canRemind)
          RsSettingRow(
            label: 'Remind me',
            value: beforeWords(_before ?? usual.before),
            onTap: _chooseReminders,
          ),
      ],
      above: _problem == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: Space.s16),
              child: Semantics(
                container: true,
                liveRegion: true,
                child: RsText(_problem!),
              ),
            ),
      below: plan == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: Space.s4),
              child: Center(
                child: RsWordButton(
                  'Cancel visit',
                  tone: Tone.danger,
                  onTap: _busy ? null : () => unawaited(_cancel(plan)),
                ),
              ),
            ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/models.dart';
import '../../core/reminders/reminders.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../records.dart';
import '../when.dart';
import 'lock_ask.dart';

/// Who to visit next, then who else is due.
class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  late final AppLifecycleListener _lifecycle;
  late DateTime _day = _dayNow();

  DateTime _dayNow() {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  /// "Today" is another day when the app was left open overnight.
  void _onResume() {
    final day = _dayNow();
    if (day == _day) return;
    setState(() => _day = day);
    ref.invalidate(todayProvider);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final view = today.value;
    return LockAsk(
      child: switch ((today.hasError, view)) {
        (true, _) => _page([
          _Failed(ref.watch(recordsProblemProvider), onRetry: _retry),
        ]),
        (_, null) => _page(const []),
        (_, final view?) when !view.hasPeople => _page([const _Nobody()]),
        (_, final view?) => _due(view),
      },
    );
  }

  void _retry() => ref
    ..invalidate(recordsProvider)
    ..invalidate(todayProvider);

  Widget _page(List<Widget> parts) => RsPage(
    slivers: [
      const _Title(),
      for (final part in parts)
        SliverPadding(
          padding: const EdgeInsets.only(top: Space.s20),
          sliver: SliverToBoxAdapter(child: part),
        ),
    ],
  );

  Widget _due(TodayView view) {
    final when = When.of(context, _day);
    final next = view.today.firstOrNull;
    final others = [...view.today.skip(1), ...view.overdue];
    return RsPage(
      slivers: [
        const _Title(),
        SliverPadding(
          padding: const EdgeInsets.only(top: Space.s20),
          sliver: SliverToBoxAdapter(
            child: next == null
                ? const _Heading('Nothing planned today')
                : _Next(next, when),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(top: Space.s48)),
        SliverList.builder(
          itemCount: others.length,
          itemBuilder: (context, i) {
            final due = others[i];
            final late = i >= others.length - view.overdue.length;
            return RsListRow(
              name: due.name,
              line: _line(due, late ? when.overdue(due.slot) : null, when),
              onTap: () => context.push(Routes.person(due.personId)),
            );
          },
        ),
      ],
      bottom:
          next == null &&
              const {
                RemindersState.off,
                RemindersState.blocked,
              }.contains(ref.watch(remindersStateProvider).value)
          ? RsWordButton(
              'Turn on reminders',
              onTap: () => context.push(Routes.reminders),
            )
          : null,
    );
  }
}

/// "4:30 pm, for Daniel" or "Overdue since Tuesday, for Daniel".
String _line(DueVisit due, String? overdue, When when) {
  final start = overdue ?? when.slotTime(due.slot);
  final friend = due.coveringFor;
  return friend == null ? start : '$start, for $friend';
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.only(top: Space.s12, bottom: Space.s4),
    sliver: SliverToBoxAdapter(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Space.s48),
        child: const Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: LargeTitle('Today'),
        ),
      ),
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    headingLevel: 2,
    child: RsText(text, role: TextRole.title),
  );
}

/// The one thing that stands out, by size and space only.
class _Next extends StatelessWidget {
  const _Next(this.due, this.when);

  final DueVisit due;
  final When when;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _Heading(due.name),
      const SizedBox(height: Space.s4),
      RsText(_line(due, null, when), role: TextRole.small, tone: Tone.soft),
      if (due.nextTopic case final topic? when topic.isNotEmpty) ...[
        const SizedBox(height: Space.s12),
        RsText(topic),
      ],
      const SizedBox(height: Space.s20),
      RsButton(
        'Log visit',
        onTap: () => context.push(Routes.logVisit(due.personId)),
      ),
    ],
  );
}

class _Nobody extends StatelessWidget {
  const _Nobody();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 300),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading('Nobody here yet'),
        const SizedBox(height: Space.s8),
        const RsText(
          'Add the first person you would like to\u00A0remember.',
          tone: Tone.soft,
        ),
        const SizedBox(height: Space.s20),
        RsButton('Add person', onTap: () => context.push(Routes.addPerson())),
      ],
    ),
  );
}

class _Failed extends StatelessWidget {
  const _Failed(this.problem, {required this.onRetry});

  final ({String words, bool retry}) problem;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RsText(problem.words),
      if (problem.retry) ...[
        const SizedBox(height: Space.s20),
        RsButton('Try again', onTap: onRetry),
      ],
    ],
  );
}

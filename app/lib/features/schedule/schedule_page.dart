import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/models.dart';
import '../../core/data/plans.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_icon.dart';
import '../../core/widgets/rs_month.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_tap.dart';
import '../records.dart';
import '../records_problem.dart';
import '../when.dart';
import 'hours_meter.dart';
import 'month_title.dart';
import 'schedule_state.dart';

/// The month, and the chosen day underneath.
class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  late DateTime _day;
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _day = DateTime.utc(now.year, now.month, now.day);
    _month = DateTime.utc(now.year, now.month);
  }

  /// The day stays the same, or becomes the last one of a shorter month.
  void _turn(int by) => setState(() {
    _month = DateTime.utc(_month.year, _month.month + by);
    final length = DateTime.utc(_month.year, _month.month + 1, 0).day;
    _day = DateTime.utc(
      _month.year,
      _month.month,
      _day.day > length ? length : _day.day,
    );
  });

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(monthProvider((_month.year, _month.month)));
    final pioneer = ref.watch(pioneerProvider).value;
    final view = month.value;
    final visits = view?.visits[_day.day] ?? const <DayVisit>[];
    final time = view?.time[_day.day];
    final now = ref.read(clockProvider)();
    final hours = pioneer?.kind != null;
    return RsPage(
      slivers: [
        SliverToBoxAdapter(
          child: MonthTitle(
            month: _month,
            now: now,
            onTurn: _turn,
            extra: RsTap(
              onTap: () => context.push(Routes.plan),
              label: 'Plan a visit',
              radius: 999,
              align: Alignment.center,
              child: const RsIcon(Glyph.plus, tone: Tone.accent),
            ),
          ),
        ),
        if (month.hasError)
          const SliverToBoxAdapter(child: RecordsProblem())
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: Space.s12),
              child: RsMonth(
                month: _month,
                marked: view?.marked ?? const {},
                chosen: _day,
                onChosen: (day) => setState(() => _day = day),
              ),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(top: 28)),
          SliverList.builder(
            itemCount: visits.length,
            itemBuilder: (context, i) => _VisitRow(visits[i], now),
          ),
          if (time != null)
            SliverToBoxAdapter(
              child: _TimeRow(
                time: 'Hours',
                name: hoursWords(time.minutes),
                line: time.note,
                onTap: _addHours,
              ),
            ),
          if (hours && view != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: Space.s32),
                child: HoursMeter(
                  minutes: view.minutes,
                  goal: pioneer!.goalHours,
                  onTap: _addHours,
                ),
              ),
            ),
        ],
      ],
    );
  }

  void _addHours() => context.push(Routes.hours(dateText(_day)));
}

class _VisitRow extends StatelessWidget {
  const _VisitRow(this.visit, this.now);

  final DayVisit visit;
  final DateTime now;

  @override
  Widget build(BuildContext context) => _TimeRow(
    time: When.of(context, now).slotTime(visit.slot),
    name: visit.name,
    line: switch (visit) {
      DayVisit(outcome: VisitOutcome.met) => 'Visited',
      DayVisit(outcome: VisitOutcome.notHome) => 'Not at home',
      DayVisit(:final coveringFor?) => 'For $coveringFor',
      _ => null,
    },
    onTap: () => context.push(
      visit.visitId == null
          ? Routes.person(visit.personId)
          : Routes.visit(visit.personId, visit.visitId!),
    ),
  );
}

/// A time beside a name. The name drops below when the two do not fit.
class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.time,
    required this.name,
    required this.line,
    required this.onTap,
  });

  final String time;
  final String name;
  final String? line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    minWidth: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s12),
      child: Wrap(
        spacing: Space.s16,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: Look.of(context).scaler.scale(76),
            ),
            child: RsText(time, tone: Tone.soft, wrap: false),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RsText(name),
              if (line case final line?) ...[
                const SizedBox(height: Space.s4),
                RsText(line, role: TextRole.small, tone: Tone.soft),
              ],
            ],
          ),
        ],
      ),
    ),
  );
}

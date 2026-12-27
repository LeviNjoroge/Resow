import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/plans.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_toast.dart';
import '../records.dart';
import '../records_problem.dart';
import '../schedule/month_title.dart';
import '../schedule/schedule_state.dart';
import '../when.dart';

/// The month in three numbers, to copy into a message.
class SummaryPage extends ConsumerStatefulWidget {
  const SummaryPage({super.key});

  @override
  ConsumerState<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends ConsumerState<SummaryPage> {
  late final _now = ref.read(clockProvider)();
  late var _month = DateTime.utc(_now.year, _now.month);

  Future<void> _copy(List<(String, String)> lines) async {
    final toasts = ref.read(toastProvider.notifier);
    Toast say(String text) => Toast(text, place: ToastPlace.page);
    try {
      await Clipboard.setData(
        ClipboardData(
          text: [
            '${months[_month.month - 1]} ${_month.year}',
            for (final (label, value) in lines) '$label: $value',
          ].join('\n'),
        ),
      );
      toasts.show(say('Copied'));
    } on Object {
      toasts.show(say('This was not copied. Try again.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(
      monthSummaryProvider((_month.year, _month.month)),
    );
    final pioneer = ref.watch(pioneerProvider).value?.kind != null;
    final lines = switch (summary.value) {
      null => const <(String, String)>[],
      final MonthSummary month => [
        ('Visits', '${month.visits}'),
        ('Bible studies', '${month.studies}'),
        if (pioneer || month.minutes > 0) ('Hours', hoursNumber(month.minutes)),
      ],
    };
    return RsPage(
      tools: (
        RsTool(
          Glyph.chevronLeft,
          name: 'Back to More',
          onTap: () => leave(context),
        ),
        null,
      ),
      toast: const ToastHost(ToastPlace.page),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.s4),
              Semantics(
                liveRegion: true,
                child: LargeTitle(monthName(_month, _now)),
              ),
              const SizedBox(height: Space.s20),
              if (summary.hasError) const RecordsProblem(),
              for (final (label, value) in lines) _Number(label, value),
              if (lines.isNotEmpty) ...[
                const SizedBox(height: Space.s12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RsWordButton(
                    'Copy as text',
                    onTap: () => unawaited(_copy(lines)),
                  ),
                ),
              ],
              const SizedBox(height: Space.s20),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _month.month == _now.month && _month.year == _now.year
                    ? RsWordButton(
                        'Last month',
                        onTap: () => setState(
                          () =>
                              _month = DateTime.utc(_now.year, _now.month - 1),
                        ),
                      )
                    : RsWordButton(
                        'This month',
                        onTap: () => setState(
                          () => _month = DateTime.utc(_now.year, _now.month),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A setting row that is only read.
class _Number extends StatelessWidget {
  const _Number(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s8),
        child: Row(
          children: [
            Expanded(child: RsText(label)),
            const SizedBox(width: Space.s16),
            RsText(value, tone: Tone.soft),
          ],
        ),
      ),
    ),
  );
}

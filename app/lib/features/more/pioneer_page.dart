import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/plans.dart';
import '../../core/routing/routes.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_toast.dart';
import '../records.dart';
import '../records_problem.dart';
import '../schedule/schedule_state.dart';

const _names = {
  null: 'Off',
  PioneerKind.regular: 'Regular',
  PioneerKind.auxiliary: 'Auxiliary',
  PioneerKind.campaign: 'Campaign',
};

/// Shown for Pioneer mode under More.
String pioneerWord(PioneerKind? kind) => _names[kind]!;

/// Turns the hours on and sets the goal.
class PioneerPage extends ConsumerWidget {
  const PioneerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setting = ref.watch(pioneerProvider);
    final pioneer = setting.value;
    Future<void> choose(PioneerKind? kind) async {
      final toasts = ref.read(toastProvider.notifier);
      try {
        final records = await ref.read(localRecordsProvider.future);
        await records.savePioneerKind(kind);
      } on Object {
        toasts.show(
          const Toast('This did not save. Try again.', place: ToastPlace.page),
        );
      }
    }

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
              const LargeTitle('Pioneer mode'),
              const SizedBox(height: Space.s20),
              if (setting.hasError) const RecordsProblem(),
              if (pioneer != null) ...[
                for (final kind in [null, ...PioneerKind.values])
                  RsChoiceRow(
                    label: pioneerWord(kind),
                    chosen: pioneer.kind == kind,
                    onTap: () => unawaited(choose(kind)),
                  ),
                if (pioneer.kind case final kind?) ...[
                  const SizedBox(height: Space.s20),
                  RsSettingRow(
                    label: 'Goal',
                    value: switch (pioneer.goalHours) {
                      null => 'Not set',
                      final hours =>
                        '$hours\u00A0hour${hours == 1 ? '' : 's'} a month',
                    },
                    onTap: () => Navigator.of(context).push(
                      risingRoute<void>(
                        context,
                        (_) => _GoalPage(kind, pioneer.goalHours),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GoalPage extends ConsumerStatefulWidget {
  const _GoalPage(this.kind, this.hours);

  final PioneerKind kind;
  final int? hours;

  @override
  ConsumerState<_GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends ConsumerState<_GoalPage> {
  late final _hours = TextEditingController(text: widget.hours?.toString());
  String? _problem;

  @override
  void dispose() {
    _hours.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final hours = int.tryParse(_hours.text.trim());
    // As many as the longest month holds.
    if (hours == null || hours < 1 || hours > 744) {
      return setState(() => _problem = 'Type a whole number of hours.');
    }
    try {
      final records = await ref.read(localRecordsProvider.future);
      await records.saveGoal(widget.kind, hours);
      if (mounted) Navigator.of(context).pop();
    } on Object {
      if (mounted) setState(() => _problem = 'This did not save. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) => RsPage(
    tools: (
      RsTool(Glyph.x, name: 'Close', onTap: () => Navigator.of(context).pop()),
      null,
    ),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Space.s4),
            const LargeTitle('Goal'),
            const SizedBox(height: 24),
            RsNoteField(
              label: 'Hours a month',
              controller: _hours,
              keyboard: TextInputType.number,
              autofocus: true,
              onDone: _save,
            ),
            if (_problem case final problem?) ...[
              const SizedBox(height: Space.s12),
              Semantics(
                container: true,
                liveRegion: true,
                child: RsText(problem),
              ),
            ],
          ],
        ),
      ),
    ],
    bottom: RsButton('Save', wide: true, onTap: () => unawaited(_save())),
  );
}

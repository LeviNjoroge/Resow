import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/models.dart';
import '../../core/data/plans.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_toast.dart';
import '../people/parts.dart' show Unsaved, unsavedProvider;
import '../records.dart';
import '../records_problem.dart';
import '../when.dart';
import 'schedule_state.dart';
import 'wheel.dart';

final _dayProvider = FutureProvider.autoDispose.family<MinistryTime?, String>((
  ref,
  date,
) async {
  final records = await ref.watch(localRecordsProvider.future);
  return records.ministryTime(date);
});

/// Time in the ministry on one day.
class AddHoursPage extends ConsumerWidget {
  const AddHoursPage({super.key, required this.date});

  /// `YYYY-MM-DD`.
  final String date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = DateTime.tryParse(date);
    final time = ref.watch(_dayProvider(date));
    if (day != null && time.hasValue) {
      return _Form(date: date, day: day, saved: time.value);
    }
    return RsPage(
      tools: (
        RsTool(Glyph.x, name: 'Close', onTap: () => leave(context)),
        null,
      ),
      slivers: [
        if (day == null)
          const SliverToBoxAdapter(child: RsText('There is no such day.'))
        else if (time.hasError)
          const SliverToBoxAdapter(child: RecordsProblem()),
      ],
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.date, required this.day, required this.saved});

  final String date;
  final DateTime day;
  final MinistryTime? saved;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  // A tab in the bar leaves without asking, so the words wait here.
  late final Unsaved _unsaved = ref.read(unsavedProvider);
  late final _page = 'hours ${widget.date}';
  late final _kept = _unsaved.take<MinistryTime>(_page);
  var _left = false;

  late final _start = _kept?.minutes ?? widget.saved?.minutes ?? 60;
  late var _hours = _start ~/ 60;
  late var _minutes = _start % 60;
  late final _note = TextEditingController(
    text: _kept?.note ?? widget.saved?.note,
  );
  var _saving = false;
  String? _problem;

  // A backup can hold a time that is not on the quarter hour.
  late final _hourValues = [
    for (var h = 0; h <= (_hours > 23 ? _hours : 23); h++) h,
  ];
  late final _minuteValues = {0, 15, 30, 45, _minutes}.toList()..sort();

  @override
  void dispose() {
    final now = MinistryTime(_hours * 60 + _minutes, _note.text);
    if (!_left &&
        (now.minutes != (widget.saved?.minutes ?? 60) ||
            _note.text != (widget.saved?.note ?? ''))) {
      _unsaved.keep(_page, now);
    }
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      final records = await ref.read(localRecordsProvider.future);
      await records.saveMinistryTime(
        widget.date,
        MinistryTime(_hours * 60 + _minutes, _note.text),
        kind: ref.read(pioneerProvider).value?.kind,
      );
      if (!mounted) return;
      ref.read(toastProvider.notifier).show(const Toast('Saved'));
      _close();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _problem =
            error is SaveFailed && error.problem == SaveProblem.storageFull
            ? 'This did not save because the phone is full. Free some space, '
                  'then try again.'
            : 'This did not save. Try again.';
      });
    }
  }

  void _close() {
    _left = true;
    leave(context);
  }

  @override
  Widget build(BuildContext context) => RsPage(
    tools: (RsTool(Glyph.x, name: 'Close', onTap: _close), null),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Space.s4),
            LargeTitle('${widget.day.day} ${months[widget.day.month - 1]}'),
            const SizedBox(height: Space.s32),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 28,
              runSpacing: Space.s16,
              children: [
                Wheel(
                  name: 'Hours',
                  values: _hourValues,
                  unit: (value) => value == 1 ? 'hour' : 'hours',
                  chosen: _hours,
                  onChosen: (value) => setState(() => _hours = value),
                ),
                Wheel(
                  name: 'Minutes',
                  values: _minuteValues,
                  unit: (value) => value == 1 ? 'minute' : 'minutes',
                  chosen: _minutes,
                  onChosen: (value) => setState(() => _minutes = value),
                ),
              ],
            ),
            const SizedBox(height: Space.s32),
            RsNoteField(label: 'Note', controller: _note),
          ],
        ),
      ),
    ],
    bottom: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_problem case final problem?) ...[
          Semantics(container: true, liveRegion: true, child: RsText(problem)),
          const SizedBox(height: Space.s16),
        ],
        RsButton(
          'Save',
          wide: true,
          onTap: _saving ? null : () => unawaited(_save()),
        ),
      ],
    ),
  );
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/models.dart';
import '../../core/data/people_repository.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_switch.dart';
import '../../core/widgets/rs_toast.dart';
import '../log_visit/voice_sheet.dart';
import '../records.dart';
import '../when.dart';
import 'edit_person_page.dart';
import 'parts.dart';
import 'people_providers.dart';
import 'person_words.dart';

class EditVisitPage extends ConsumerWidget {
  const EditVisitPage({
    super.key,
    required this.personId,
    required this.visitId,
  });

  final String personId;
  final String visitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(personProvider(personId));
    final person = state.value;
    final visit = person?.visits.where((v) => v.id == visitId).firstOrNull;
    if (person == null || visit == null) {
      return Waiting(
        state: state,
        gone: 'This visit is no longer in your records.',
        close: true,
      );
    }
    return _Edit(person: person.summary, visit: visit);
  }
}

class _Edit extends ConsumerStatefulWidget {
  const _Edit({required this.person, required this.visit});

  final PersonSummary person;
  final PastVisit visit;

  @override
  ConsumerState<_Edit> createState() => _EditState();
}

class _EditState extends ConsumerState<_Edit> {
  late final TextEditingController _discussed;
  late final TextEditingController _topic;
  late VisitOutcome _outcome;
  late final Object _before;
  var _saving = false;
  var _left = false;
  String? _problem;

  late final Unsaved _unsaved = ref.read(unsavedProvider);
  late final _page = 'visit ${widget.visit.id}';

  (String, String, VisitOutcome) _all() =>
      (_discussed.text, _topic.text, _outcome);
  bool _changed() => !_saving && !_left && _all() != _before;

  @override
  void initState() {
    super.initState();
    _discussed = TextEditingController(text: widget.visit.discussed);
    _topic = TextEditingController(text: widget.visit.nextTopic);
    _outcome = widget.visit.outcome;
    _before = _all();
    if (_unsaved.take<(String, String, VisitOutcome)>(_page) case (
      final discussed,
      final topic,
      final outcome,
    )) {
      _discussed.text = discussed;
      _topic.text = topic;
      _outcome = outcome;
    }
  }

  @override
  void dispose() {
    if (_changed()) _unsaved.keep(_page, _all());
    _discussed.dispose();
    _topic.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(DriftRecords records) change) async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    // A deleted visit takes this page's state with it before it can close.
    final router = GoRouter.of(context);
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      await change(await ref.read(localRecordsProvider.future));
      router.canPop() ? router.pop() : router.go(Routes.people);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _problem = saveProblemWords(error);
      });
    }
  }

  void _save() => _run(
    (records) => records.updateVisit(
      widget.visit.id,
      outcome: _outcome,
      discussed: _discussed.text,
      nextTopic: _topic.text,
    ),
  );

  Future<void> _delete() async {
    if (_saving) return;
    final sure = await askFirst(
      context,
      title: 'Delete this visit?',
      body: 'Its notes and recording go too. This cannot be undone.',
      yes: 'Delete',
      danger: true,
    );
    if (sure && mounted) {
      await _run((records) => records.deleteVisit(widget.visit.id));
    }
  }

  void _leave() => _left = true;

  @override
  Widget build(BuildContext context) {
    final when = When.of(context, ref.read(clockProvider)());
    final personId = widget.person.id, visitId = widget.visit.id;
    final items = ref.watch(itemsProvider(visitId)).value?.length ?? 0;
    final notes = ref.watch(voiceNotesProvider(personId)).value ?? const [];
    final friend = widget.visit.authorName;
    return KeepWords(
      changed: _changed,
      onLeave: _leave,
      child: RsPage(
        tools: (
          RsTool(
            Glyph.x,
            name: 'Close',
            onTap: () => KeepWords.leave(context, _changed, _leave),
          ),
          null,
        ),
        bottomEdge: Space.s20,
        toast: const ToastHost(ToastPlace.page),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: Space.s4),
                // Large enough to need a second line on a small screen.
                LargeTitle(
                  when.day(widget.visit.happenedAt).replaceAll('\u00A0', ' '),
                ),
                const SizedBox(height: Space.s8),
                RsText(
                  '${widget.person.name}${friend == null ? '' : ', by $friend'}',
                  tone: Tone.soft,
                ),
                const SizedBox(height: 24),
                RsSwitch(
                  name: 'Did you meet?',
                  options: const ['Met', 'Not at home'],
                  chosen: _outcome.index,
                  onChosen: _saving
                      ? null
                      : (i) =>
                            setState(() => _outcome = VisitOutcome.values[i]),
                ),
                const SizedBox(height: Space.s32),
                RsNoteField(
                  label: 'What you talked about',
                  controller: _discussed,
                ),
                const SizedBox(height: 24),
                RsNoteField(label: 'For next time', controller: _topic),
                const SizedBox(height: Space.s20),
                RsSettingRow(
                  label: 'Left or shown',
                  value: switch (items) {
                    0 => 'Nothing',
                    1 => '1 item',
                    _ => '$items items',
                  },
                  onTap: () => context.push(Routes.items(personId, visitId)),
                ),
                for (final note in notes)
                  if (note.visitId == visitId)
                    RsSettingRow(
                      label: 'Voice note',
                      value: length(note.seconds),
                      onTap: () => showVoiceSheet(
                        context,
                        media: note.media,
                        seconds: note.seconds,
                        onDelete: (records) => records.deleteVoiceNote(note.id),
                      ),
                    ),
              ],
            ),
          ),
        ],
        bottom: SaveAndDelete(
          problem: _problem,
          onSave: _saving ? null : _save,
          onDelete: _delete,
        ),
      ),
    );
  }
}

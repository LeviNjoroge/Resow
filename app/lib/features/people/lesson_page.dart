import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/data/person_records.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../records.dart';
import 'parts.dart';
import 'people_providers.dart';

/// Where a Bible study has got to.
class LessonPage extends ConsumerWidget {
  const LessonPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(personProvider(personId));
    final more = ref.watch(personMoreProvider(personId));
    final person = state.value;
    if (person == null ||
        more.value == null ||
        person.summary.status == PersonStatus.doNotCall) {
      return Waiting(state: more.hasError ? more : state, close: true);
    }
    return _Lesson(
      person: person.summary,
      study: more.value!.study ?? const Study(),
    );
  }
}

class _Lesson extends ConsumerStatefulWidget {
  const _Lesson({required this.person, required this.study});

  final PersonSummary person;
  final Study study;

  @override
  ConsumerState<_Lesson> createState() => _LessonState();
}

class _LessonState extends ConsumerState<_Lesson> {
  late final _publication = TextEditingController(
    text: widget.study.publication,
  );
  late final _lesson = TextEditingController(text: widget.study.lesson);
  late final _progress = TextEditingController(text: widget.study.progress);
  late final _before = _words();
  var _saving = false;
  var _left = false;
  String? _problem;

  late final Unsaved _unsaved = ref.read(unsavedProvider);
  late final _page = 'lesson ${widget.person.id}';

  Study _typed() => Study(
    publication: _publication.text,
    lesson: _lesson.text,
    progress: _progress.text,
  );

  Object _words() => (_publication.text, _lesson.text, _progress.text);

  @override
  void initState() {
    super.initState();
    _before; // Read now, before anything is typed.
    if (_unsaved.take<Study>(_page) case final typed?) {
      _publication.text = typed.publication;
      _lesson.text = typed.lesson;
      _progress.text = typed.progress;
    }
  }

  @override
  void dispose() {
    if (_changed()) _unsaved.keep(_page, _typed());
    _publication.dispose();
    _lesson.dispose();
    _progress.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      final records = await ref.read(localRecordsProvider.future);
      await records.saveStudy(widget.person.id, _typed());
      if (mounted) backToPeople(context);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _problem = saveProblemWords(error);
      });
    }
  }

  bool _changed() => !_saving && !_left && _words() != _before;

  void _leave() => _left = true;

  @override
  Widget build(BuildContext context) => KeepWords(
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
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.s4),
              LargeTitle(widget.person.name),
              const SizedBox(height: 24),
              RsNoteField(label: 'Studying', controller: _publication),
              const SizedBox(height: 24),
              RsNoteField(label: 'Lesson', controller: _lesson),
              const SizedBox(height: 24),
              RsNoteField(label: 'How it is going', controller: _progress),
            ],
          ),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProblemWords(_problem),
          RsButton('Save', wide: true, onTap: _saving ? null : _save),
        ],
      ),
    ),
  );
}

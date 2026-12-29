import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_hold_button.dart';
import '../../core/widgets/rs_page.dart';
import '../map/offline/map_offer.dart';
import '../records.dart';
import 'parts.dart';
import 'people_providers.dart';
import 'person_form.dart';
import 'person_words.dart';

class EditPersonPage extends ConsumerWidget {
  const EditPersonPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(personProvider(personId));
    final person = state.value;
    // Nothing may be written about someone who asked not to be called.
    if (person == null || person.summary.status == PersonStatus.doNotCall) {
      return Waiting(state: state, close: true);
    }
    return _Edit(person);
  }
}

class _Edit extends ConsumerStatefulWidget {
  const _Edit(this.person);

  final PersonWithVisits person;

  @override
  ConsumerState<_Edit> createState() => _EditState();
}

class _EditState extends ConsumerState<_Edit> {
  late final PersonForm _form;
  late final Unsaved _unsaved = ref.read(unsavedProvider);
  var _saving = false;
  var _left = false;
  String? _problem;

  String get _id => widget.person.summary.id;

  @override
  void initState() {
    super.initState();
    final fresh = PersonForm(
      original: widget.person.details,
      stage: widget.person.summary.stage,
    );
    final waited = _unsaved.take<PersonForm>('edit $_id');
    if (waited == null) {
      _form = fresh;
    } else {
      _form = waited;
      fresh.dispose();
    }
  }

  @override
  void dispose() {
    if (_changed()) {
      _unsaved.keep('edit $_id', _form);
    } else {
      _form.dispose();
    }
    super.dispose();
  }

  Future<void> _save() => _run(() async {
    final records = await ref.read(localRecordsProvider.future);
    await records.savePerson(
      _form.details(),
      id: _id,
      stage: _form.stage,
      picture: _form.picture,
    );
    if (!mounted) return;
    if (_form.pin != widget.person.details.pin) {
      unawaited(
        offerMap(
          GoRouter.of(context),
          ProviderScope.containerOf(context, listen: false),
          [?_form.pin],
        ),
      );
    }
    backToPeople(context);
  });

  Future<void> _delete() async {
    if (_saving) return;
    final sure = await askFirst(
      context,
      title:
          'Delete ${shortName(widget.person.summary.name)}, with every visit, '
          'note and recording?',
      body: 'This cannot be undone.',
      yes: 'Delete',
      danger: true,
    );
    if (!sure || !mounted) return;
    final router = GoRouter.of(context);
    await _run(() async {
      final records = await ref.read(localRecordsProvider.future);
      await records.deletePerson(_id);
      router.go(Routes.people);
    });
  }

  Future<void> _run(Future<void> Function() change) async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      await change();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _problem = saveProblemWords(error);
      });
    }
  }

  bool _changed() => !_saving && !_left && _form.isChanged;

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
      bottomEdge: Space.s20,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Space.s4),
              const LargeTitle('Edit'),
              const SizedBox(height: 24),
              PersonFields(
                form: _form,
                editing: true,
                onChanged: () {
                  if (mounted) setState(() {});
                },
                onProblem: (words) {
                  if (mounted) setState(() => _problem = words);
                },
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

/// The foot of a page that edits something saved.
class SaveAndDelete extends StatelessWidget {
  const SaveAndDelete({
    super.key,
    required this.problem,
    required this.onSave,
    required this.onDelete,
  });

  final String? problem;
  final VoidCallback? onSave;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ProblemWords(problem),
      RsButton('Save', wide: true, onTap: onSave),
      const SizedBox(height: Space.s4),
      Center(
        heightFactor: 1,
        child: RsHoldButton('Hold to delete', onHeld: onDelete),
      ),
    ],
  );
}

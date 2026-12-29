import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../map/offline/map_offer.dart';
import '../records.dart';
import 'parts.dart';
import 'people_providers.dart';
import 'person_form.dart';

/// Someone new. Only a name is needed; the rest waits behind a tap.
class AddPersonPage extends ConsumerWidget {
  const AddPersonPage({super.key, this.pin, this.restore});

  final ({double latitude, double longitude})? pin;

  /// The id of a Do not call person who is being brought back.
  final String? restore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = restore;
    if (id == null) return _Add(pin: pin);
    final state = ref.watch(personProvider(id));
    final person = state.value;
    // Once restored they are active, while this page is closing.
    if (person == null) return Waiting(state: state, close: true);
    return _Add(pin: pin, restore: person);
  }
}

class _Add extends ConsumerStatefulWidget {
  const _Add({this.pin, this.restore});

  final ({double latitude, double longitude})? pin;
  final PersonWithVisits? restore;

  @override
  ConsumerState<_Add> createState() => _AddState();
}

class _AddState extends ConsumerState<_Add> {
  late final PersonForm _form;
  late final Unsaved _unsaved = ref.read(unsavedProvider);
  late final _page = 'add ${widget.restore?.summary.id ?? ''}';
  var _saving = false;
  var _left = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    _form =
        _unsaved.take<PersonForm>(_page) ??
        PersonForm(original: widget.restore?.details);
    if (widget.pin != null) _form.pin = widget.pin;
  }

  @override
  void dispose() {
    if (_changed()) {
      _unsaved.keep(_page, _form);
    } else {
      _form.dispose();
    }
    super.dispose();
  }

  void _more() => setState(() {
    _form
      ..full = true
      ..firstMet ??= ref.read(clockProvider)();
  });

  Future<void> _save() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _problem = null;
    });
    final restore = widget.restore?.summary.id;
    try {
      final records = await ref.read(localRecordsProvider.future);
      final id = await records.savePerson(
        _form.details(),
        id: restore,
        restore: restore != null,
        stage: _form.stage,
        picture: _form.picture,
      );
      if (!mounted) return;
      unawaited(
        offerMap(
          GoRouter.of(context),
          ProviderScope.containerOf(context, listen: false),
          [?_form.pin],
        ),
      );
      if (restore != null && context.canPop()) {
        context.pop();
      } else {
        context.pushReplacement(Routes.person(id));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _problem = saveProblemWords(error);
      });
    }
  }

  // Someone who opens the page and changes their mind is not asked.
  bool _changed() => !_saving && !_left && _form.isChanged && _typed;
  bool get _typed =>
      _form.name.text.trim().isNotEmpty ||
      _form.place.text.trim().isNotEmpty ||
      _form.phone.text.trim().isNotEmpty ||
      _form.picture != null;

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
              const LargeTitle('New study'),
              const SizedBox(height: 24),
              PersonFields(
                form: _form,
                editing: false,
                onChanged: () {
                  if (mounted) setState(() {});
                },
                onProblem: (words) {
                  if (mounted) setState(() => _problem = words);
                },
              ),
              if (!_form.full) ...[
                const SizedBox(height: Space.s8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RsWordButton('Add more details', onTap: _more),
                ),
              ],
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

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/person_records.dart';
import '../../core/device/outside.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../records.dart';
import 'parts.dart';

/// One item of one visit: its title, and what was covered from it.
class ItemPage extends ConsumerStatefulWidget {
  const ItemPage(this.item, {super.key});

  final VisitItem item;

  @override
  ConsumerState<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends ConsumerState<ItemPage> {
  late final _title = TextEditingController(text: widget.item.title);
  late final _covered = TextEditingController(text: widget.item.covered);
  late final Unsaved _unsaved = ref.read(unsavedProvider);
  late final _page = 'item ${widget.item.id}';
  var _saving = false;
  var _left = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    if (_unsaved.take<(String, String)>(_page) case (
      final title,
      final covered,
    )) {
      _title.text = title;
      _covered.text = covered;
    }
  }

  @override
  void dispose() {
    if (_changed()) _unsaved.keep(_page, (_title.text, _covered.text));
    _title.dispose();
    _covered.dispose();
    super.dispose();
  }

  bool _changed() =>
      !_saving &&
      !_left &&
      (_title.text != widget.item.title ||
          _covered.text != (widget.item.covered ?? ''));

  Future<void> _run(Future<void> Function(DriftRecords records) change) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      await change(await ref.read(localRecordsProvider.future));
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _problem = saveProblemWords(error);
      });
    }
  }

  Future<void> _takeOff() async {
    // Only words that would be lost are worth a question.
    if (widget.item.covered != null) {
      final sure = await askFirst(
        context,
        title: 'Take this off the visit?',
        body: 'What you covered is deleted too.',
        yes: 'Take off',
        danger: true,
      );
      if (!sure || !mounted) return;
    }
    await _run((records) => records.removeItem(widget.item.id));
  }

  Future<void> _open(String link) async {
    if (await ref.read(openOutsideProvider)(Uri.parse(link)) || !mounted) {
      return;
    }
    setState(() => _problem = 'No app here can open this link.');
  }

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
              LargeTitle(widget.item.title),
              const SizedBox(height: 24),
              RsNoteField(label: 'What you covered', controller: _covered),
              const SizedBox(height: 24),
              RsNoteField(label: 'Title', controller: _title),
              if (widget.item.link case final link?) ...[
                const SizedBox(height: Space.s12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: RsWordButton('Open link', onTap: () => _open(link)),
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
          RsButton(
            'Save',
            wide: true,
            onTap: _saving
                ? null
                : () => _run(
                    (records) => records.changeItem(
                      widget.item.id,
                      title: _title.text,
                      covered: _covered.text,
                    ),
                  ),
          ),
          const SizedBox(height: Space.s4),
          Center(
            heightFactor: 1,
            child: RsWordButton('Take off this visit', onTap: _takeOff),
          ),
        ],
      ),
    ),
  );
}

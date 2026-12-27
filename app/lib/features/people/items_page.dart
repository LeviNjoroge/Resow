import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/person_records.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_toast.dart';
import '../records.dart';
import '../when.dart';
import 'item_page.dart';
import 'parts.dart';
import 'people_providers.dart';
import 'person_words.dart';

/// What was left or shown at one visit. Each change is stored at once.
class ItemsPage extends ConsumerStatefulWidget {
  const ItemsPage({super.key, required this.personId, required this.visitId});

  final String personId;
  final String visitId;

  @override
  ConsumerState<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends ConsumerState<ItemsPage> {
  final _typed = TextEditingController();
  late final Unsaved _unsaved = ref.read(unsavedProvider);
  late final _page = 'items ${widget.visitId}';
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _typed.text = _unsaved.take<String>(_page) ?? '';
  }

  @override
  void dispose() {
    if (_typed.text.trim().isNotEmpty) _unsaved.keep(_page, _typed.text);
    _typed.dispose();
    super.dispose();
  }

  Future<bool> _change(Future<void> Function(DriftRecords) change) async {
    if (_saving) return false;
    _saving = true;
    final toasts = ref.read(toastProvider.notifier);
    final records = await ref.read(localRecordsProvider.future);
    final done = await stored(toasts, () => change(records));
    _saving = false;
    return done;
  }

  Future<void> _add() async {
    final typed = _typed.text;
    if (typed.trim().isEmpty) return;
    final done = await _change((r) => r.addItem(widget.visitId, typed));
    if (done && mounted) _typed.clear();
  }

  @override
  Widget build(BuildContext context) {
    final when = When.of(context, ref.watch(clockProvider)());
    final state = ref.watch(itemsProvider(widget.visitId));
    final items = state.value;
    if (items == null) return Waiting(state: state);
    final past =
        ref
            .watch(
              pastItemsProvider((
                personId: widget.personId,
                visitId: widget.visitId,
              )),
            )
            .value ??
        const <PastItem>[];
    return RsPage(
      tools: (
        RsTool(
          Glyph.chevronLeft,
          name: 'Back',
          onTap: () => backToPeople(context),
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
              const LargeTitle('Left or shown'),
              const SizedBox(height: 24),
              RsNoteField(
                label: 'Add a title or paste a link',
                controller: _typed,
                keyboard: TextInputType.text,
                onDone: _add,
              ),
              ListenableBuilder(
                listenable: _typed,
                builder: (context, _) => _typed.text.trim().isEmpty
                    ? const SizedBox.shrink()
                    : Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: RsWordButton('Add', onTap: _add),
                      ),
              ),
              const SizedBox(height: Space.s12),
            ],
          ),
        ),
        SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, i) {
            final item = items[i];
            return RsListRow(
              name: item.title,
              line: item.covered ?? 'Add what you covered',
              onTap: () =>
                  Navigator.of(context)
                      .push(risingRoute<void>(context, (_) => ItemPage(item))),
            );
          },
        ),
        if (past.isNotEmpty)
          const SliverPadding(
            padding: EdgeInsets.only(top: Space.s20, bottom: Space.s8),
            sliver: SliverToBoxAdapter(child: Heading('Used before')),
          ),
        SliverList.builder(
          itemCount: past.length,
          itemBuilder: (context, i) {
            final item = past[i];
            return RsListRow(
              name: item.title,
              line: _lastUse(item, when),
              onTap: () =>
                  _change((r) => r.useItem(widget.visitId, item.itemId)),
            );
          },
        ),
      ],
    );
  }

  /// Where this person stopped in it, or else when it was last used at all.
  String _lastUse(PastItem item, When when) =>
      switch ((item.coveredHere, item.lastUsed)) {
        (final covered?, _) => 'Last time: $covered',
        (_, final used?) => 'Last used ${when.day(used)}',
        _ => 'Not used yet',
      };
}

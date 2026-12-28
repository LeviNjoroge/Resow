import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/models.dart';
import '../../core/data/person_records.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../people/item_parts.dart';
import '../people/people_providers.dart';
import '../records.dart';
import '../when.dart';

/// What was left or shown at a visit that is not saved yet. Each change goes
/// to Log visit at once, which keeps it as part of the draft.
class DraftItemsPage extends ConsumerStatefulWidget {
  const DraftItemsPage({
    super.key,
    required this.personId,
    required this.items,
    required this.onChanged,
  });

  final String personId;
  final List<Item> items;
  final void Function(List<Item> items) onChanged;

  @override
  ConsumerState<DraftItemsPage> createState() => _DraftItemsPageState();
}

class _DraftItemsPageState extends ConsumerState<DraftItemsPage> {
  final _typed = TextEditingController();
  late var _items = widget.items;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _change(List<Item> items) {
    setState(() => _items = items);
    widget.onChanged(items);
  }

  bool _has(Item item) => _items.any((other) => isSameItem(other, item));

  void _add() {
    final item = readItem(_typed.text);
    if (item.title.isEmpty) return;
    if (!_has(item)) _change([..._items, item]);
    _typed.clear();
  }

  @override
  Widget build(BuildContext context) {
    final when = When.of(context, ref.watch(clockProvider)());
    final past =
        ref
            .watch(
              pastItemsProvider((personId: widget.personId, visitId: null)),
            )
            .value ??
        const <PastItem>[];
    return PopScope(
      // Words typed without tapping Add were meant for the visit too.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _add();
      },
      child: RsPage(
        tools: (
          RsTool(
            Glyph.chevronLeft,
            name: 'Back',
            onTap: () => Navigator.of(context).pop(),
          ),
          null,
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: Space.s4),
                const LargeTitle('Left or shown'),
                const SizedBox(height: 24),
                AddItem(controller: _typed, onAdd: _add),
                const SizedBox(height: Space.s12),
              ],
            ),
          ),
          SliverList.builder(
            itemCount: _items.length,
            itemBuilder: (context, i) => RsListRow(
              name: _items[i].title,
              line: 'Take off',
              onTap: () => _change([..._items]..removeAt(i)),
            ),
          ),
          ...usedBefore(
            [
              for (final item in past)
                if (!_has((title: item.title, link: item.link))) item,
            ],
            when,
            onUse: (item) =>
                _change([..._items, (title: item.title, link: item.link)]),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../../core/data/person_records.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_rows.dart';
import '../when.dart';
import 'parts.dart';
import 'person_words.dart';

/// Where a title is typed or a link pasted. Add appears with the first word.
class AddItem extends StatelessWidget {
  const AddItem({super.key, required this.controller, required this.onAdd});

  final TextEditingController controller;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RsNoteField(
        label: 'Add a title or paste a link',
        controller: controller,
        keyboard: TextInputType.text,
        onDone: onAdd,
      ),
      ListenableBuilder(
        listenable: controller,
        builder: (context, _) => controller.text.trim().isEmpty
            ? const SizedBox.shrink()
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: RsWordButton('Add', onTap: onAdd),
              ),
      ),
    ],
  );
}

/// What was used at earlier visits, to use again with one tap.
List<Widget> usedBefore(
  List<PastItem> past,
  When when, {
  required void Function(PastItem item) onUse,
}) => [
  if (past.isNotEmpty)
    const SliverPadding(
      padding: EdgeInsets.only(top: Space.s20, bottom: Space.s8),
      sliver: SliverToBoxAdapter(child: Heading('Used before')),
    ),
  SliverList.builder(
    itemCount: past.length,
    itemBuilder: (context, i) => RsListRow(
      name: past[i].title,
      line: _lastUse(past[i], when),
      onTap: () => onUse(past[i]),
    ),
  ),
];

/// Where this person stopped in it, or else when it was last used at all.
String _lastUse(PastItem item, When when) =>
    switch ((item.coveredHere, item.lastUsed)) {
      (final covered?, _) => 'Last time: $covered',
      (_, final used?) => 'Last used ${when.day(used)}',
      _ => 'Not used yet',
    };

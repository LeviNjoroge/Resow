import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/sharing.dart';
import '../../core/short_name.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_sheet.dart';
import '../counting.dart';
import '../records.dart';

/// How long the reader visits a friend's people.
class HowLong extends ConsumerStatefulWidget {
  const HowLong({
    super.key,
    required this.people,
    required this.friend,
    required this.onSaved,
    required this.onClose,
  });

  final List<({String id, String name})> people;
  final String friend;
  final VoidCallback onSaved;
  final VoidCallback onClose;

  @override
  ConsumerState<HowLong> createState() => _HowLongState();
}

class _HowLongState extends ConsumerState<HowLong> {
  var _length = CoverLength.weeks;
  final _numbers = {CoverLength.visits: 3, CoverLength.weeks: 4};
  String? _problem;

  String _words(CoverLength length) => switch (length) {
    CoverLength.visits => count(_numbers[length]!, 'visit'),
    CoverLength.weeks => count(_numbers[length]!, 'week'),
    CoverLength.untilChanged => 'Until I change it',
    CoverLength.untilOwnerReturns => 'Until ${widget.friend} returns',
  };

  Future<void> _pickNumber() async {
    final length = _length;
    final word = length == CoverLength.visits ? 'visit' : 'week';
    final picked = await showRsSheet<int>(
      context,
      title: 'How many ${word}s?',
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
        child: Column(
          children: [
            for (var n = 1; n <= 12; n++)
              RsChoiceRow(
                label: count(n, word),
                chosen: n == _numbers[length],
                onTap: () => Navigator.of(context).pop(n),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _numbers[length] = picked);
  }

  Future<void> _save() async {
    try {
      final records = await ref.read(localRecordsProvider.future);
      await records.setCoverEnd(
        [for (final p in widget.people) p.id],
        (length: _length, value: _numbers[_length]),
      );
      if (mounted) widget.onSaved();
    } on Object {
      if (mounted) {
        setState(() => _problem = 'That could not be saved. Try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => RsPage(
    tools: backTool(context, name: 'Close', close: true, onTap: widget.onClose),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RsHead(
              'How long will you visit '
              '${listed([for (final p in widget.people) shortName(p.name)])}?',
            ),
            const SizedBox(height: Space.s16),
            for (final length in CoverLength.values)
              RsChoiceRow(
                label: _words(length),
                chosen: length == _length,
                onTap: () => setState(() => _length = length),
              ),
            if (_numbers.containsKey(_length)) ...[
              const SizedBox(height: Space.s8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: RsWordButton('Change the number', onTap: _pickNumber),
              ),
            ],
            if (_problem != null) RsAlert(_problem!),
          ],
        ),
      ),
    ],
    bottom: RsButton('Save', wide: true, onTap: _save),
  );
}

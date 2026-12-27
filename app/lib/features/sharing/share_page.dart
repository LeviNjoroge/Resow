import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/data/sharing.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_tick.dart';
import '../counting.dart';
import '../records.dart';
import 'link_ready.dart';
import 'share_parts.dart';
import 'sharing.dart';

/// Sends a friend a copy of one person.
class SharePage extends ConsumerStatefulWidget {
  const SharePage({super.key, required this.personId});

  final String personId;

  @override
  ConsumerState<SharePage> createState() => _SharePageState();
}

class _SharePageState extends ConsumerState<SharePage> with MakesLink {
  // Notes are the most private, so they are never chosen for the reader.
  final _parts = {SharePart.phone, SharePart.nextVisit};
  var _agreed = false;
  List<OpenShare> _earlier = const [];
  String? _cancelWords;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final records = await ref.read(localRecordsProvider.future);
      final unsent = await records.unsent(widget.personId);
      final earlier = await records.openShares(widget.personId);
      if (!mounted) return;
      setState(() {
        _earlier = earlier;
        if (unsent?['parts'] case final List<Object?> parts) {
          _parts
            ..clear()
            ..addAll(SharePart.values.where((p) => parts.contains(p.name)));
        }
      });
    } on Object {
      // The usual choices are shown instead.
    }
  }

  void _toggle(SharePart part) => setState(() {
    if (!_parts.remove(part)) _parts.add(part);
    // They agreed to something else.
    _agreed = false;
  });

  Future<void> _cancelEarlier() async {
    try {
      for (final share in _earlier) {
        await ref
            .read(sharingProvider)!
            .cancel(share.serverId, share.manageToken);
      }
      _earlier = const [];
      _cancelWords = 'The earlier link no longer works.';
    } on Object {
      _cancelWords =
          'The earlier link could not be cancelled, so it still works. Try '
          'again when you’re connected.';
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (made case final link?) return LinkReady(link);
    final person = ref.watch(sharedPersonProvider(widget.personId)).value;
    if (person == null || person.summary.status == PersonStatus.doNotCall) {
      return RsPage(
        tools: backTool(context, name: 'Close', close: true),
        slivers: const [],
      );
    }
    final who = firstName(person.summary.name);
    final offered = [
      if (person.details.phone != null) (SharePart.phone, 'Phone'),
      if (person.summary.due != null) (SharePart.nextVisit, 'Next visit'),
      if (person.visits.isNotEmpty) (SharePart.notes, 'Notes from visits'),
    ];
    final parts = _parts.intersection({for (final (part, _) in offered) part});
    return RsPage(
      tools: backTool(context, name: 'Close', close: true),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RsHead('Share $who'),
              const SizedBox(height: Space.s16),
              const RsChoiceRow(
                label: 'Name and place',
                chosen: true,
                onTap: null,
              ),
              for (final (part, label) in offered)
                RsChoiceRow(
                  label: label,
                  chosen: _parts.contains(part),
                  onTap: () => _toggle(part),
                ),
              if (ref.watch(sharingProvider) != null) ...[
                const SizedBox(height: Space.s20),
                SenderField(name),
                if (_earlier.isNotEmpty)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: RsWordButton(
                      'Cancel earlier link',
                      onTap: _cancelEarlier,
                    ),
                  ),
                if (_cancelWords != null) RsAlert(_cancelWords!),
              ],
            ],
          ),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ref.watch(sharingProvider) != null) ...[
            RsTick(
              '$who agreed that I can share these details.',
              ticked: _agreed,
              onChanged: (now) => setState(() => _agreed = now),
            ),
            const SizedBox(height: Space.s12),
          ],
          ...createLink(
            ready: _agreed,
            onTap: () => make(
              (records) => records.packShare(widget.personId, parts),
              screen: widget.personId,
              choices: {
                'parts': [for (final part in parts) part.name],
              },
            ),
          ),
        ],
      ),
    );
  }
}

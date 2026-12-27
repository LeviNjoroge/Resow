import 'dart:async';

import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/routing/routes.dart';
import '../../core/short_name.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_tick.dart';
import '../counting.dart';
import '../records.dart';
import 'link_ready.dart';
import 'share_parts.dart';
import 'sharing.dart';

/// Lets a friend visit some people for a while.
class HandOverPage extends ConsumerStatefulWidget {
  const HandOverPage({super.key, this.personId});

  final String? personId;

  @override
  ConsumerState<HandOverPage> createState() => _HandOverPageState();
}

class _HandOverPageState extends ConsumerState<HandOverPage> with MakesLink {
  final _friend = TextEditingController();
  late final _chosen = {?widget.personId};
  List<PersonSummary>? _people;
  var _agreed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _friend.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final records = await ref.read(localRecordsProvider.future);
      final everyone = await records.watchPeople().first;
      final unsent = await records.unsent('hand-over');
      if (!mounted) return;
      setState(() {
        // A friend's person goes back to that friend, not on to another.
        _people = [
          for (final p in everyone)
            if (p.status == PersonStatus.active && p.coveringFor == null) p,
        ];
        if (unsent?['people'] case final List<Object?> ids
            when widget.personId == null || ids.contains(widget.personId)) {
          _chosen.addAll(ids.cast());
          _friend.text = unsent!['friend'] as String? ?? '';
        }
        _chosen.retainAll({for (final p in _people!) p.id});
      });
    } on Object {
      if (mounted) setState(() => _people = const []);
    }
  }

  void _toggle(String id) => setState(() {
    if (!_chosen.remove(id)) _chosen.add(id);
    // The tick names them, so it starts again.
    _agreed = false;
  });

  Future<void> _sent() async {
    final records = await ref.read(localRecordsProvider.future);
    await records.markHandedOver([
      for (final p in _people!)
        if (_chosen.contains(p.id)) p.id,
    ], friend: _friend.text);
    if (mounted) context.pushReplacement(Routes.withFriends);
  }

  @override
  Widget build(BuildContext context) {
    final people = _people ?? const <PersonSummary>[];
    final names = [
      for (final p in people)
        if (_chosen.contains(p.id)) shortName(p.name),
    ];
    if (made case final link?) {
      return LinkReady(
        link,
        sentMeans: names.length == 1
            ? '${names.single} will turn grey here, and the reminders stop.'
            : '${listed(names)} will turn grey here, and their reminders stop.',
        onSent: _sent,
      );
    }
    final on = ref.watch(sharingProvider) != null;
    return RsPage(
      tools: backTool(context, name: 'Close', close: true),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: Space.s16),
            child: RsHead(
              'Hand over',
              line: _people != null && people.isEmpty
                  ? 'There is nobody here to hand over.'
                  : null,
            ),
          ),
        ),
        SliverList.builder(
          itemCount: people.length,
          itemBuilder: (context, i) => RsChoiceRow(
            label: people[i].name,
            chosen: _chosen.contains(people[i].id),
            onTap: () => _toggle(people[i].id),
          ),
        ),
        if (on && people.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: Space.s20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RsNoteField(
                    label: 'Friend’s name',
                    controller: _friend,
                    keyboard: TextInputType.name,
                    capitals: TextCapitalization.words,
                  ),
                  const SizedBox(height: Space.s20),
                  SenderField(name),
                  const SizedBox(height: Space.s20),
                  const RsText(
                    'Their details, notes and next visit go along. Photos and '
                    'voice notes stay here.',
                    tone: Tone.soft,
                  ),
                ],
              ),
            ),
          ),
      ],
      bottom: _people != null && people.isEmpty
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...createLink(
                  tick: names.isEmpty
                      ? null
                      : RsTick(
                          '${listed(names)} agreed that I can share these '
                          'details.',
                          ticked: _agreed,
                          onChanged: (now) => setState(() => _agreed = now),
                        ),
                  ready: _agreed && names.isNotEmpty,
                  onTap: () => make(
                    (records) => records.packHandover(_chosen.toList()),
                    screen: 'hand-over',
                    choices: {
                      'people': _chosen.toList(),
                      'friend': _friend.text,
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

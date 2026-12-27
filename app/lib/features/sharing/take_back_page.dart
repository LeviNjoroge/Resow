import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/sharing.dart';
import '../../core/routing/routes.dart';
import '../../core/short_name.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_toast.dart';
import '../people/person_picture.dart';
import '../records.dart';
import 'how_long.dart';
import 'share_parts.dart';
import 'sharing.dart';
import 'with_friends_page.dart';

/// Someone grey: with a friend, or a friend's person who is about to go.
class TakeBackPage extends ConsumerStatefulWidget {
  const TakeBackPage({super.key, required this.personId});

  final String personId;

  @override
  ConsumerState<TakeBackPage> createState() => _TakeBackPageState();
}

class _TakeBackPageState extends ConsumerState<TakeBackPage> {
  var _choosingLength = false;
  String? _problem;

  Future<void> _takeBack() async {
    try {
      final records = await ref.read(localRecordsProvider.future);
      final links = await records.openShares(widget.personId);
      await records.takeBack(widget.personId);
      await _cancel(links);
      if (mounted) context.pushReplacement(Routes.person(widget.personId));
    } on Object {
      if (mounted) {
        setState(
          () => _problem = 'That could not be saved. Nothing has changed.',
        );
      }
    }
  }

  /// Nobody should open the link any more. Without a connection it stays open
  /// until it expires, and the reader is told.
  Future<void> _cancel(List<OpenShare> links) async {
    final sharing = ref.read(sharingProvider);
    if (sharing == null) return;
    try {
      for (final link in links) {
        await sharing.cancel(link.serverId, link.manageToken);
      }
    } on Object {
      ref
          .read(toastProvider.notifier)
          .show(
            const Toast(
              'The link could not be cancelled, so it still works.',
              place: ToastPlace.page,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final away = ref.watch(awayProvider).value;
    final person = away?.where((p) => p.id == widget.personId).firstOrNull;
    if (person == null) {
      return RsPage(tools: backTool(context), slivers: const []);
    }
    if (_choosingLength) {
      return HowLong(
        people: [(id: person.id, name: person.name)],
        friend: person.friend ?? 'my friend',
        onSaved: () => context.pushReplacement(Routes.person(person.id)),
        onClose: () => setState(() => _choosingLength = false),
      );
    }
    return RsPage(
      tools: backTool(context),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: Space.s4),
              PersonPicture(person.avatar, size: 44),
              const SizedBox(height: Space.s4),
              RsHead(person.name, line: person.place),
              const SizedBox(height: Space.s32),
              ...person.mine ? _mine(person) : _friends(person),
              if (_problem != null) ...[
                const SizedBox(height: Space.s12),
                RsAlert(_problem!),
              ],
              const SizedBox(height: Space.s8),
              if (person.visits > 0)
                RsWordButton(
                  person.visits == 1
                      ? '1\u00A0visit'
                      : 'All ${person.visits}\u00A0visits',
                  onTap: () => context.push(Routes.visits(person.id)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _mine(AwayPerson person) => [
    RsText(awayWords(person), role: TextRole.title),
    const SizedBox(height: Space.s4),
    const RsText('There are no reminders for now.'),
    const SizedBox(height: Space.s20),
    RsButton('Take back', onTap: _takeBack),
  ];

  List<Widget> _friends(AwayPerson person) => [
    RsText(
      person.handedBack
          ? 'Handed back to ${person.friend ?? 'a friend'}'
          : 'Your time with ${shortName(person.name)} is over',
      role: TextRole.title,
    ),
    const SizedBox(height: Space.s4),
    RsText('This copy deletes itself on ${dayWords(person.goesOn!)}.'),
    const SizedBox(height: Space.s20),
    RsButton(
      person.handedBack ? 'Hand back again' : 'Hand back',
      onTap: () => context.push(Routes.handBack(person.id)),
    ),
    const SizedBox(height: Space.s4),
    RsWordButton(
      'Keep visiting',
      onTap: () => setState(() => _choosingLength = true),
    ),
  ];
}

import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/sharing.dart';
import '../../core/routing/routes.dart';
import '../../core/short_name.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_toast.dart';
import '../records.dart';
import 'how_long.dart';
import 'link_ready.dart';
import 'share_parts.dart';

final _coveredProvider = FutureProvider.autoDispose
    .family<CoveredPerson?, String>(
      (ref, id) async =>
          (await ref.watch(localRecordsProvider.future)).coveredPerson(id),
    );

/// Sends the visits made during a cover to the person's owner.
class HandBackPage extends ConsumerStatefulWidget {
  const HandBackPage({super.key, required this.personId});

  final String personId;

  @override
  ConsumerState<HandBackPage> createState() => _HandBackPageState();
}

class _HandBackPageState extends ConsumerState<HandBackPage> with MakesLink {
  var _choosingLength = false;

  Future<void> _sent(String friend) async {
    final records = await ref.read(localRecordsProvider.future);
    await records.markHandedBack(widget.personId);
    if (!mounted) return;
    ref.read(toastProvider.notifier).show(Toast('Handed back to $friend'));
    context.go(Routes.today);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(senderNameProvider, (_, now) {
      if (now.value case final saved? when name.text.isEmpty) name.text = saved;
    });
    final covered = ref.watch(_coveredProvider(widget.personId)).value;
    if (covered == null) {
      return RsPage(
        tools: backTool(context, name: 'Close', close: true),
        slivers: const [],
      );
    }
    final who = shortName(covered.name);
    if (made case final link?) {
      return LinkReady(
        link,
        cancel: 'Cancel',
        sentMeans:
            'Your copy of $who will turn grey here, and the reminders stop.',
        onSent: () => _sent(covered.friend),
      );
    }
    if (_choosingLength) {
      return HowLong(
        people: [(id: widget.personId, name: covered.name)],
        friend: covered.friend,
        onSaved: () => leave(context),
        onClose: () => setState(() => _choosingLength = false),
      );
    }
    return RsPage(
      tools: backTool(context, name: 'Close', close: true),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RsHead(
                'Hand $who back to ${covered.friend}',
                line: switch (covered.newVisits) {
                  0 => 'You have no new visits to send along.',
                  1 => 'Your visit goes along, with your name on it.',
                  final n => 'Your $n visits go along, with your name on them.',
                },
              ),
              const SizedBox(height: 24),
              RsNoteField(
                label: 'Your name',
                controller: name,
                keyboard: TextInputType.name,
                capitals: TextCapitalization.words,
              ),
              const SizedBox(height: 24),
              const RsText(
                'Your copy stays grey for 14 days, then deletes itself.',
                tone: Tone.soft,
              ),
              const SizedBox(height: Space.s8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: RsWordButton(
                  'Keep visiting',
                  onTap: () => setState(() => _choosingLength = true),
                ),
              ),
            ],
          ),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: createLink(
          ready: true,
          onTap: () => make((records) => records.packHandBack(widget.personId)),
        ),
      ),
    );
  }
}

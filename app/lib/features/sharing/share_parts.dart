import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/data/sharing.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_note_field.dart';
import '../records.dart';
import 'sharing.dart';

final awayProvider = StreamProvider.autoDispose<List<AwayPerson>>((ref) async* {
  final records = await ref.watch(localRecordsProvider.future);
  yield* records.watchAway();
});

final sharedPersonProvider = StreamProvider.autoDispose
    .family<PersonWithVisits?, String>((ref, id) async* {
      final records = await ref.watch(localRecordsProvider.future);
      yield* records.watchPerson(id);
    });

final senderNameProvider = FutureProvider.autoDispose<String>(
  (ref) async => (await ref.watch(localRecordsProvider.future)).senderName(),
);

const sharingOff =
    'Sharing isn’t switched on in this version of Resow yet. Nothing has '
    'changed.';

/// What the friend will see this phone's reader called. Asked the first time,
/// then a word that opens it again.
class SenderField extends ConsumerStatefulWidget {
  const SenderField(this.name, {super.key});

  final TextEditingController name;

  @override
  ConsumerState<SenderField> createState() => _SenderFieldState();
}

class _SenderFieldState extends ConsumerState<SenderField> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    ref.listen(senderNameProvider, (_, now) {
      if (now.value case final saved? when widget.name.text.isEmpty) {
        widget.name.text = saved;
      }
    });
    final saved = ref.watch(senderNameProvider).value;
    if (saved == null) return const SizedBox(width: double.infinity);
    if (saved.isNotEmpty && !_open) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: RsWordButton(
          'Change your name',
          onTap: () => setState(() => _open = true),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RsNoteField(
          label: 'Your name',
          controller: widget.name,
          keyboard: TextInputType.name,
          capitals: TextCapitalization.words,
        ),
        const SizedBox(height: Space.s8),
        const RsText('Your friend sees who the link is from.', tone: Tone.soft),
      ],
    );
  }
}

/// Makes a link and keeps track of how that is going.
mixin MakesLink<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  final name = TextEditingController();
  MadeLink? made;
  String? problem;
  var making = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  /// [screen] and [choices] are kept when it fails.
  Future<void> make(
    Future<SharePackage> Function(DriftRecords records) pack, {
    String? screen,
    Map<String, Object?>? choices,
  }) async {
    final sharing = ref.read(sharingProvider);
    if (sharing == null || making) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      making = true;
      problem = null;
    });
    try {
      final records = await ref.read(localRecordsProvider.future);
      await records.saveSenderName(name.text);
      if (screen != null) await records.keepUnsent(screen, choices);
      made = await sharing.send(await pack(records));
      if (screen != null) await records.keepUnsent(screen, null);
    } on Object catch (error) {
      problem = sharingWords(error);
    }
    if (mounted) setState(() => making = false);
  }

  /// What went wrong, the [tick] if there is one, and the button.
  List<Widget> createLink({
    Widget? tick,
    required bool ready,
    required VoidCallback onTap,
  }) => ref.watch(sharingProvider) == null
      ? [const RsText(sharingOff)]
      : [
          if (problem != null) ...[
            RsAlert(problem!),
            const SizedBox(height: Space.s12),
          ],
          if (tick != null) ...[tick, const SizedBox(height: Space.s12)],
          RsButton(
            making ? 'Making the link' : 'Create link',
            wide: true,
            off: !ready || making,
            onTap: onTap,
          ),
        ];
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/device/voice_player.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_sheet.dart';
import '../../core/widgets/rs_toast.dart';
import '../people/parts.dart';
import '../people/person_words.dart';
import '../records.dart';

/// Plays a stored recording, or deletes it with [onDelete].
Future<void> showVoiceSheet(
  BuildContext context, {
  required String media,
  required int seconds,
  required Future<void> Function(DriftRecords records) onDelete,
}) => showRsSheet<void>(
  context,
  title: 'Voice note, ${length(seconds)}',
  builder: (context) => _VoiceSheet(media: media, onDelete: onDelete),
);

class _VoiceSheet extends ConsumerStatefulWidget {
  const _VoiceSheet({required this.media, required this.onDelete});

  final String media;
  final Future<void> Function(DriftRecords records) onDelete;

  @override
  ConsumerState<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends ConsumerState<_VoiceSheet> {
  var _playing = false;
  String? _problem;

  /// Stops by itself when the sheet closes, because nothing listens any more.
  VoicePlayer get _player => ref.read(voicePlayerProvider);

  Future<void> _play() async {
    setState(() {
      _playing = true;
      _problem = null;
    });
    try {
      final records = await ref.read(localRecordsProvider.future);
      final bytes = await records.readMedia(widget.media);
      if (!mounted) return;
      await _player.play(
        bytes!,
        ending: widget.media.split('.').last,
        onDone: () {
          if (mounted) setState(() => _playing = false);
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _playing = false;
        _problem = 'This recording could not be played.';
      });
    }
  }

  Future<void> _stop() async {
    setState(() => _playing = false);
    await _player.stop();
  }

  Future<void> _delete() async {
    await _stop();
    if (!mounted) return;
    final sure = await askFirst(
      context,
      title: 'Delete this recording?',
      body: 'This cannot be undone.',
      yes: 'Delete',
      danger: true,
    );
    if (!sure || !mounted) return;
    final records = await ref.read(localRecordsProvider.future);
    final toasts = ref.read(toastProvider.notifier);
    if (await stored(toasts, () => widget.onDelete(records)) && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(voicePlayerProvider); // Keeps it alive while this is open.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        Space.s20,
        Space.s12,
        Space.s20,
        Space.s20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProblemWords(_problem),
          RsButton(_playing ? 'Stop' : 'Play', onTap: _playing ? _stop : _play),
          const SizedBox(height: Space.s4),
          RsWordButton('Delete recording', tone: Tone.danger, onTap: _delete),
        ],
      ),
    );
  }
}

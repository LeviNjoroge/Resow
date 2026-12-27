import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/crypto/backup_file.dart';
import '../../core/crypto/slow_key.dart';
import '../../core/data/backup.dart';
import '../../core/data/drift_records.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_progress.dart';
import '../counting.dart';
import '../more/more_page.dart';
import '../records.dart';
import '../when.dart';
import 'files.dart';

/// Tests use a quicker one.
final backupCostProvider = Provider<KeyCost>((ref) => KeyCost.backup);

const _shortest = 10;

class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  final _first = TextEditingController();
  final _again = TextEditingController();
  String? _problem;
  ({String words, double? done})? _working;
  ({String name, Uint8List bytes})? _file;
  var _saved = false;

  @override
  void dispose() {
    _first.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<void> _lock() async {
    if (_working != null) return;
    final passphrase = _first.text;
    final problem = passphrase.length < _shortest
        ? 'Use at least $_shortest letters. A few words you can remember work '
              'well.'
        : passphrase != _again.text
        ? 'The two are different. Type them again.'
        : null;
    setState(() => _problem = problem);
    if (problem != null) return;

    FocusManager.instance.primaryFocus?.unfocus();
    void show(String words, [double? done]) {
      if (mounted) setState(() => _working = (words: words, done: done));
    }

    show('Collecting your records');
    try {
      final records = await ref.read(localRecordsProvider.future);
      final content = await compute(
        encodeBackup,
        await records.collectBackup(),
      );
      show('Locking the file');
      final bytes = await lockBackup(
        content,
        passphrase,
        cost: ref.read(backupCostProvider),
        onProgress: (done) => show('Locking the file', done),
      );
      if (!mounted) return;
      final now = ref.read(clockProvider)();
      setState(
        () => _file = (
          name: 'resow-${now.day}-${months[now.month - 1].toLowerCase()}.resow',
          bytes: bytes,
        ),
      );
    } on BackupFileException {
      _problem =
          'Your pictures and recordings are too large for one backup. Delete '
          'some recordings, then try again.';
    } on Object {
      _problem =
          'The backup could not be made. Your records are as they were. Try '
          'again.';
    }
    if (mounted) setState(() => _working = null);
  }

  Future<void> _keep(Future<bool> Function(String, Uint8List) keep) async {
    final file = _file!;
    setState(() => _problem = null);
    try {
      if (!await keep(file.name, file.bytes)) return;
      _saved = true;
      final records = await ref.read(localRecordsProvider.future);
      await records.rememberBackup();
    } on Object {
      if (!_saved) {
        _problem =
            'The file was not saved. There may not be enough space there. Try '
            'another place.';
      }
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => RsPage(
    tools: backTool(context, name: 'Back to More'),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _file == null ? _ask() : _ready(_file!.name),
        ),
      ),
    ],
  );

  List<Widget> _ask() {
    final safety = ref.watch(safetyProvider).value;
    final last = lastBackup(safety?.lastBackup, ref.watch(clockProvider)());
    return [
      RsHead(
        'Back up',
        line: safety == null
            ? null
            : safety.lastBackup == null
            ? 'Never saved'
            : 'Last saved ${last.toLowerCase()}',
      ),
      const SizedBox(height: 24),
      const RsText(
        'Nobody can open this file without your passphrase, not even us. Write '
        'it somewhere safe.',
      ),
      const SizedBox(height: 24),
      RsNoteField(label: 'Passphrase', controller: _first, secret: true),
      const SizedBox(height: Space.s20),
      RsNoteField(
        label: 'Type it again',
        controller: _again,
        secret: true,
        onDone: _lock,
      ),
      if (_problem != null) ...[
        const SizedBox(height: Space.s12),
        RsAlert(_problem!),
      ],
      const SizedBox(height: Space.s32),
      if (_working case (:final words, :final done))
        RsProgress(words, done: done)
      else ...[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RsButton('Continue', onTap: _lock),
        ),
        const SizedBox(height: Space.s12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RsWordButton(
            'Import a backup',
            onTap: () => context.push(Routes.import),
          ),
        ),
      ],
    ];
  }

  List<Widget> _ready(String name) {
    final files = ref.watch(filesProvider);
    return [
      RsHead(
        _saved ? 'Your backup is saved' : 'Your backup is ready',
        line: name,
      ),
      const SizedBox(height: 24),
      const RsText(
        'Keep the file somewhere other than this device. You need your '
        'passphrase to open it.',
      ),
      if (_problem != null) ...[
        const SizedBox(height: Space.s12),
        RsAlert(_problem!),
      ],
      const SizedBox(height: 24),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: _saved
            ? RsButton('Done', onTap: () => leave(context))
            : RsButton('Save file', onTap: () => _keep(files.save)),
      ),
      const SizedBox(height: Space.s4),
      if (_saved)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RsWordButton(
            'Save another copy',
            onTap: () => _keep(files.save),
          ),
        ),
      if (files.canSend)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: RsWordButton(
            'Send to another app',
            onTap: () => _keep(files.send),
          ),
        ),
    ];
  }
}

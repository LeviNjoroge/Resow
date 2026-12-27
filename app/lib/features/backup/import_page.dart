import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/crypto/backup_file.dart';
import '../../core/data/backup.dart';
import '../../core/data/drift_records.dart';
import '../../core/data/models.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_progress.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_switch.dart';
import '../counting.dart';
import '../records.dart';
import '../web_app/web_host.dart';
import '../welcome/first_run.dart';
import '../when.dart';
import 'files.dart';

class ImportPage extends ConsumerStatefulWidget {
  const ImportPage({super.key});

  @override
  ConsumerState<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends ConsumerState<ImportPage> {
  final _passphrase = TextEditingController();
  PickedFile? _file;
  ({String words, double? done})? _working;
  String? _problem;
  ({BackupContent content, BackupSummary summary})? _opened;
  var _bringBack = false;
  ImportResult? _result;

  @override
  void dispose() {
    _passphrase.dispose();
    super.dispose();
  }

  void _show(String words, [double? done]) {
    if (mounted) setState(() => _working = (words: words, done: done));
  }

  Future<void> _pick() async {
    setState(() => _problem = null);
    try {
      final file = await ref.read(filesProvider).pick();
      if (file == null || !mounted) return;
      setState(() {
        _file = file;
        _opened = null;
      });
    } on Object {
      if (mounted) setState(() => _problem = 'That file did not open.');
    }
  }

  Future<void> _open() async {
    if (_working != null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _problem = null);
    _show('Opening the file');
    try {
      final bytes = await _file!.read();
      final content = await unlockBackup(
        bytes,
        _passphrase.text,
        onProgress: (done) => _show('Opening the file', done),
      );
      final backup = await compute(decodeBackup, content);
      final records = await ref.read(localRecordsProvider.future);
      final summary = await records.inspectBackup(backup);
      if (mounted) {
        setState(() => _opened = (content: backup, summary: summary));
      }
    } on Object catch (error) {
      _problem = _words(error);
    }
    if (mounted) setState(() => _working = null);
  }

  static const _newer =
      'This backup was made by a newer version of Resow. Update the app, then '
      'try again. Nothing has changed.';

  String _words(Object error) => switch (error) {
    BackupFileException(:final problem) => switch (problem) {
      BackupFileProblem.wrongPassphrase =>
        'That passphrase doesn’t open this backup. Nothing has changed.',
      BackupFileProblem.notABackup =>
        'This file is not a Resow backup. Nothing has changed.',
      BackupFileProblem.newerVersion => _newer,
      BackupFileProblem.damaged =>
        'This file is damaged or part of it is missing. Nothing has changed. '
            'Try another copy.',
      BackupFileProblem.tooLarge =>
        'This file is too large to be a Resow backup. Nothing has changed.',
    },
    BadBackup(newer: true) => _newer,
    BadBackup() =>
      'This backup holds something Resow does not know. Nothing has changed.',
    SaveFailed(problem: SaveProblem.storageFull) =>
      'This device is full, so nothing was imported. Nothing has changed. Free '
          'some space, then try again.',
    _ => 'The backup could not be imported. Nothing has changed. Try again.',
  };

  Future<void> _import({required bool replace}) async {
    final (:content, :summary) = _opened!;
    if (replace && summary.peopleHere > 0) {
      final web = ref.read(webHostProvider).isWeb;
      final people = count(summary.peopleHere, 'person', 'people');
      final sure = await askFirst(
        context,
        title:
            'Replace everything ${web ? 'in this browser' : 'on this phone'}?',
        body: summary.peopleHere == 1
            ? 'The person here and their visits will be deleted. This cannot be '
                  'undone.'
            : 'Your $people and their visits will be deleted. This cannot be '
                  'undone.',
        yes: 'Replace',
        danger: true,
      );
      if (!sure || !mounted) return;
    }
    setState(() => _problem = null);
    _show('Saving');
    try {
      final records = await ref.read(localRecordsProvider.future);
      final result = await records.importBackup(
        content,
        replace: replace,
        bringBack: _bringBack,
      );
      ref.read(firstRunProvider).finish();
      if (mounted) setState(() => _result = result);
    } on Object catch (error) {
      _problem = _words(error);
    }
    if (mounted) setState(() => _working = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_result case final result?) return _Done(result);
    final opened = _opened;
    final canChoose = opened != null && _working == null;
    return RsPage(
      tools: backTool(context),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RsHead(
                'Import',
                line: _file?.name ?? 'Choose the file you saved from Resow.',
              ),
              const SizedBox(height: 24),
              if (_file != null && opened == null)
                RsNoteField(
                  label: 'Passphrase',
                  controller: _passphrase,
                  secret: true,
                  onDone: _open,
                ),
              if (opened != null) ..._inside(opened.summary),
              if (_problem != null) ...[
                const SizedBox(height: Space.s12),
                RsAlert(_problem!),
              ],
              const SizedBox(height: 24),
              if (_working case (:final words, :final done))
                RsProgress(words, done: done)
              else if (opened == null)
                _next(),
            ],
          ),
        ),
      ],
      bottom: !canChoose
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RsButton(
                  'Add to what is here',
                  wide: true,
                  onTap: () => _import(replace: false),
                ),
                const SizedBox(height: Space.s4),
                RsWordButton(
                  'Replace everything',
                  onTap: () => _import(replace: true),
                ),
              ],
            ),
    );
  }

  Widget _next() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: _file == null
        ? [RsButton('Choose a file', onTap: _pick)]
        : [
            RsButton(_problem == null ? 'Open' : 'Try again', onTap: _open),
            const SizedBox(height: Space.s4),
            RsWordButton('Choose another file', onTap: _pick),
          ],
  );

  List<Widget> _inside(BackupSummary summary) => [
    RsText(
      [
        count(summary.people, 'person', 'people'),
        count(summary.visits, 'visit'),
        if (summary.recordings > 0) count(summary.recordings, 'recording'),
      ].join(', '),
    ),
    if (summary.heldBack > 0) ...[
      const SizedBox(height: Space.s12),
      RsText(
        'This backup includes ${count(summary.heldBack, 'person', 'people')} '
        'you deleted or marked Do not call.',
        tone: Tone.soft,
      ),
      const SizedBox(height: Space.s12),
      RsSwitch(
        name: summary.heldBack == 1 ? 'That person' : 'Those people',
        options: const ['Leave out', 'Bring back'],
        chosen: _bringBack ? 1 : 0,
        onChosen: _working != null
            ? null
            : (i) => setState(() => _bringBack = i == 1),
      ),
    ],
  ];
}

/// What came in, and any visit that is now there twice.
class _Done extends StatelessWidget {
  const _Done(this.result);

  final ImportResult result;

  @override
  Widget build(BuildContext context) {
    final twice = result.twiceEdited;
    return RsPage(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: Space.s48),
            child: RsHead(
              'Your backup is in',
              line: switch (result.newPeople) {
                0 => 'Everyone in it was here already.',
                final n => '${count(n, 'person', 'people')} added.',
              },
            ),
          ),
        ),
        if (twice.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24, bottom: Space.s8),
              child: RsText(
                twice.length == 1
                    ? 'One visit was changed here and in the backup. Both '
                          'versions are kept, so you can delete the one you do '
                          'not need.'
                    : 'Some visits were changed here and in the backup. Both '
                          'versions of each are kept, so you can delete the '
                          'ones you do not need.',
              ),
            ),
          ),
          SliverList.builder(
            itemCount: twice.length,
            itemBuilder: (context, i) {
              final day = twice[i].happenedAt.toLocal();
              return RsListRow(
                name: twice[i].name,
                line: '${day.day}\u00A0${months[day.month - 1]}',
                onTap: () => context.push(Routes.visits(twice[i].personId)),
              );
            },
          ),
        ],
        SliverPadding(
          padding: const EdgeInsets.only(top: Space.s32),
          sliver: SliverToBoxAdapter(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: RsButton(
                'See everyone',
                onTap: () => context.go(Routes.people),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

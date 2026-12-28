import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/models.dart';
import '../../core/data/person_records.dart';
import '../../core/data/records_repository.dart';
import '../../core/device/voice_recorder.dart';
import '../../core/reminders/reminder_ask.dart';
import '../../core/routing/routes.dart';
import '../../core/routing/transitions.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_rows.dart';
import '../../core/widgets/rs_switch.dart';
import '../../core/widgets/rs_toast.dart';
import '../people/people_providers.dart';
import '../people/person_words.dart';
import '../records.dart';
import '../when.dart';
import 'choose_when_page.dart';
import 'draft_items_page.dart';
import 'draft_keeper.dart';
import 'next_visit_sheet.dart';
import 'voice_button.dart';
import 'voice_sheet.dart';

/// Logging a visit, one-handed, while walking away.
class LogVisitPage extends ConsumerWidget {
  const LogVisitPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final about = ref.watch(logContextProvider(personId));
    final records = ref.watch(recordsProvider).value;
    if (about.value case final about? when records != null) {
      return _Form(about: about, records: records);
    }
    return RsPage(
      tools: (
        RsTool(Glyph.x, name: 'Close', onTap: () => leave(context)),
        null,
      ),
      slivers: [
        if (about.hasError)
          SliverToBoxAdapter(
            child: switch (ref.watch(recordsProblemProvider)) {
              (:final words, retry: true) => _Message(
                words,
                action: 'Try again',
                onTap: () => ref
                  ..invalidate(recordsProvider)
                  ..invalidate(logContextProvider(personId)),
              ),
              (:final words, retry: false) => _Message(
                words,
                action: 'Go to Today',
                onTap: () => context.go(Routes.today),
              ),
            },
          )
        else if (about.hasValue)
          SliverToBoxAdapter(
            child: _Message(
              'This study is no longer in your records.',
              action: 'Go to Today',
              onTap: () => context.go(Routes.today),
            ),
          ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {required this.action, required this.onTap});

  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.s4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RsText(text),
        const SizedBox(height: Space.s20),
        RsButton(action, onTap: onTap),
      ],
    ),
  );
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.about, required this.records});

  final LogContext about;
  final RecordsRepository records;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final TextEditingController _discussed;
  late final TextEditingController _topic;
  late final DraftKeeper _drafts;
  late final AppLifecycleListener _lifecycle;
  final _problemKey = GlobalKey();
  final _voice = GlobalKey<VoiceButtonState>();

  /// Recordings that could not be stored yet. Save tries again.
  final _unkept = <Recording>[];

  /// Null while the suggestion stands.
  LocalSlot? _next;
  var _decideLater = false;
  var _items = const <Item>[];
  var _outcome = VisitOutcome.met;
  var _saving = false;
  var _saved = false;
  var _draftWarned = false;
  String? _problem;

  LogContext get _about => widget.about;

  @override
  void initState() {
    super.initState();
    final draft = _about.draft ?? const VisitDraft();
    final now = ref.read(clockProvider)();
    final kept = draft.next;
    // A day chosen in an old draft may have passed.
    if (kept != null &&
        !kept.dayUtc.isBefore(DateTime.utc(now.year, now.month, now.day))) {
      _next = kept;
    }
    _decideLater = draft.decideLater;
    _items = draft.items;
    _discussed = TextEditingController(text: draft.discussed);
    _topic = TextEditingController(text: draft.nextTopic);
    var words = (_discussed.text, _topic.text);
    void typed() {
      // Controllers also report a moved cursor.
      if (words == (words = (_discussed.text, _topic.text))) return;
      _keepDraft();
    }

    _discussed.addListener(typed);
    _topic.addListener(typed);
    final records = widget.records, id = _about.personId;
    _drafts = DraftKeeper((draft) => records.saveDraft(id, draft));
    _lifecycle = AppLifecycleListener(onInactive: _drafts.flush);
  }

  @override
  void dispose() {
    if (!_saved) unawaited(_drafts.flush());
    _lifecycle.dispose();
    _discussed.dispose();
    _topic.dispose();
    super.dispose();
  }

  void _keepDraft() => _drafts.change(
    VisitDraft(
      discussed: _discussed.text,
      nextTopic: _topic.text,
      next: _next,
      decideLater: _decideLater,
      items: _items,
    ),
  );

  Future<void> _recorded(Recording recording) async {
    _unkept.add(recording);
    try {
      await _keepRecordings();
    } catch (error) {
      _showProblem(error is SaveFailed ? error.problem : SaveProblem.unknown);
    }
  }

  Future<void>? _keeping;

  /// Stores what was recorded, one at a time and never twice.
  Future<void> _keepRecordings() =>
      _keeping ??= _storeRecordings().whenComplete(() {
        _keeping = null;
      });

  Future<void> _storeRecordings() async {
    final records = widget.records;
    while (_unkept.isNotEmpty) {
      if (records is! DriftRecords) throw const SaveFailed(SaveProblem.unknown);
      final next = _unkept.first;
      await records.keepRecording(
        _about.personId,
        next.bytes,
        seconds: next.length.inSeconds,
        ending: next.ending,
      );
      _unkept.remove(next);
      if (mounted) setState(() {});
    }
  }

  Future<void> _close() async {
    if (_saving) return;
    await _voice.currentState?.finish();
    var kept = await _drafts.flush();
    try {
      await _keepRecordings();
    } catch (_) {
      kept = false;
    }
    if (!kept && !_draftWarned) {
      // Say so once. Closing again then means it.
      _draftWarned = true;
      _showProblem(SaveProblem.unknown);
      return;
    }
    if (mounted) leave(context);
  }

  void _showProblem(SaveProblem problem) {
    if (!mounted) return;
    setState(() {
      _problem = switch (problem) {
        SaveProblem.storageFull =>
          'This did not save because the phone is full. Your words are still '
              'here. Free some space, then try again.',
        SaveProblem.unknown =>
          'This did not save. Your words are still here. Try again.',
      };
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final place = _problemKey.currentContext;
      if (place != null && place.mounted) {
        Scrollable.ensureVisible(
          place,
          duration: Motion.of(place),
          curve: Motion.curve,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  /// Asks before saving. No, Back and tapping outside leave everything as is.
  Future<void> _askNotAtHome() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final kept = ref.read(draftRecordingsProvider(_about.personId)).value;
    final typed =
        '${_discussed.text}${_topic.text}'.trim().isNotEmpty ||
        _items.isNotEmpty ||
        (kept ?? const []).isNotEmpty;
    final yes = await askFirst(
      context,
      title: 'Log as not at home?',
      body:
          'This counts as today\u2019s visit. Plans for later days stay.'
          '${typed ? ' What you wrote or recorded stays here as a draft.' : ''}',
      yes: 'Not at home',
    );
    if (yes && mounted) await _save(VisitOutcome.notHome);
  }

  Future<void> _save(VisitOutcome outcome) async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _saving = true;
      _outcome = outcome;
      _problem = null;
    });
    final records = widget.records, id = _about.personId;
    final met = outcome == VisitOutcome.met;
    // Not at home keeps the draft, so it has to be stored first.
    if (!met) await _drafts.flush();
    await _drafts.pause();
    try {
      await _keepRecordings();
      final visitId = await records.logVisit(
        met
            ? NewVisit(
                personId: id,
                outcome: outcome,
                discussed: _discussed.text.trim(),
                nextTopic: _topic.text.trim(),
                next: _decideLater ? null : _next ?? _about.suggestedNext,
                items: _items,
              )
            : NewVisit(personId: id, outcome: outcome),
      );
      _saved = true;
      final misses = met || records is! DriftRecords
          ? null
          : await _misses(records, id);
      if (!mounted) return;
      final toasts = ref.read(toastProvider.notifier);
      final router = GoRouter.of(context);
      final navigator = Navigator.of(context, rootNavigator: true);
      leave(context);
      if (misses != null) {
        final when = When.of(navigator.context, ref.read(clockProvider)());
        final plan = await askFirst(
          navigator.context,
          title: 'Try ${shortName(misses.name)} at another time?',
          body: when.misses(misses),
          yes: 'Plan a visit',
          no: 'Not now',
        );
        if (plan) unawaited(router.push(Routes.planFor(id)));
      }
      final place = _placeOfToast(router);
      toasts.show(
        met
            ? Toast('Saved', place: place)
            : _notAtHome(toasts, router, records, visitId, id, place),
      );
      if (met && !_decideLater && navigator.mounted) {
        unawaited(
          offerReminders(
            router,
            ProviderScope.containerOf(navigator.context, listen: false),
          ),
        );
      }
    } on Object catch (error) {
      _saving = false;
      _outcome = VisitOutcome.met;
      _drafts.resume();
      _showProblem(error is SaveFailed ? error.problem : SaveProblem.unknown);
    }
  }

  /// The visit is stored, so a hint that cannot be read is only left out.
  static Future<Misses?> _misses(DriftRecords records, String id) async {
    try {
      return await records.missesInARow(id);
    } catch (_) {
      return null;
    }
  }

  /// Log visit opens from a tab, a person or a reminder. The message belongs
  /// where it leads back to.
  static ToastPlace _placeOfToast(GoRouter router) =>
      router.state.uri.path.startsWith('/person/')
      ? ToastPlace.page
      : ToastPlace.tabs;

  /// Undo puts the plan back and returns to where the slip was made. It has to
  /// work after this screen is gone, so it holds nothing from it.
  static Toast _notAtHome(
    ToastNotifier toasts,
    GoRouter router,
    RecordsRepository records,
    String visitId,
    String personId,
    ToastPlace place,
  ) {
    Future<void> undo() async {
      try {
        await records.undoLogVisit(visitId);
        unawaited(router.push(Routes.logVisit(personId)));
      } on Object {
        toasts.show(
          Toast('This was not undone. Try again.', place: place, onUndo: undo),
        );
      }
    }

    return Toast('Not at home', place: place, onUndo: undo);
  }

  Future<void> _chooseItems() => Navigator.of(context).push(
    risingRoute<void>(
      context,
      (_) => DraftItemsPage(
        personId: _about.personId,
        items: _items,
        onChanged: (items) {
          if (!mounted) return;
          setState(() => _items = items);
          _keepDraft();
        },
      ),
    ),
  );

  Future<void> _chooseNext() async {
    final when = When.of(context, ref.read(clockProvider)());
    final choice = await showNextVisitSheet(
      context,
      when: when,
      suggested: _about.suggestedNext,
      chosen: _next,
      decideLater: _decideLater,
    );
    if (!mounted) return;
    switch (choice) {
      case null:
        return;
      case NextVisitChoice.keep:
        _decideLater = false;
      case NextVisitChoice.suggested:
        _next = null;
        _decideLater = false;
      case NextVisitChoice.later:
        _next = null;
        _decideLater = true;
      case NextVisitChoice.another:
        final slot = await Navigator.of(context).push(
          risingRoute<LocalSlot>(
            context,
            (context) => ChooseWhenPage(
              name: _about.name,
              start: _next ?? _about.suggestedNext,
              now: when.now,
            ),
          ),
        );
        if (slot == null || !mounted) return;
        _next = slot == _about.suggestedNext ? null : slot;
        _decideLater = false;
    }
    setState(() {});
    _keepDraft();
  }

  @override
  Widget build(BuildContext context) {
    final when = When.of(context, ref.read(clockProvider)());
    final kept =
        ref.watch(draftRecordingsProvider(_about.personId)).value ?? const [];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: RsPage(
        tools: (
          RsTool(Glyph.x, name: 'Close and keep a draft', onTap: _close),
          VoiceButton(key: _voice, onRecorded: _recorded),
        ),
        toast: const ToastHost(ToastPlace.page),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: Space.s4),
                LargeTitle(_about.name),
                const SizedBox(height: 24),
                RsSwitch(
                  name: 'Did you meet?',
                  options: const ['Met', 'Not at home'],
                  chosen: _outcome.index,
                  onChosen: _saving
                      ? null
                      : (i) {
                          if (i == 1) _askNotAtHome();
                        },
                ),
                const SizedBox(height: Space.s32),
                RsNoteField(
                  label: 'What you talked about',
                  controller: _discussed,
                ),
                const SizedBox(height: 24),
                RsNoteField(label: 'For next time', controller: _topic),
                const SizedBox(height: Space.s20),
                RsSettingRow(
                  label: 'Next visit',
                  value: _decideLater
                      ? 'Decide later'
                      : when.planned(_next ?? _about.suggestedNext),
                  onTap: _saving ? null : _chooseNext,
                ),
                RsSettingRow(
                  label: 'Left or shown',
                  value: itemCount(_items.length),
                  onTap: _saving ? null : _chooseItems,
                ),
                for (final note in kept)
                  RsSettingRow(
                    label: 'Voice note',
                    value: length(note.seconds),
                    onTap: () => showVoiceSheet(
                      context,
                      media: note.media,
                      seconds: note.seconds,
                      onDelete: (records) => records.dropRecording(note.media),
                    ),
                  ),
                for (final note in _unkept)
                  RsSettingRow(
                    label: 'Voice note',
                    value: '${length(note.length.inSeconds)}, not stored yet',
                    onTap: null,
                  ),
              ],
            ),
          ),
        ],
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_problem case final problem?) ...[
              Semantics(
                key: _problemKey,
                container: true,
                liveRegion: true,
                child: RsText(problem),
              ),
              const SizedBox(height: Space.s16),
            ],
            RsButton(
              'Save',
              wide: true,
              onTap: _saving ? null : () => _save(VisitOutcome.met),
            ),
          ],
        ),
      ),
    );
  }
}

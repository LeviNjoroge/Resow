import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/crypto/share_box.dart';
import '../../core/data/drift_records.dart';
import '../../core/data/models.dart';
import '../../core/data/people_repository.dart';
import '../../core/data/sharing.dart';
import '../../core/routing/routes.dart';
import '../../core/short_name.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_toast.dart';
import '../counting.dart';
import '../records.dart';
import '../web_app/web_host.dart';
import '../when.dart';
import 'arrivals.dart';
import 'how_long.dart';
import 'link_ready.dart';
import 'relay.dart';
import 'share_link.dart';
import 'share_parts.dart';
import 'sharing.dart';

typedef _Accepted = List<({String id, String name, bool cover})>;

/// Opens a link from a friend. The link is taken from [arrivalsProvider] and
/// lives only as long as this page.
class AcceptPage extends ConsumerStatefulWidget {
  const AcceptPage({super.key});

  @override
  ConsumerState<AcceptPage> createState() => _AcceptPageState();
}

class _AcceptPageState extends ConsumerState<AcceptPage> {
  ShareLink? _link;

  /// The same for every try, so that a lost answer can be asked for again.
  final _claim = randomWord();
  ({String title, String line})? _stopped;
  String? _problem;
  var _busy = false;

  OpenedPackage? _opened;
  Map<String, Known> _known = const {};

  /// For a hand back: the visits that are not here yet.
  List<PastVisit> _new = const [];
  var _askTwice = false;
  _Accepted? _howLongFor;

  SharePackage get _package => _opened!.package;
  String get _sender => _package.from.isEmpty ? 'A friend' : _package.from;

  @override
  void initState() {
    super.initState();
    try {
      _link = ref.read(arrivalsProvider).take();
      if (_link == null) {
        _stopped = (
          title: 'There is no link to open',
          line:
              'Tap the link again, or copy it and use Paste a share link in '
              'More.',
        );
      }
    } on BadShareLink {
      _stopped = (
        title: 'Part of this link is missing',
        line: 'Copy the whole link and try again.',
      );
    }
  }

  Future<void> _work(Future<void> Function() work) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await work();
    } on LinkException catch (error) {
      _stopped = _whyLink(error.problem);
    } on RelayException catch (error) {
      if (error.problem == RelayProblem.notAvailable) {
        _stopped = (
          title: 'This link has expired or was cancelled',
          line: 'Ask for a new one.',
        );
      } else {
        _problem = error.problem == RelayProblem.offline
            ? 'You’re offline. Try again when you’re connected.'
            : sharingWords(error);
      }
    } on Object {
      _problem = 'That could not be saved. Nothing has changed. Try again.';
    }
    if (mounted) setState(() => _busy = false);
  }

  ({String title, String line}) _whyLink(LinkProblem problem) =>
      switch (problem) {
        LinkProblem.mine => (
          title: 'You made this link',
          line: 'Send it to your friend. It works only once.',
        ),
        LinkProblem.usedHere => (
          title: 'This link has already been used',
          line: 'Ask for a new one.',
        ),
        LinkProblem.unreadable => (
          title: 'This link could not be opened',
          line: 'Ask for a new one.',
        ),
      };

  Future<void> _open() => _work(() async {
    final opened = await ref.read(sharingProvider)!.open(_link!, _claim);
    final records = await ref.read(localRecordsProvider.future);
    final package = opened.package;
    if (package.kind == ShareKind.handBack) {
      final visits = await records.newInHandBack(package.people.first);
      if (visits == null) {
        _stopped = (
          title: '${shortName(package.people.first.name)} is not here now',
          line: 'There is nobody to add these visits to. Nothing has changed.',
        );
        return;
      }
      _new = visits;
    } else {
      _known = await records.knownIn(package);
      if (_known.values.every((k) => k == Known.doNotCall)) {
        // Never says who asked.
        _stopped = (
          title: 'This place is marked Do not call here',
          line: 'Nothing was added.',
        );
        return;
      }
    }
    _opened = opened;
  });

  Future<void> _accept({bool? keepBoth}) => _work(() async {
    if (keepBoth == null && _known.values.contains(Known.here)) {
      _askTwice = true;
      return;
    }
    final records = await ref.read(localRecordsProvider.future);
    final added = await records.acceptPackage(
      _package,
      keepBoth: keepBoth ?? false,
    );
    // Saved here first, and only then erased there.
    await ref.read(sharingProvider)!.collected(_opened!);
    final covers = [
      for (final p in added)
        if (p.cover) p,
    ];
    if (covers.isEmpty) return _finish(added);
    _howLongFor = covers;
  });

  Future<void> _merge() => _work(() async {
    final records = await ref.read(localRecordsProvider.future);
    await records.mergeHandBack(_package);
    await ref.read(sharingProvider)!.collected(_opened!);
    final person = _package.people.first;
    _finish([(id: person.id, name: person.name, cover: false)]);
  });

  void _finish(_Accepted added) {
    if (!mounted) return;
    ref
        .read(toastProvider.notifier)
        .show(const Toast('Saved', place: ToastPlace.page));
    if (added.length == 1) {
      context.pushReplacement(Routes.person(added.single.id));
    } else {
      context.go(Routes.people);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_howLongFor case final people?) {
      return HowLong(
        people: [for (final p in people) (id: p.id, name: p.name)],
        friend: _package.sender,
        onSaved: () => _finish(people),
        onClose: () => _finish(people),
      );
    }
    final host = ref.watch(webHostProvider);
    return RsPage(
      toast: const ToastHost(ToastPlace.page),
      slivers: [
        if (_stopped case (:final title, :final line))
          _moment(title, line, const [], leaving: 'Go to Today')
        else if (host.isIphone && !host.isInstalled)
          _sharedLink()
        else if (ref.watch(sharingProvider) == null)
          _moment(
            'This link can’t be opened yet',
            sharingOff,
            const [],
            leaving: 'Go to Today',
          )
        else if (_opened == null)
          _moment(
            'Someone shared a person with you',
            'Open the link to see who.',
            [_button('Open', _open)],
          )
        else if (_package.kind == ShareKind.handBack)
          _returned()
        else if (_askTwice)
          _twice()
        else
          _wantsToShare(),
      ],
    );
  }

  Widget _button(String label, VoidCallback onTap) =>
      RsButton(_busy ? 'One moment' : label, off: _busy, onTap: onTap);

  Widget _moment(
    String title,
    String line,
    List<Widget> buttons, {
    String leaving = 'No thanks',
  }) => RsMoment(
    title: title,
    line: line,
    children: [
      if (_problem != null) ...[
        const SizedBox(height: Space.s12),
        RsAlert(_problem!),
      ],
      const SizedBox(height: Space.s32),
      for (final button in buttons) ...[
        button,
        const SizedBox(height: Space.s8),
      ],
      RsWordButton(leaving, onTap: () => context.go(Routes.today)),
    ],
  );

  Widget _wantsToShare() {
    final names = [for (final p in _package.people) shortName(p.name)];
    final quiet = _known.values.where((k) => k == Known.doNotCall).length;
    return _moment(
      names.length == 1
          ? '$_sender wants to share ${names.single}’s details with you'
          : '$_sender wants to share the details of ${listed(names)} with you',
      [
        'Please look after them as you would your own notes.',
        if (quiet > 0)
          '${count(quiet, 'place')} marked Do not call here will be left out.',
      ].join(' '),
      [_button('Accept', _accept)],
    );
  }

  Widget _twice() {
    final here = [
      for (final p in _package.people)
        if (_known[p.id] == Known.here) shortName(p.name),
    ];
    return _moment(
      '${listed(here)} ${here.length == 1 ? 'is' : 'are'} already here',
      '$_sender sent newer details.',
      [
        _button(
          here.length == 1 ? 'Update ${here.single}' : 'Update them',
          () => _accept(keepBoth: false),
        ),
        RsWordButton('Keep both', onTap: () => _accept(keepBoth: true)),
      ],
    );
  }

  Widget _returned() {
    final who = shortName(_package.people.first.name);
    return _moment(
      '$_sender handed $who back',
      _new.isEmpty ? 'No new visits' : count(_new.length, 'new visit'),
      [
        for (final visit in _new) _VisitWords(visit, _package.sender),
        _button(_new.isEmpty ? 'Take back' : 'Add to $who', _merge),
      ],
    );
  }

  /// On iPhone a link opens in Safari, which has its own records. It has to be
  /// carried into the installed app by hand.
  Widget _sharedLink() => _moment(
    'Someone shared a person with you',
    'Open this link in Resow to see who.',
    [
      RsButton('Copy link', onTap: _copy),
      const SizedBox(height: Space.s8),
      const RsText('Open Resow from its icon'),
      const SizedBox(height: Space.s8),
      const RsText('Tap More, then Paste a share link'),
      RsWordButton(
        'I do not have Resow yet',
        onTap: () => context.go(Routes.install),
      ),
    ],
  );

  Future<void> _copy() async {
    await ref.read(linkSenderProvider).copy(_link!.address);
    ref
        .read(toastProvider.notifier)
        .show(const Toast('Link copied', place: ToastPlace.page));
  }
}

class _VisitWords extends StatelessWidget {
  const _VisitWords(this.visit, this.sender);

  final PastVisit visit;
  final String sender;

  @override
  Widget build(BuildContext context) {
    final day = visit.happenedAt.toLocal();
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RsText(
            '${day.day}\u00A0${months[day.month - 1]}, '
            'by ${visit.authorName ?? sender}',
          ),
          const SizedBox(height: Space.s4),
          RsText(
            visit.outcome == VisitOutcome.notHome
                ? 'Not at home'
                : visit.discussed ?? visit.nextTopic ?? 'Met',
            tone: Tone.soft,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/data/person_records.dart';
import '../../core/device/outside.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_ask.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_links.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_toast.dart';
import '../records.dart';
import '../when.dart';
import 'parts.dart';
import 'people_providers.dart';
import 'person_menu.dart';
import 'person_picture.dart';
import 'person_words.dart';
import 'seeds.dart';

/// What someone needs at the door, then what happened before.
class PersonPage extends ConsumerWidget {
  const PersonPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(personProvider(personId));
    final more = ref.watch(personMoreProvider(personId));
    if ((state.value, more.value) case (final person?, final more?)) {
      final page = _Page(
        person: person,
        more: more,
        when: When.of(context, ref.watch(clockProvider)()),
      );
      return person.summary.status == PersonStatus.doNotCall
          ? page.doNotCall(context, ref)
          : page.build(context, ref);
    }
    return Waiting(state: more.hasError ? more : state);
  }
}

/// Not a widget: only the parts of one page, sharing what they are about.
class _Page {
  const _Page({required this.person, required this.more, required this.when});

  final PersonWithVisits person;
  final PersonMore more;
  final When when;

  /// The latest visits, before "All 7 visits".
  static const _shown = 3;

  PersonSummary get _who => person.summary;
  PersonDetails get _details => person.details;
  String get _id => _who.id;
  bool get _active => _who.status == PersonStatus.active;

  RsTool _back(BuildContext context) => RsTool(
    Glyph.chevronLeft,
    name: 'Back to People',
    onTap: () => backToPeople(context),
  );

  Widget build(BuildContext context, WidgetRef ref) {
    final place = placeOf(_details);
    final voices = {
      for (final note in ref.watch(voiceNotesProvider(_id)).value ?? [])
        note.visitId: note.seconds,
    };
    final seeds = seedsOf(person.visits, more.studySince);
    // Visits are what matters while someone is visited, and wait behind a tap
    // when nobody is.
    final visits = _active
        ? person.visits.take(_shown).toList()
        : const <PastVisit>[];
    return RsPage(
      tools: (
        _back(context),
        _who.status == PersonStatus.handedOver
            ? null
            : RsTool(
                Glyph.ellipsis,
                name: 'More choices for ${shortName(_who.name)}',
                onTap: () => openPersonMenu(context, ref, _who),
              ),
      ),
      toast: const ToastHost(ToastPlace.page),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: Space.s4),
              PersonPicture(_who.avatar, large: true),
              const SizedBox(height: Space.s8),
              LargeTitle(_who.name),
              if (place.isNotEmpty) ...[
                const SizedBox(height: Space.s8),
                RsText(place, tone: Tone.soft),
              ],
              const SizedBox(height: Space.s32),
              ..._next(context, ref),
              if (seeds.isNotEmpty) ...[
                const SizedBox(height: Space.s32),
                SeedRow(seeds),
              ],
              const SizedBox(height: Space.s8),
            ],
          ),
        ),
        SliverList.builder(
          itemCount: visits.length,
          itemBuilder: (context, i) => VisitRow(
            visit: visits[i],
            when: when,
            voiceSeconds: voices[visits[i].id],
            onTap: () => context.push(Routes.visit(_id, visits[i].id)),
          ),
        ),
        if (person.visits.length > visits.length)
          SliverToBoxAdapter(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: RsWordButton(switch (person.visits.length) {
                1 => '1 visit',
                final all => 'All $all visits',
              }, onTap: () => context.push(Routes.visits(_id))),
            ),
          ),
      ],
    );
  }

  /// The next thing, then what can be done about it.
  List<Widget> _next(
    BuildContext context,
    WidgetRef ref,
  ) => switch (_who.status) {
    PersonStatus.doNotReturn => [
      const Heading('You stopped visiting'),
      const SizedBox(height: Space.s4),
      const RsText('The notes are still here. There are no reminders.'),
      const SizedBox(height: Space.s8),
      RsWordButton(
        'Start visiting again',
        onTap: () => _change(ref, (r) => r.undoDoNotReturn(_id)),
      ),
    ],
    PersonStatus.handedOver => [
      Heading('With ${more.friend ?? 'a friend'}'),
      const SizedBox(height: Space.s4),
      const RsText('There are no reminders for now.'),
      const SizedBox(height: Space.s20),
      RsButton('Take back', onTap: () => context.push(Routes.takeBack(_id))),
    ],
    _ => [
      Heading(when.due(_who)),
      for (final line in _pickUp()) ...[
        const SizedBox(height: Space.s4),
        RsText(line),
      ],
      const SizedBox(height: Space.s20),
      RsButton('Log visit', onTap: () => context.push(Routes.logVisit(_id))),
      const SizedBox(height: Space.s12),
      RsLinks(_links(context, ref)),
    ],
  };

  /// Where to go on: the lesson, then the words kept for next time. Without
  /// either, how far they got in what was left or shown.
  List<String> _pickUp() {
    final lesson = more.study == null ? '' : lessonWords(more.study!);
    final topic = person.visits
        .map((v) => v.nextTopic)
        .firstWhere((topic) => topic != null, orElse: () => null);
    return [
      if (lesson.isNotEmpty) lesson,
      ?topic,
      if (lesson.isEmpty && topic == null)
        if (more.lastShown case (:final title, :final covered))
          '$title: $covered',
    ];
  }

  List<(String, VoidCallback)> _links(BuildContext context, WidgetRef ref) {
    final phone = _details.phone, pin = _details.pin;
    final place = placeOf(_details);
    return [
      if (_who.due == null)
        ('Plan a visit', () => context.push(Routes.planFor(_id))),
      if (more.study != null)
        ('Lesson', () => context.push(Routes.lesson(_id))),
      if (phone != null) ...[
        ('Call', () => _outside(ref, callAddress(phone))),
        ('Message', () => _outside(ref, messageAddress(phone))),
      ],
      if (pin != null || place.isNotEmpty)
        (
          'Directions',
          () => _outside(ref, directionsAddress(pin: pin, place: place)),
        ),
      if (_who.coveringFor != null)
        ('Hand back', () => context.push(Routes.handBack(_id))),
    ];
  }

  Future<void> _outside(WidgetRef ref, Uri address) async {
    final toasts = ref.read(toastProvider.notifier);
    if (await ref.read(openOutsideProvider)(address)) return;
    toasts.show(
      const Toast('No app here can open this.', place: ToastPlace.page),
    );
  }

  Widget doNotCall(BuildContext context, WidgetRef ref) {
    final place = placeOf(_details);
    return RsPage(
      tools: (_back(context), null),
      toast: const ToastHost(ToastPlace.page),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: Space.s4),
              const LargeTitle('Do not call'),
              if (place.isNotEmpty) ...[
                const SizedBox(height: Space.s8),
                RsText(place, tone: Tone.soft),
              ],
              const SizedBox(height: 24),
              RsText(
                'Asked on ${when.day(more.changedAt)}. The notes are deleted.',
              ),
              const SizedBox(height: Space.s12),
              RsLinks([
                if (_details.pin != null)
                  ('Show on map', () => context.go(Routes.map)),
                ('Undo', () => context.push(Routes.addPerson(restore: _id))),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

Future<bool> _change(
  WidgetRef ref,
  Future<void> Function(DriftRecords records) change,
) async {
  final toasts = ref.read(toastProvider.notifier);
  final records = await ref.read(localRecordsProvider.future);
  return stored(toasts, () => change(records));
}

/// The three dots: what can be done with a person, and what it leads to.
Future<void> openPersonMenu(
  BuildContext context,
  WidgetRef ref,
  PersonSummary person,
) async {
  final choice = await showPersonMenu(context, person);
  if (choice == null || !context.mounted) return;
  final id = person.id;
  switch (choice) {
    case PersonChoice.edit:
      await context.push(Routes.editPerson(id));
    case PersonChoice.share:
      await context.push(Routes.share(id));
    case PersonChoice.handOver:
      await context.push(Routes.handOver(id));
    case PersonChoice.handBack:
      await context.push(Routes.handBack(id));
    case PersonChoice.doNotReturn:
      await _change(ref, (r) => r.markDoNotReturn(id));
    case PersonChoice.visitAgain:
      await _change(ref, (r) => r.undoDoNotReturn(id));
    case PersonChoice.doNotCall:
      final sure = await askFirst(
        context,
        title: 'Do not call',
        body:
            'This deletes ${shortName(person.name)}’s notes for good and '
            'keeps only the place, so nobody calls by mistake.',
        yes: 'Delete notes',
        danger: true,
      );
      if (sure) await _change(ref, (r) => r.markDoNotCall(id));
  }
}

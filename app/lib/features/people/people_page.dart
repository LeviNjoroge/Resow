import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/people_repository.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_person_row.dart';
import '../records.dart';
import '../when.dart';
import 'parts.dart';
import 'people_providers.dart';
import 'person_picture.dart';
import 'person_words.dart';

/// Everyone, in the order they are due.
class PeoplePage extends ConsumerWidget {
  const PeoplePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(peopleProvider(''));
    final all = people.value;
    void add() => context.push(Routes.addPerson());
    final some = all != null && all.isNotEmpty;
    return RsPage(
      tools: (
        Padding(
          padding: const EdgeInsets.only(left: Space.s12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Space.s48),
            child: const Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              heightFactor: 1,
              child: LargeTitle('Studies'),
            ),
          ),
        ),
        null,
      ),
      floating: some ? RsAddButton('Add study', onTap: add) : null,
      bottomEdge: some ? RsAddButton.room(context) : Space.s32,
      slivers: [
        if (people.hasError)
          _padded(_failed(ref))
        else if (all != null && all.isEmpty)
          _padded(NobodyYet(onAdd: add))
        else if (all != null) ...[
          SliverPadding(
            padding: const EdgeInsets.only(top: Space.s12),
            sliver: SliverToBoxAdapter(
              child: RsSearchButton(
                'Search',
                onTap: () => context.push(Routes.search),
              ),
            ),
          ),
          ..._list(context, ref, all),
        ],
      ],
    );
  }

  Widget _padded(Widget child) => SliverPadding(
    padding: const EdgeInsets.only(top: Space.s20),
    sliver: SliverToBoxAdapter(child: child),
  );

  Widget _failed(WidgetRef ref) {
    final problem = ref.watch(recordsProblemProvider);
    return Message(
      problem.words,
      action: problem.retry ? 'Try again' : null,
      onTap: () => ref.invalidate(recordsProvider),
    );
  }

  List<Widget> _list(
    BuildContext context,
    WidgetRef ref,
    List<PersonSummary> all,
  ) {
    final here = [
      for (final p in all)
        if (p.status != PersonStatus.handedOver) p,
    ];
    final away = all.length - here.length;
    return [
      SliverPadding(
        padding: const EdgeInsets.only(top: Space.s12),
        sliver: PeopleRows(here),
      ),
      if (away > 0)
        SliverPadding(
          padding: const EdgeInsets.only(top: Space.s12),
          sliver: SliverToBoxAdapter(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: RsWordButton(
                '$away with a friend',
                onTap: () => context.push(Routes.withFriends),
              ),
            ),
          ),
        ),
    ];
  }
}

/// People, one line each, built as they come into view.
class PeopleRows extends ConsumerWidget {
  const PeopleRows(this.people, {super.key, this.lineOf});

  final List<PersonSummary> people;

  /// The line under the name. The next visit, unless given.
  final String Function(PersonSummary person, When when)? lineOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final when = When.of(context, ref.watch(clockProvider)());
    return SliverList.builder(
      itemCount: people.length,
      itemBuilder: (context, i) {
        final person = people[i];
        return RsPersonRow(
          picture: person.status == PersonStatus.doNotCall
              ? const SizedBox.shrink()
              : PersonPicture(person.avatar),
          name: nameOf(person),
          nameTone: person.status == PersonStatus.active ? Tone.ink : Tone.soft,
          line: lineOf?.call(person, when) ?? when.line(person),
          onTap: () => context.push(Routes.person(person.id)),
        );
      },
    );
  }
}

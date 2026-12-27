import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/models.dart';
import '../../core/data/people_repository.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_person_row.dart';
import '../records.dart';
import '../records_problem.dart';
import '../when.dart';
import 'person_picture.dart';

/// Everyone who may be visited. The next to visit comes first.
final _peopleProvider = StreamProvider.autoDispose<List<PersonSummary>>((
  ref,
) async* {
  final records = await ref.watch(localRecordsProvider.future);
  yield* records.watchPeople().map(
    (all) =>
        all.where((p) => p.status == PersonStatus.active).toList()
          ..sort((a, b) {
            final (due, other) = (a.due, b.due);
            if (due != null && other != null) return due.compareTo(other);
            if (due != other) return due == null ? 1 : -1;
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          }),
  );
});

class PlanWhoPage extends ConsumerWidget {
  const PlanWhoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(_peopleProvider);
    final when = When.of(context, ref.read(clockProvider)());
    return RsPage(
      tools: (
        RsTool(Glyph.x, name: 'Close', onTap: () => leave(context)),
        null,
      ),
      slivers: [
        const SliverPadding(
          padding: EdgeInsets.only(top: Space.s4, bottom: Space.s16),
          sliver: SliverToBoxAdapter(child: LargeTitle('Who will you visit?')),
        ),
        if (people.hasError)
          const SliverToBoxAdapter(child: RecordsProblem())
        else if (people.value case final people? when people.isEmpty)
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RsText(
                  'Add the first person you would like to remember.',
                ),
                const SizedBox(height: Space.s20),
                RsButton(
                  'Add person',
                  onTap: () => context.push(Routes.addPerson()),
                ),
              ],
            ),
          )
        else
          SliverList.builder(
            itemCount: people.value?.length ?? 0,
            itemBuilder: (context, i) {
              final person = people.value![i];
              return RsPersonRow(
                picture: PersonPicture(
                  name: person.name,
                  avatar: person.avatar,
                ),
                name: person.name,
                line: planLine(
                  when,
                  due: person.due,
                  stage: person.stage,
                  coveringFor: person.coveringFor,
                ),
                onTap: () => unawaited(_choose(context, person.id)),
              );
            },
          ),
      ],
    );
  }

  /// Closes too once a visit was planned.
  Future<void> _choose(BuildContext context, String personId) async {
    final planned = await context.push<bool>(Routes.planFor(personId));
    if (planned == true && context.mounted) leave(context);
  }
}

/// "Overdue since Tuesday", "Today, 2:00 pm" or "Study on Wednesday, 6:00 pm".
/// Empty when nothing is planned.
String planLine(
  When when, {
  required LocalSlot? due,
  required Stage stage,
  String? coveringFor,
}) {
  final now = when.now;
  final overdue =
      due != null &&
      due.dayUtc.isBefore(DateTime.utc(now.year, now.month, now.day));
  final words = due == null
      ? ''
      : overdue
      ? when.overdue(due)
      : when.planned(due);
  final study = stage == Stage.study && due != null && !overdue;
  return [
    if (study)
      words.startsWith('Today')
          ? 'Study today${words.substring(5)}'
          : 'Study on $words'
    else if (words != '')
      words,
    if (coveringFor != null)
      words == '' ? 'For $coveringFor' : 'for $coveringFor',
  ].join(', ');
}

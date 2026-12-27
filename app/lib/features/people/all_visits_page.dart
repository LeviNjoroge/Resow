import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';
import '../records.dart';
import '../when.dart';
import 'parts.dart';
import 'people_providers.dart';

class AllVisitsPage extends ConsumerWidget {
  const AllVisitsPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(personProvider(personId));
    final person = state.value;
    if (person == null) return Waiting(state: state);
    final when = When.of(context, ref.watch(clockProvider)());
    final voices = {
      for (final note in ref.watch(voiceNotesProvider(personId)).value ?? [])
        note.visitId: note.seconds,
    };
    return RsPage(
      tools: (
        RsTool(
          Glyph.chevronLeft,
          name: 'Back',
          onTap: () => backToPeople(context),
        ),
        null,
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(top: Space.s4, bottom: Space.s16),
          sliver: SliverToBoxAdapter(child: LargeTitle(person.summary.name)),
        ),
        SliverList.builder(
          itemCount: person.visits.length,
          itemBuilder: (context, i) {
            final visit = person.visits[i];
            return VisitRow(
              visit: visit,
              when: when,
              voiceSeconds: voices[visit.id],
              onTap: () => context.push(Routes.visit(personId, visit.id)),
            );
          },
        ),
      ],
    );
  }
}

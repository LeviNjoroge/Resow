import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/sharing.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_person_row.dart';
import '../people/person_picture.dart';
import '../when.dart';
import 'share_parts.dart';

String awayWords(AwayPerson person) => person.mine
    ? 'With ${person.friend ?? 'a friend'}'
    : 'Deletes itself on ${dayWords(person.goesOn!)}';

String dayWords(DateTime day) => '${day.day}\u00A0${months[day.month - 1]}';

class WithFriendsPage extends ConsumerWidget {
  const WithFriendsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(awayProvider).value;
    return RsPage(
      tools: backTool(context, name: 'Back to Studies'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: Space.s16),
            child: RsHead(
              'With a friend',
              line: people != null && people.isEmpty
                  ? 'Nobody is with a friend now.'
                  : null,
            ),
          ),
        ),
        SliverList.builder(
          itemCount: people?.length ?? 0,
          itemBuilder: (context, i) => RsPersonRow(
            picture: PersonPicture(people![i].avatar),
            name: people[i].name,
            nameTone: Tone.soft,
            line: awayWords(people[i]),
            onTap: () => context.push(Routes.takeBack(people[i].id)),
          ),
        ),
      ],
    );
  }
}

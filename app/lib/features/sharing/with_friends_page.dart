import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/people_repository.dart';
import '../../core/data/sharing.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_head.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_person_row.dart';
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
      tools: backTool(context, name: 'Back to People'),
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
            picture: AwayPicture(people![i].avatar, size: 28),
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

/// Their emoji. A photo is not shown for someone who is away.
class AwayPicture extends StatelessWidget {
  const AwayPicture(this.avatar, {super.key, required this.size});

  final ({AvatarKind kind, String value})? avatar;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      avatar == null || avatar!.kind == AvatarKind.photo ? '🌿' : avatar!.value,
      textScaler: TextScaler.noScaling,
      style: TextStyle(fontSize: size, height: 1.2),
    ),
  );
}

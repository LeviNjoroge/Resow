import 'package:flutter/widgets.dart';

import '../../core/data/people_repository.dart';
import '../../core/data/plans.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_icon.dart';
import '../../core/widgets/rs_tap.dart';
import '../schedule/person_picture.dart';
import '../schedule/plan_who_page.dart';
import '../when.dart';

/// The one line about someone on the map, in the panel and for a screen
/// reader. Never a note.
String pinLine(PinnedPerson person, When when) => switch (person.status) {
  PersonStatus.doNotCall => 'Do not call',
  PersonStatus.doNotReturn => 'You stopped visiting',
  PersonStatus.handedOver => switch (person.withFriend) {
    null => 'With a friend',
    final friend => 'With $friend',
  },
  PersonStatus.active => planLine(
    when,
    due: person.due,
    stage: person.stage,
    coveringFor: person.coveringFor,
  ),
};

/// What to call the place. Do not call has no name left.
String pinName(PinnedPerson person) => person.name.isNotEmpty
    ? person.name
    : person.address ?? 'A place with no name';

/// A person's emoji on a round ground. Does not grow with the text, so that
/// neighbours stay apart.
class MapPin extends StatelessWidget {
  const MapPin({
    super.key,
    required this.person,
    required this.line,
    required this.chosen,
    required this.onTap,
  });

  final PinnedPerson person;
  final String line;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    final size = chosen ? 48.0 : 36.0;
    return RsTap(
      onTap: onTap,
      selected: chosen,
      label: line.isEmpty ? pinName(person) : '${pinName(person)}, $line',
      radius: 999,
      align: Alignment.center,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: palette.surface,
          shape: CircleBorder(
            side: BorderSide(
              color: chosen ? palette.accent : palette.control,
              width: chosen ? 3 : 1,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          ),
        ),
        child: person.status == PersonStatus.doNotCall
            ? const RsIcon(Glyph.x, tone: Tone.soft)
            : PersonPicture(
                name: person.name,
                avatar: person.avatar,
                size: chosen ? 28 : 22,
              ),
      ),
    );
  }
}

/// The reader's own place.
class HereDot extends StatelessWidget {
  const HereDot({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    return Semantics(
      label: 'You are here',
      image: true,
      child: Center(
        child: Container(
          width: 17,
          height: 17,
          decoration: ShapeDecoration(
            color: palette.accent,
            shape: CircleBorder(
              side: BorderSide(color: palette.surface, width: 3),
            ),
            shadows: [BoxShadow(color: palette.accent, spreadRadius: 1)],
          ),
        ),
      ),
    );
  }
}

/// Stays in the middle while the map moves under it.
class HandPin extends StatelessWidget {
  const HandPin({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: palette.surface,
        shape: CircleBorder(
          side: BorderSide(
            color: palette.accent,
            width: 3,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
      ),
      child: Container(
        width: 12,
        height: 12,
        decoration: ShapeDecoration(
          color: palette.accent,
          shape: const CircleBorder(),
        ),
      ),
    );
  }
}

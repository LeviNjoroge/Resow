import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/people_repository.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../when.dart';
import 'parts.dart';
import 'people_page.dart';
import 'people_providers.dart';
import 'person_words.dart';

/// Finds people by a name, a place, a note, or a word such as "overdue".
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _words = TextEditingController();
  var _search = '';

  /// Stays while the next answer is on its way, so the list does not blink.
  List<PersonSummary>? _found;

  @override
  void initState() {
    super.initState();
    _words.addListener(() {
      final search = _words.text.trim();
      if (search != _search) setState(() => _search = search);
    });
  }

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  /// The place, as it is what people often search for. The next visit when
  /// that was the question, or when there is no place.
  static String _line(PersonSummary person, When when, String search) {
    final place = person.address;
    final asked = [
      'overdue',
      'study',
      'bible study',
      'do not return',
    ].contains(search.toLowerCase());
    return place == null || asked ? when.line(person) : place;
  }

  @override
  Widget build(BuildContext context) {
    final answer = ref.watch(peopleProvider(_search));
    final found = _found = answer.value ?? _found;
    return RsPage(
      tools: (
        RsTool(
          Glyph.x,
          name: 'Close search',
          onTap: () => backToPeople(context),
        ),
        null,
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(top: Space.s4, bottom: Space.s20),
          sliver: SliverToBoxAdapter(
            child: RsNoteField(
              label: 'Name, place or note',
              controller: _words,
              keyboard: TextInputType.text,
              capitals: TextCapitalization.none,
              autofocus: true,
            ),
          ),
        ),
        if (answer.hasError)
          const SliverToBoxAdapter(
            child: Message('Your records could not be read.'),
          )
        else if (found == null)
          const SliverToBoxAdapter(child: SizedBox.shrink())
        else if (found.isEmpty && _search.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.only(top: Space.s12),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                container: true,
                liveRegion: true,
                child: const Message(
                  title: 'No match',
                  'Try part of a name, a street or a note.',
                ),
              ),
            ),
          )
        else
          PeopleRows(found, lineOf: (p, when) => _line(p, when, _search)),
      ],
    );
  }
}

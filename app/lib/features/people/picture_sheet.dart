import 'package:flutter/widgets.dart';

import '../../core/data/people_repository.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_note_field.dart';
import '../../core/widgets/rs_page.dart';
import '../../core/widgets/rs_sheet.dart';
import '../../core/widgets/rs_tap.dart';
import 'person_picture.dart';

sealed class PictureChoice {
  const PictureChoice();
}

class ChosenEmoji extends PictureChoice {
  const ChosenEmoji(this.emoji);
  final String emoji;
}

class AnotherEmoji extends PictureChoice {
  const AnotherEmoji();
}

class APicture extends PictureChoice {
  const APicture();
}

const _plain = {
  '🌿': 'Leaves',
  '🌻': 'Sunflower',
  '🌳': 'Tree',
  '🥭': 'Mango',
  '☕': 'Cup of tea',
  '📖': 'Open book',
  '🏠': 'House',
  '🚪': 'Door',
};

const _women = {
  '👩🏾': 'Woman',
  '👩🏽': 'Woman, lighter',
  '🧕🏾': 'Woman with a headscarf',
  '👵🏾': 'Older woman',
};

const _men = {
  '👨🏾': 'Man',
  '👨🏽': 'Man, lighter',
  '🧔🏾': 'Man with a beard',
  '👴🏾': 'Older man',
};

/// A few emoji, fitting the gender when it is known, any other emoji, or a
/// picture. Null when closed without choosing.
Future<PictureChoice?> showPictureSheet(
  BuildContext context, {
  required Gender? gender,
  required String? chosen,
}) => showRsSheet<PictureChoice>(
  context,
  title: 'Picture',
  builder: (context) {
    void answer(PictureChoice choice) => Navigator.of(context).pop(choice);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.s20, 0, Space.s20, Space.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Space.s8,
            runSpacing: Space.s8,
            children: [
              for (final MapEntry(key: emoji, value: name) in {
                ..._plain,
                if (gender != Gender.male) ..._women,
                if (gender != Gender.female) ..._men,
              }.entries)
                _Choice(
                  emoji,
                  name: name,
                  chosen: emoji == chosen,
                  onTap: () => answer(ChosenEmoji(emoji)),
                ),
            ],
          ),
          const SizedBox(height: Space.s12),
          RsWordButton(
            'Another emoji',
            onTap: () => answer(const AnotherEmoji()),
          ),
          RsWordButton('A picture', onTap: () => answer(const APicture())),
        ],
      ),
    );
  },
);

class _Choice extends StatelessWidget {
  const _Choice(
    this.emoji, {
    required this.name,
    required this.chosen,
    required this.onTap,
  });

  final String emoji;
  final String name;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    label: name,
    selected: chosen,
    align: Alignment.center,
    child: Container(
      width: Space.s48,
      height: Space.s48,
      alignment: Alignment.center,
      decoration: chosen
          ? BoxDecoration(
              border: Border.all(
                color: Look.of(context).palette.accent,
                width: 2,
              ),
              borderRadius: const BorderRadius.all(Radius.circular(12)),
            )
          : null,
      child: EmojiText(emoji, size: 28, height: 32),
    ),
  );
}

final _emoji = RegExp(
  // The linter does not know this class of characters.
  // ignore: valid_regexps
  r'\p{Extended_Pictographic}|[\u{1F1E6}-\u{1F1FF}]|\u20E3',
  unicode: true,
);

/// The first emoji in [text], or null when there is none.
String? firstEmoji(String text) {
  for (final letter in text.characters) {
    if (letter.contains(_emoji)) return letter;
  }
  return null;
}

/// Any emoji on the keyboard. Answers with one.
class EmojiPage extends StatefulWidget {
  const EmojiPage({super.key});

  @override
  State<EmojiPage> createState() => _EmojiPageState();
}

class _EmojiPageState extends State<EmojiPage> {
  final _typed = TextEditingController();
  var _asked = false;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _choose() {
    final emoji = firstEmoji(_typed.text);
    if (emoji == null) {
      setState(() => _asked = true);
    } else {
      Navigator.of(context).pop(emoji);
    }
  }

  @override
  Widget build(BuildContext context) => RsPage(
    tools: (
      RsTool(Glyph.x, name: 'Close', onTap: () => Navigator.of(context).pop()),
      null,
    ),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Space.s4),
            const LargeTitle('Another emoji'),
            const SizedBox(height: 24),
            RsNoteField(
              label: 'One emoji from your keyboard',
              controller: _typed,
              keyboard: TextInputType.text,
              autofocus: true,
              onDone: _choose,
            ),
            const SizedBox(height: Space.s12),
            Semantics(
              container: true,
              liveRegion: true,
              child: RsText(_asked ? 'Type an emoji, such as 🌻.' : ''),
            ),
          ],
        ),
      ),
    ],
    bottom: RsButton('Choose', wide: true, onTap: _choose),
  );
}

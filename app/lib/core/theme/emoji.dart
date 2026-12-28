import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

/// Every emoji that Resow offers itself. tool/emoji_font.sh puts exactly these
/// in a font of 25 KB.
const offeredEmoji = '🌿🌻🌳🥭☕📖🏠🚪👩🏾👩🏽🧕🏾👵🏾👨🏾👨🏽🧔🏾👴🏾';

const _small = 'Resow Emoji';

/// The fonts to draw one [emoji] with. In a browser the small font has the
/// offered ones. For any other, Flutter fetches a part of the whole font, which
/// is 200 to 700 KB. Phones use their own emoji.
///
/// Only for an emoji on its own: in a longer text, the small font would take a
/// part of an emoji that it does not have, and draw it in two pieces.
List<String> emojiFonts(String emoji) => [
  if (kIsWeb && isOffered(emoji)) _small,
  'Noto Color Emoji',
];

/// Whether [text] is one of Resow's own emoji and nothing else.
bool isOffered(String text) =>
    text.isNotEmpty && text.length <= 4 && offeredEmoji.contains(text);

/// Await it before the first frame, or Flutter fetches the large parts as well.
/// Never fails: without the small font, those are used.
Future<void> loadOfferedEmoji() async {
  if (!kIsWeb) return;
  try {
    await (FontLoader(
      _small,
    )..addFont(rootBundle.load('assets/fonts/ResowEmoji.ttf'))).load();
  } on Object {
    return;
  }
}

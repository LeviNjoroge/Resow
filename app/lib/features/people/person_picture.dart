import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/people_repository.dart';
import '../../core/theme/emoji.dart';
import 'people_providers.dart';

/// Shown for someone who has no picture yet.
const defaultEmoji = '🌿';

typedef Avatar = ({AvatarKind kind, String value});

/// Someone's emoji or photo, without a circle behind it. Does not grow with the
/// text. Silent to screen readers: the name beside it says who this is.
class PersonPicture extends StatelessWidget {
  const PersonPicture(this.avatar, {super.key, this.size = 28});

  final Avatar? avatar;

  /// Of the emoji. A photo is a little larger, to look the same.
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: switch (avatar) {
      (kind: AvatarKind.photo, :final value) => _Photo(
        value,
        size: size + (size > 28 ? 8 : 4),
      ),
      final other => EmojiText(
        other?.value ?? defaultEmoji,
        size: size,
        height: size > 28 ? size + 8 : 24,
      ),
    },
  );
}

class EmojiText extends StatelessWidget {
  const EmojiText(
    this.emoji, {
    super.key,
    required this.size,
    required this.height,
  });

  final String emoji;
  final double size;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    // Taller than its line in some fonts, and never cut off.
    child: OverflowBox(
      maxHeight: double.infinity,
      maxWidth: double.infinity,
      fit: OverflowBoxFit.deferToChild,
      child: Text(
        emoji,
        style: TextStyle(
          inherit: false,
          fontSize: size,
          height: 1.1,
          leadingDistribution: TextLeadingDistribution.even,
          textBaseline: TextBaseline.alphabetic,
          fontFamilyFallback: emojiFonts(emoji),
        ),
        softWrap: false,
        textScaler: TextScaler.noScaling,
      ),
    ),
  );
}

class _Photo extends ConsumerWidget {
  const _Photo(this.name, {required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = ref.watch(pictureProvider(name)).value;
    return SizedBox.square(
      dimension: size,
      child: bytes == null
          ? null
          : ClipOval(
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                cacheWidth:
                    (size * MediaQuery.devicePixelRatioOf(context) * 1.5)
                        .round(),
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
    );
  }
}

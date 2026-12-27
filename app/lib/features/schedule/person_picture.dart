import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/drift_records.dart';
import '../../core/data/people_repository.dart';
import '../../core/theme/look.dart';
import '../../core/theme/type.dart';
import '../records.dart';

/// Kept only while something shows it.
final _pictureProvider = FutureProvider.autoDispose.family<Uint8List?, String>((
  ref,
  name,
) async {
  final records = await ref.watch(localRecordsProvider.future);
  return records.picture(name);
});

/// A person's emoji or picture, or the first letter of the name. Does not grow
/// with the text, and says nothing: the name stands next to it.
class PersonPicture extends ConsumerWidget {
  const PersonPicture({
    super.key,
    required this.name,
    required this.avatar,
    this.size = 28,
  });

  final String name;
  final ({AvatarKind kind, String value})? avatar;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final avatar = this.avatar;
    if (avatar != null && avatar.kind != AvatarKind.emoji) {
      final bytes = ref.watch(_pictureProvider(avatar.value)).value;
      if (bytes != null) {
        return ClipOval(
          child: Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        );
      }
    }
    final emoji = avatar?.kind == AvatarKind.emoji ? avatar!.value : null;
    final letter = name.isEmpty ? '' : name.characters.first.toUpperCase();
    return ExcludeSemantics(
      child: Text(
        emoji ?? letter,
        textAlign: TextAlign.center,
        textScaler: TextScaler.noScaling,
        style: Look.of(context)
            .style(TextRole.title)
            .copyWith(
              fontSize: emoji == null ? size * 0.75 : size,
              height: 1,
              letterSpacing: 0,
              fontFamilyFallback: const ['Noto Color Emoji'],
            ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../theme/look.dart';

/// Words for what is happening, and a line that fills. It stands still while
/// [done] is null, because that part cannot be measured.
class RsProgress extends StatelessWidget {
  const RsProgress(this.words, {super.key, this.done});

  final String words;

  /// From 0 to 1.
  final double? done;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RsText(words),
          const SizedBox(height: Space.s12),
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(3)),
            child: Container(
              height: 6,
              color: palette.surfaceTint,
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: (done ?? 0).clamp(0.04, 1),
                child: ColoredBox(
                  color: palette.accent,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

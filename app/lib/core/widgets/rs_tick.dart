import 'package:flutter/widgets.dart';

import '../theme/icons.g.dart';
import '../theme/look.dart';
import 'rs_icon.dart';
import 'rs_tap.dart';

/// A box to tick, with its words beside it.
class RsTick extends StatelessWidget {
  const RsTick(
    this.text, {
    super.key,
    required this.ticked,
    required this.onChanged,
  });

  final String text;
  final bool ticked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = Look.of(context).palette;
    return MergeSemantics(
      child: Semantics(
        checked: ticked,
        child: RsTap(
          onTap: () => onChanged(!ticked),
          minWidth: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.s12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: ticked ? palette.accent : palette.surface,
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                    border: Border.all(
                      color: ticked ? palette.accent : palette.control,
                      width: 1.5,
                    ),
                  ),
                  child: ticked
                      ? const FittedBox(
                          child: RsIcon(Glyph.check, tone: Tone.onAccent),
                        )
                      : null,
                ),
                const SizedBox(width: Space.s16),
                Expanded(child: RsText(text)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';
import 'rs_tap.dart';

/// A picture, a name and one line.
class RsPersonRow extends StatelessWidget {
  const RsPersonRow({
    super.key,
    required this.picture,
    required this.name,
    required this.line,
    required this.onTap,
    this.nameTone = Tone.ink,
  });

  /// 32 px wide. Silent to screen readers.
  final Widget picture;
  final String name;
  final String line;
  final VoidCallback? onTap;

  /// Soft for someone who is with a friend.
  final Tone nameTone;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    minWidth: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: SizedBox(width: 32, child: picture)),
          const SizedBox(width: Space.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RsText(name, tone: nameTone),
                if (line.isNotEmpty) ...[
                  const SizedBox(height: Space.s4),
                  RsText(line, role: TextRole.small, tone: Tone.soft),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

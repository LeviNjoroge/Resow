import 'package:flutter/widgets.dart';

import '../theme/icons.g.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'rs_icon.dart';
import 'rs_tap.dart';

/// A name and one line. State goes in that line, in words.
class RsListRow extends StatelessWidget {
  const RsListRow({
    super.key,
    required this.name,
    required this.line,
    required this.onTap,
  });

  final String name;
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    minWidth: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          RsText(name),
          const SizedBox(height: Space.s4),
          RsText(line, role: TextRole.small, tone: Tone.soft),
        ],
      ),
    ),
  );
}

/// A word on the left and its value on the right. The value drops below when
/// the two do not fit.
class RsSettingRow extends StatelessWidget {
  const RsSettingRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    minHeight: 52,
    minWidth: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s8),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: Space.s16,
          children: [
            RsText(label),
            RsText(value, tone: Tone.soft),
          ],
        ),
      ),
    ),
  );
}

/// One of several choices. The chosen one is strong and ticked.
class RsChoiceRow extends StatelessWidget {
  const RsChoiceRow({
    super.key,
    required this.label,
    required this.chosen,
    required this.onTap,
  });

  final String label;
  final bool chosen;

  /// Null for a choice that cannot be changed.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RsTap(
    onTap: onTap,
    selected: chosen,
    minHeight: 52,
    minWidth: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s8),
      child: Row(
        children: [
          Expanded(
            child: RsText(
              label,
              role: chosen ? TextRole.chosen : TextRole.body,
            ),
          ),
          if (chosen) ...[
            const SizedBox(width: Space.s16),
            const RsIcon(Glyph.check, tone: Tone.accent),
          ],
        ],
      ),
    ),
  );
}

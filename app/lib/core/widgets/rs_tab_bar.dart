import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

import '../theme/icons.g.dart';
import '../theme/look.dart';
import '../theme/type.dart';
import 'rs_icon.dart';
import 'rs_tap.dart';

class RsTab {
  const RsTab(this.label, this.glyph);

  final String label;
  final Glyph glyph;
}

class RsTabBar extends StatelessWidget {
  const RsTabBar({
    super.key,
    required this.tabs,
    required this.current,
    required this.onChosen,
  });

  final List<RsTab> tabs;
  final int current;
  final ValueChanged<int> onChosen;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: 'Main',
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, tab) in tabs.indexed)
              Expanded(
                child: RsTap(
                  onTap: () => onChosen(i),
                  selected: i == current,
                  align: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RsIcon(
                          tab.glyph,
                          tone: i == current ? Tone.accent : Tone.soft,
                        ),
                        const SizedBox(height: 4),
                        // Tabs are equally wide. At the largest size a long
                        // word may use the empty space beside a short one.
                        OverflowBox(
                          maxWidth: double.infinity,
                          fit: OverflowBoxFit.deferToChild,
                          child: RsText(
                            tab.label,
                            role: TextRole.tab,
                            tone: i == current ? Tone.accent : Tone.soft,
                            wrap: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

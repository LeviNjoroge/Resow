import 'package:flutter/widgets.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/icons.g.dart';
import '../../core/theme/look.dart';
import '../../core/widgets/rs_buttons.dart';
import '../../core/widgets/rs_page.dart';

/// Only a title, until the screen is built.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage(this.title, {super.key, this.back = false});

  final String title;
  final bool back;

  @override
  Widget build(BuildContext context) => RsPage(
    tools: back
        ? (
            RsTool(
              Glyph.chevronLeft,
              name: 'Back',
              onTap: () => leave(context),
            ),
            null,
          )
        : null,
    slivers: [
      SliverPadding(
        padding: EdgeInsets.only(top: back ? Space.s4 : 17),
        sliver: SliverToBoxAdapter(child: LargeTitle(title)),
      ),
    ],
  );
}

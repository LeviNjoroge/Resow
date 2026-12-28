import 'package:material_ui/material_ui.dart';

import '../theme/look.dart';
import 'rs_column.dart';

/// A plain page: small tools that stay in reach, then content that scrolls,
/// with [bottom] resting at the foot of the screen when there is room.
class RsPage extends StatelessWidget {
  const RsPage({
    super.key,
    this.tools,
    required this.slivers,
    this.bottom,
    this.bottomGap = Space.s32,
    this.bottomEdge = Space.s32,
    this.toast,
    this.floating,
  });

  /// Left and right ends of the bar.
  final (Widget, Widget?)? tools;
  final List<Widget> slivers;
  final Widget? bottom;

  /// The least space above [bottom].
  final double bottomGap;
  final double bottomEdge;
  final Widget? toast;

  /// Rests at the bottom right, over the content. [bottomEdge] has to leave
  /// room for it under the last row.
  final Widget? floating;

  @override
  Widget build(BuildContext context) {
    final tools = this.tools;
    Widget body = CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.s20),
          sliver: SliverMainAxisGroup(slivers: slivers),
        ),
        if (bottom != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                Space.s20,
                bottomGap,
                Space.s20,
                bottomEdge,
              ),
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                child: bottom,
              ),
            ),
          )
        else
          SliverPadding(padding: EdgeInsets.only(bottom: bottomEdge)),
      ],
    );
    if (toast != null || floating != null) {
      body = Stack(
        children: [
          Positioned.fill(child: body),
          if (floating != null)
            PositionedDirectional(
              start: Space.s20,
              end: Space.s20,
              bottom: Space.s20,
              child: Align(
                alignment: AlignmentDirectional.bottomEnd,
                heightFactor: 1,
                child: floating,
              ),
            ),
          if (toast != null)
            Positioned(
              left: Space.s20,
              right: Space.s20,
              // Clear of the button at the foot of the page.
              bottom: bottom == null ? Space.s20 : 104,
              child: toast!,
            ),
        ],
      );
    }
    return Material(
      color: Look.of(context).palette.ground,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          child: RsColumn(
            child: Column(
              children: [
                if (tools != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [tools.$1, ?tools.$2],
                    ),
                  ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../theme/look.dart';
import '../theme/type.dart';
import 'rs_column.dart';

/// Opens a sheet from the bottom, over everything. Tapping outside, Back and
/// Escape close it without choosing.
Future<T?> showRsSheet<T>(
  BuildContext context, {
  required String title,

  /// False when the choices speak for themselves. The title is still spoken.
  bool showTitle = true,
  required WidgetBuilder builder,
}) {
  final ground = Look.of(context).palette;
  final dark = ground.ground.computeLuminance() < 0.5;
  return Navigator.of(context, rootNavigator: true).push(
    _SheetRoute<T>(
      title: title,
      showTitle: showTitle,
      builder: builder,
      // Tinted with the theme's own ink in light, black in dark.
      barrier: dark
          ? const Color(0x9E000000)
          : ground.ink.withValues(alpha: 0.38),
      duration: Motion.of(context),
    ),
  );
}

class _SheetRoute<T> extends PopupRoute<T> {
  _SheetRoute({
    required this.title,
    required this.showTitle,
    required this.builder,
    required this.barrier,
    required this.duration,
  });

  final String title;
  final bool showTitle;
  final WidgetBuilder builder;
  final Color barrier;
  final Duration duration;

  @override
  Color get barrierColor => barrier;
  @override
  bool get barrierDismissible => true;
  @override
  String get barrierLabel => 'Close';
  @override
  Duration get transitionDuration => duration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => RsColumn(
    alignment: Alignment.bottomCenter,
    child: Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: ColoredBox(
        color: Look.of(context).palette.surface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(top: Space.s20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.heightOf(context) * 0.8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showTitle) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.s20,
                      ),
                      child: Semantics(
                        header: true,
                        child: RsText(title, role: TextRole.title),
                      ),
                    ),
                    const SizedBox(height: Space.s8),
                  ],
                  Flexible(child: Builder(builder: builder)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => SlideTransition(
    position: Tween(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Motion.curve)),
    child: child,
  );
}

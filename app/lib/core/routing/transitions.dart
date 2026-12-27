import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../theme/look.dart';

/// Pages fade in as one group while rising a little.
Widget rise(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final eased = CurveTween(curve: Motion.curve).animate(animation);
  return FadeTransition(
    opacity: eased,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.03),
        end: Offset.zero,
      ).animate(eased),
      child: child,
    ),
  );
}

Page<void> risingPage(BuildContext context, GoRouterState state, Widget child) {
  final duration = Motion.of(context);
  return CustomTransitionPage(
    key: state.pageKey,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: rise,
    child: child,
  );
}

/// For a screen that answers a question, such as choosing a day.
Route<T> risingRoute<T>(BuildContext context, WidgetBuilder builder) {
  final duration = Motion.of(context);
  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: rise,
    pageBuilder: (context, _, _) => builder(context),
  );
}

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../theme/look.dart';

Widget _move(Animation<double> eased, Offset from, Offset to, Widget child) =>
    SlideTransition(
      position: Tween(begin: from, end: to).animate(eased),
      child: child,
    );

/// A page glides in from the side, and the one below moves a little the other
/// way.
Widget glide(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final eased = CurveTween(curve: Motion.curve);
  return _move(
    secondaryAnimation.drive(eased),
    Offset.zero,
    const Offset(-0.08, 0),
    FadeTransition(
      opacity: animation.drive(eased),
      child: _move(
        animation.drive(eased),
        const Offset(0.16, 0),
        Offset.zero,
        child,
      ),
    ),
  );
}

/// A page that answers a question comes up from below.
Widget rise(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final eased = animation.drive(CurveTween(curve: Motion.curve));
  return FadeTransition(
    opacity: eased,
    child: _move(eased, const Offset(0, 0.1), Offset.zero, child),
  );
}

Page<void> glidingPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  final duration = Motion.of(context);
  return CustomTransitionPage(
    key: state.pageKey,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: glide,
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

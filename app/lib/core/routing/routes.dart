import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

abstract final class Routes {
  static const today = '/';
  static const people = '/people';
  static const map = '/map';
  static const schedule = '/schedule';
  static const more = '/more';

  static String logVisit(String personId) =>
      '/log/${Uri.encodeComponent(personId)}';
  static String person(String personId) =>
      '/person/${Uri.encodeComponent(personId)}';
}

/// Goes back, or to Today when this screen was opened by its address.
void leave(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(Routes.today);

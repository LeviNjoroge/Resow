import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

abstract final class Routes {
  static const today = '/';
  static const people = '/people';
  static const map = '/map';
  static const schedule = '/schedule';
  static const more = '/more';

  static const welcome = '/welcome';
  static const install = '/install';
  static const search = '/people/search';
  static const withFriends = '/with-friends';
  static const pasteLink = '/paste';

  /// Opens the shared link that has just arrived. The link itself never goes
  /// into an address, where a browser would remember it.
  static const openShared = '/s/open';
  static const plan = '/plan';
  static const summary = '/more/summary';
  static const reminders = '/more/reminders';
  static const offlineMaps = '/more/maps';
  static const pioneer = '/more/pioneer';
  static const appearance = '/more/appearance';
  static const help = '/more/help';
  static const about = '/more/about';
  static const backup = '/more/backup';
  static const import = '/more/import';
  static const lock = '/more/lock';

  static String addPerson({
    ({double latitude, double longitude})? pin,
    String? restore,
  }) => Uri(
    path: '/people/add',
    queryParameters: pin == null && restore == null
        ? null
        : {
            if (pin != null) 'lat': '${pin.latitude}',
            if (pin != null) 'lng': '${pin.longitude}',
            'restore': ?restore,
          },
  ).toString();

  static String editPerson(String personId) => '${person(personId)}/edit';
  static String visits(String personId) => '${person(personId)}/visits';
  static String visit(String personId, String visitId) =>
      '${person(personId)}/visit/$visitId';
  static String items(String personId, String visitId) =>
      '${visit(personId, visitId)}/items';
  static String lesson(String personId) => '${person(personId)}/lesson';
  static String share(String personId) => '${person(personId)}/share';
  static String handBack(String personId) => '${person(personId)}/hand-back';
  static String takeBack(String personId) => '${person(personId)}/take-back';
  static String handOver([String? personId]) =>
      personId == null ? '/hand-over' : '/hand-over?person=$personId';
  static String planFor(String personId) =>
      '/plan/${Uri.encodeComponent(personId)}';

  /// [date] is `YYYY-MM-DD`.
  static String hours(String date) => '/hours/$date';
  static String document(String name) => '/more/about/$name';

  static String logVisit(String personId) =>
      '/log/${Uri.encodeComponent(personId)}';
  static String person(String personId) =>
      '/person/${Uri.encodeComponent(personId)}';
}

/// Goes back, or to Today when this screen was opened by its address.
void leave(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(Routes.today);

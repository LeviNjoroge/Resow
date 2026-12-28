import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/backup/backup_page.dart';
import '../../features/backup/import_page.dart';
import '../../features/lock/app_lock_page.dart';
import '../../features/log_visit/log_visit_page.dart';
import '../../features/map/map_page.dart';
import '../../features/more/about_page.dart';
import '../../features/map/offline/offline_maps_page.dart';
import '../../features/more/appearance_page.dart';
import '../../features/more/document_page.dart';
import '../../features/more/help_page.dart';
import '../../features/more/more_page.dart';
import '../../features/more/pioneer_page.dart';
import '../../features/more/reminders_page.dart';
import '../../features/more/summary_page.dart';
import '../../features/people/add_person_page.dart';
import '../../features/people/all_visits_page.dart';
import '../../features/people/edit_person_page.dart';
import '../../features/people/edit_visit_page.dart';
import '../../features/people/items_page.dart';
import '../../features/people/lesson_page.dart';
import '../../features/people/people_page.dart';
import '../../features/people/person_page.dart';
import '../../features/people/search_page.dart';
import '../../features/schedule/add_hours_page.dart';
import '../../features/schedule/plan_when_page.dart';
import '../../features/schedule/plan_who_page.dart';
import '../../features/schedule/schedule_page.dart';
import '../../features/sharing/accept_page.dart';
import '../../features/sharing/hand_back_page.dart';
import '../../features/sharing/hand_over_page.dart';
import '../../features/sharing/paste_link_page.dart';
import '../../features/sharing/share_page.dart';
import '../../features/sharing/take_back_page.dart';
import '../../features/sharing/with_friends_page.dart';
import '../../features/today/today_page.dart';
import '../../features/web_app/install_page.dart';
import '../../features/welcome/first_run.dart';
import '../../features/welcome/nudges.dart';
import '../../features/welcome/welcome_page.dart';
import '../theme/icons.g.dart';
import '../theme/look.dart';
import '../widgets/rs_buttons.dart';
import '../widgets/rs_column.dart';
import '../widgets/rs_tab_bar.dart';
import '../widgets/rs_toast.dart';
import 'routes.dart';
import 'transitions.dart';

const _tabs = [
  (Routes.today, RsTab('Today', Glyph.sun), TodayPage()),
  (Routes.people, RsTab('Studies', Glyph.users), PeoplePage()),
  (Routes.map, RsTab('Map', Glyph.map), MapPage()),
  (Routes.schedule, RsTab('Schedule', Glyph.calendar), SchedulePage()),
  (Routes.more, RsTab('More', Glyph.ellipsis), MorePage()),
];

final _pages = <(String, Widget Function(GoRouterState))>[
  ('/log/:id', (s) => LogVisitPage(personId: s.pathParameters['id']!)),
  ('/people/search', (s) => const SearchPage()),
  (
    '/people/add',
    (s) =>
        AddPersonPage(pin: _pin(s), restore: s.uri.queryParameters['restore']),
  ),
  ('/person/:id', (s) => PersonPage(personId: s.pathParameters['id']!)),
  (
    '/person/:id/edit',
    (s) => EditPersonPage(personId: s.pathParameters['id']!),
  ),
  (
    '/person/:id/visits',
    (s) => AllVisitsPage(personId: s.pathParameters['id']!),
  ),
  (
    '/person/:id/visit/:visit',
    (s) => EditVisitPage(
      personId: s.pathParameters['id']!,
      visitId: s.pathParameters['visit']!,
    ),
  ),
  (
    '/person/:id/visit/:visit/items',
    (s) => ItemsPage(
      personId: s.pathParameters['id']!,
      visitId: s.pathParameters['visit']!,
    ),
  ),
  ('/person/:id/lesson', (s) => LessonPage(personId: s.pathParameters['id']!)),
  ('/person/:id/share', (s) => SharePage(personId: s.pathParameters['id']!)),
  (
    '/person/:id/hand-back',
    (s) => HandBackPage(personId: s.pathParameters['id']!),
  ),
  (
    '/hand-over',
    (s) => HandOverPage(personId: s.uri.queryParameters['person']),
  ),
  (
    '/person/:id/take-back',
    (s) => TakeBackPage(personId: s.pathParameters['id']!),
  ),
  ('/with-friends', (s) => const WithFriendsPage()),
  (Routes.openShared, (s) => const AcceptPage()),
  ('/paste', (s) => const PasteLinkPage()),
  ('/plan', (s) => const PlanWhoPage()),
  ('/plan/:id', (s) => PlanWhenPage(personId: s.pathParameters['id']!)),
  ('/hours/:date', (s) => AddHoursPage(date: s.pathParameters['date']!)),
  ('/more/summary', (s) => const SummaryPage()),
  ('/more/reminders', (s) => const RemindersPage()),
  ('/more/maps', (s) => const OfflineMapsPage()),
  ('/more/pioneer', (s) => const PioneerPage()),
  ('/more/appearance', (s) => const AppearancePage()),
  ('/more/help', (s) => const HelpPage()),
  ('/more/about', (s) => const AboutPage()),
  ('/more/about/:doc', (s) => DocumentPage(name: s.pathParameters['doc']!)),
  ('/more/backup', (s) => const BackupPage()),
  ('/more/import', (s) => const ImportPage()),
  ('/more/lock', (s) => const AppLockPage()),
];

/// Before the app itself, so without the bar.
final _before = <(String, Widget Function(GoRouterState))>[
  (Routes.welcome, (s) => const WelcomePage()),
  (Routes.install, (s) => const InstallPage()),
];

/// The tab that the lowest page belongs to. Others open on top of it, so it is
/// also the tab they were opened from.
int _tabNow(BuildContext context) {
  var lowest = GoRouter.of(context)
      .routerDelegate
      .currentConfiguration
      .matches
      .firstOrNull;
  while (lowest is ShellRouteMatch) {
    lowest = lowest.matches.firstOrNull;
  }
  return _tabOf(Uri.parse(lowest?.matchedLocation ?? Routes.today));
}

int _tabOf(Uri address) => switch (address.pathSegments.firstOrNull) {
  null => 0,
  'map' => 2,
  'schedule' || 'plan' || 'hours' => 3,
  'more' || 'paste' => 4,
  _ => 1,
};

List<GoRoute> _routes(List<(String, Widget Function(GoRouterState))> pages) => [
  for (final (path, build) in pages)
    GoRoute(
      path: path,
      pageBuilder: (context, state) =>
          glidingPage(context, state, build(state)),
    ),
];

({double latitude, double longitude})? _pin(GoRouterState state) {
  final latitude = double.tryParse(state.uri.queryParameters['lat'] ?? '');
  final longitude = double.tryParse(state.uri.queryParameters['lng'] ?? '');
  return latitude == null || longitude == null
      ? null
      : (latitude: latitude, longitude: longitude);
}

GoRouter createRouter({
  String initialLocation = Routes.today,

  /// Sends an address somewhere else, or returns null.
  String? Function(Uri address)? redirect,
}) {
  // In a browser, Back then closes Log visit instead of leaving the app.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (_, state) => redirect?.call(state.uri),
    onException: (_, _, router) => router.go(Routes.today),
    routes: [
      // Everything in here moves above the bar, and the bar stays.
      ShellRoute(
        pageBuilder: (context, state, child) => glidingPage(
          context,
          state,
          _WithBar(current: _tabNow(context), child: child),
        ),
        routes: [
          StatefulShellRoute.indexedStack(
            pageBuilder: (context, state, shell) => NoTransitionPage(
              key: state.pageKey,
              child: Nudges(child: _Tabs(shell)),
            ),
            branches: [
              for (final (path, _, page) in _tabs)
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: path,
                      pageBuilder: (_, state) =>
                          NoTransitionPage(key: state.pageKey, child: page),
                    ),
                  ],
                ),
            ],
          ),
          ..._routes(_pages),
        ],
      ),
      ..._routes(_before),
    ],
  );
}

/// The five tabs at the foot of every page.
class _WithBar extends ConsumerWidget {
  const _WithBar({required this.current, required this.child});

  final int current;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // While someone types, the keyboard needs the room. Before the first
    // start, Welcome can open the terms, but nothing else yet.
    final shown =
        MediaQuery.viewInsetsOf(context).bottom == 0 &&
        ref.watch(firstRunProvider).done;
    return ColoredBox(
      color: Look.of(context).palette.ground,
      child: Column(
        children: [
          Expanded(
            // The bar already keeps clear of the bottom edge.
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: shown,
              child: InFront(
                value: ModalRoute.isCurrentOf(context) ?? true,
                child: child,
              ),
            ),
          ),
          if (shown)
            RsColumn(
              child: RsTabBar(
                tabs: [for (final (_, tab, _) in _tabs) tab],
                current: current,
                onChosen: (i) => context.go(_tabs[i].$1),
              ),
            ),
        ],
      ),
    );
  }
}

class _Tabs extends StatefulWidget {
  const _Tabs(this.shell);

  final StatefulNavigationShell shell;

  @override
  State<_Tabs> createState() => _TabsState();
}

/// The chosen tab slides a little from the side it is on.
class _TabsState extends State<_Tabs> with SingleTickerProviderStateMixin {
  late final _arrival = AnimationController(vsync: this, value: 1);
  var _side = 1.0;

  @override
  void didUpdateWidget(_Tabs old) {
    super.didUpdateWidget(old);
    final from = old.shell.currentIndex, to = widget.shell.currentIndex;
    if (from == to) return;
    _side = to > from ? 1 : -1;
    _arrival
      ..duration = Motion.of(context)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _arrival.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final eased = _arrival.drive(CurveTween(curve: Motion.curve));
    return ColoredBox(
      color: Look.of(context).palette.ground,
      child: RsColumn(
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRect(
                child: FadeTransition(
                  opacity: eased.drive(Tween(begin: 0.3, end: 1)),
                  child: SlideTransition(
                    position: eased.drive(
                      Tween(begin: Offset(0.08 * _side, 0), end: Offset.zero),
                    ),
                    child: shell,
                  ),
                ),
              ),
            ),
            Positioned(
              left: Space.s20,
              right: Space.s20,
              // Above "Add study", which has to stay in reach.
              bottom: _tabs[shell.currentIndex].$1 == Routes.people
                  ? RsAddButton.room(context)
                  : Space.s20,
              child: const ToastHost(ToastPlace.tabs),
            ),
          ],
        ),
      ),
    );
  }
}

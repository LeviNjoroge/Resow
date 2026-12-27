import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/log_visit/log_visit_page.dart';
import '../../features/placeholder/placeholder_page.dart';
import '../../features/today/today_page.dart';
import '../theme/icons.g.dart';
import '../theme/look.dart';
import '../widgets/rs_column.dart';
import '../widgets/rs_tab_bar.dart';
import '../widgets/rs_toast.dart';
import 'routes.dart';
import 'transitions.dart';

const _tabs = [
  (Routes.today, RsTab('Today', Glyph.sun), TodayPage()),
  (Routes.people, RsTab('People', Glyph.users), PlaceholderPage('People')),
  (Routes.map, RsTab('Map', Glyph.map), PlaceholderPage('Map')),
  (
    Routes.schedule,
    RsTab('Schedule', Glyph.calendar),
    PlaceholderPage('Schedule'),
  ),
  (Routes.more, RsTab('More', Glyph.ellipsis), PlaceholderPage('More')),
];

GoRouter createRouter({String initialLocation = Routes.today}) {
  // In a browser, Back then closes Log visit instead of leaving the app.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  return GoRouter(
    initialLocation: initialLocation,
    onException: (_, _, router) => router.go(Routes.today),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell),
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
      GoRoute(
        path: '/log/:id',
        pageBuilder: (context, state) => risingPage(
          context,
          state,
          LogVisitPage(personId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/person/:id',
        pageBuilder: (context, state) => risingPage(
          context,
          state,
          const PlaceholderPage('Person', back: true),
        ),
      ),
    ],
  );
}

class _Shell extends StatelessWidget {
  const _Shell(this.shell);

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Look.of(context).palette.ground,
    child: RsColumn(
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // The tab bar already keeps clear of the bottom edge.
                Positioned.fill(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeBottom: true,
                    child: shell,
                  ),
                ),
                const Positioned(
                  left: Space.s20,
                  right: Space.s20,
                  bottom: 24,
                  child: ToastHost(ToastPlace.tabs),
                ),
              ],
            ),
          ),
          RsTabBar(
            tabs: [for (final (_, tab, _) in _tabs) tab],
            current: shell.currentIndex,
            onChosen: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
          ),
        ],
      ),
    ),
  );
}

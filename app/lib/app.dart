import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/reminders/reminders.dart';
import 'core/routing/router.dart';
import 'core/routing/routes.dart';
import 'core/theme/appearance.dart';
import 'core/theme/look.dart';
import 'core/theme/palette.dart';
import 'core/theme/palettes.g.dart';
import 'core/theme/type.dart';
import 'features/map/offline/offline_maps.dart';
import 'features/lock/lock_gate.dart';
import 'features/sharing/arrivals.dart';
import 'features/web_app/web_host.dart';
import 'features/welcome/first_run.dart';

class ResowApp extends ConsumerStatefulWidget {
  const ResowApp({super.key, this.initialLocation = Routes.today});

  final String initialLocation;

  @override
  ConsumerState<ResowApp> createState() => _ResowAppState();
}

class _ResowAppState extends ConsumerState<ResowApp> {
  late final GoRouter _router = createRouter(
    initialLocation: widget.initialLocation,
    redirect: _redirect,
  );
  late final StreamSubscription<Uri> _links;

  @override
  void initState() {
    super.initState();
    final arrivals = ref.read(arrivalsProvider);
    if (ref.read(webHostProvider).takeLink() case final link?) {
      arrivals.put(link);
    }
    _links = ref.read(incomingLinksProvider).listen((link) {
      arrivals.put(link.toString());
      _router.push(Routes.openShared);
    });
    // These work for as long as the app is open, whatever screen shows.
    ref
      ..listenManual(waitingMapsProvider, (_, _) {})
      ..listenManual(reminderKeeperProvider, (_, _) {})
      ..listenManual(tappedReminderProvider, (_, next) {
        if (next.value case final route?) _open(route);
      });
  }

  void _open(String route) {
    if (route == Routes.today) return _router.go(route);
    if (_router.state.uri.path != route) unawaited(_router.push(route));
  }

  String? _redirect(Uri address) =>
      ref.read(arrivalsProvider).redirect(address) ??
      firstStop(
        ref.read(firstRunProvider),
        ref.read(webHostProvider),
        address.path,
      );

  @override
  void dispose() {
    _links.cancel();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(appearanceProvider);
    final dark = switch (appearance.mode) {
      AppearanceMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
      AppearanceMode.light => false,
      AppearanceMode.dark => true,
    };
    final pair = palettes[appearance.colour]!;
    final palette = dark ? pair.dark : pair.light;
    return MaterialApp.router(
      title: 'Resow',
      color: palette.ground,
      debugShowCheckedModeBanner: false,
      theme: _systemParts(palette, appearance.font, dark),
      themeAnimationDuration: Duration.zero,
      routerConfig: _router,
      builder: (context, child) => AnnotatedRegion(
        value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(
              // The browser takes its own colour from this. Android draws the
              // page behind a clear bar.
              statusBarColor: kIsWeb ? palette.ground : const Color(0x00000000),
              systemNavigationBarColor: palette.ground,
              systemNavigationBarIconBrightness: dark
                  ? Brightness.light
                  : Brightness.dark,
            ),
        child: Look(
          palette: palette,
          font: appearance.font,
          scaler: MediaQuery.textScalerOf(context),
          child: ColoredBox(
            color: palette.ground,
            child: LockGate(child: child!),
          ),
        ),
      ),
    );
  }

  /// Only for what the framework draws itself: the text cursor, selection and
  /// the copy and paste menu.
  ThemeData _systemParts(Palette p, FontChoice font, bool dark) => ThemeData(
    brightness: dark ? Brightness.dark : Brightness.light,
    fontFamily: familyOf(font),
    splashFactory: NoSplash.splashFactory,
    highlightColor: const Color(0x00000000),
    canvasColor: p.ground,
    colorScheme: ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.accent,
      onSecondary: p.onAccent,
      error: p.danger,
      onError: p.ground,
      surface: p.surface,
      onSurface: p.ink,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.accent,
      selectionColor: p.accent.withValues(alpha: 0.24),
      selectionHandleColor: p.accent,
    ),
  );
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/routing/routes.dart';
import '../more/policy.dart';
import '../web_app/web_host.dart';

const firstRunKey = 'started';

/// Whether Welcome has been answered on this device.
class FirstRun {
  FirstRun({this.done = true}) : _keep = null;

  FirstRun.saved(SharedPreferencesWithCache prefs)
    : done = prefs.getBool(firstRunKey) ?? false,
      _keep = (() async {
        // The policy first: without it, someone new would later look like
        // someone who comes from 1.0.0.
        await prefs.setString(policyKey, policyNow);
        await prefs.setBool(firstRunKey, true);
      });

  bool done;
  final Future<void> Function()? _keep;

  void finish() {
    if (done) return;
    done = true;
    // If this cannot be kept, Welcome only shows once more.
    unawaited(Future.sync(() => _keep?.call()).catchError((_) {}));
  }
}

/// Set in `main`. Tests start in the app itself.
final firstRunProvider = Provider<FirstRun>((ref) => FirstRun());

/// Where someone new goes first, whatever address they opened. Null lets them
/// through.
String? firstStop(FirstRun first, WebHost web, String path) {
  if (first.done) return null;
  final mustInstall = web.isWeb && web.isIphone && !web.isInstalled;
  final allowed = [
    Routes.install,
    '${Routes.about}/',
    // On an iPhone, a shared link has to be carried over to the installed app.
    if (mustInstall) '/s/' else ...[Routes.welcome, Routes.import],
  ];
  if (allowed.any(path.startsWith)) return null;
  return web.isInstalled ? Routes.welcome : Routes.install;
}

import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/data/people_repository.dart';
import 'core/reminders/make_reminder_device.dart';
import 'core/reminders/reminders.dart';
import 'core/theme/appearance.dart';
import 'core/theme/appearance_store.dart';
import 'core/theme/emoji.dart';
import 'features/lock/app_lock.dart';
import 'features/lock/lock_device.dart';
import 'features/map/map_cache_native.dart'
    if (dart.library.js_interop) 'features/map/map_cache_web.dart';
import 'features/more/policy.dart';
import 'features/records.dart';
import 'features/sharing/arrivals.dart';
import 'features/welcome/first_run.dart';
import 'features/welcome/nudges.dart';

/// The whole app on this device. [open] gives the records. Only dev/ puts
/// something else in the place of a part.
Future<void> startResow(
  Future<LocalRecords> Function() open, {
  List<Override> instead = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Not awaited: the first frame does not wait for the records, but they get
  // ready next to it. "Try again" opens them anew.
  Future<LocalRecords>? early = open()..ignore();
  final emoji = loadOfferedEmoji();
  // Colours, font, Welcome and the lock must be right in the first frame, so
  // these few small values are read before it. The records are not.
  final prefs = await _openPrefs();
  final appearance = prefs == null ? null : await SavedAppearance.load(prefs);
  final vault = kIsWeb
      ? BrowserLockVault(prefs)
      : const PhoneLockVault() as LockVault;
  final lock = await readLock(vault);
  await emoji;
  runApp(
    ProviderScope(
      // A failure is shown with "Try again", not retried behind the scenes.
      retry: (_, _) => null,
      overrides: [
        openRecordsProvider.overrideWithValue(() {
          final opening = early ?? open();
          early = null;
          return opening;
        }),
        reminderDeviceProvider.overrideWithValue(makeReminderDevice()),
        if (appearance != null)
          appearanceStoreProvider.overrideWithValue(appearance),
        lockVaultProvider.overrideWithValue(vault),
        lockStartProvider.overrideWithValue(lock),
        if (prefs != null) ...[
          firstRunProvider.overrideWithValue(FirstRun.saved(prefs)),
          policySeenProvider.overrideWithValue(PolicySeen.saved(prefs)),
        ],
        nudgesOnProvider.overrideWithValue(true),
        // A browser opens a link as an ordinary address instead.
        if (!kIsWeb)
          incomingLinksProvider.overrideWithValue(AppLinks().uriLinkStream),
        ...instead,
      ],
      child: const ResowApp(),
    ),
  );
  unawaited(forgetOldMap());
}

/// Null when this device cannot keep small choices. Resow then starts with the
/// usual look.
Future<SharedPreferencesWithCache?> _openPrefs() async {
  try {
    return await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {
          ...appearanceKeys,
          firstRunKey,
          policyKey,
          BrowserLockVault.key,
        },
      ),
    );
  } on Object {
    return null;
  }
}

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/data/open_records.dart';
import 'core/theme/appearance.dart';
import 'core/theme/appearance_store.dart';
import 'features/lock/app_lock.dart';
import 'features/lock/lock_device.dart';
import 'features/records.dart';
import 'features/sharing/arrivals.dart';
import 'features/welcome/first_run.dart';
import 'features/welcome/nudges.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Colours, font, Welcome and the lock must be right in the first frame, so
  // these few small values are read before it. The records are not.
  final prefs = await _openPrefs();
  final appearance = prefs == null ? null : await SavedAppearance.load(prefs);
  final vault = kIsWeb
      ? BrowserLockVault(prefs)
      : const PhoneLockVault() as LockVault;
  final lock = await readLock(vault);
  runApp(
    ProviderScope(
      // A failure is shown with "Try again", not retried behind the scenes.
      retry: (_, _) => null,
      overrides: [
        openRecordsProvider.overrideWithValue(openRecords),
        if (appearance != null)
          appearanceStoreProvider.overrideWithValue(appearance),
        lockVaultProvider.overrideWithValue(vault),
        lockStartProvider.overrideWithValue(lock),
        if (prefs != null)
          firstRunProvider.overrideWithValue(FirstRun.saved(prefs)),
        nudgesOnProvider.overrideWithValue(true),
        // A browser opens a link as an ordinary address instead.
        if (!kIsWeb)
          incomingLinksProvider.overrideWithValue(AppLinks().uriLinkStream),
      ],
      child: const ResowApp(),
    ),
  );
}

/// Null when this device cannot keep small choices. Resow then starts with the
/// usual look.
Future<SharedPreferencesWithCache?> _openPrefs() async {
  try {
    return await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {...appearanceKeys, firstRunKey, BrowserLockVault.key},
      ),
    );
  } on Object {
    return null;
  }
}

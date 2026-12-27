import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'web_host_none.dart'
    if (dart.library.js_interop) 'web_host_browser.dart';

/// What the browser around the web app can do. In the Android app every answer
/// is no.
abstract interface class WebHost {
  /// Whether records are kept in a browser.
  bool get isWeb;
  bool get isIphone;

  /// Whether Resow was opened from its own icon.
  bool get isInstalled;

  /// Whether [install] can show the browser's own question.
  ValueListenable<bool> get canInstall;

  /// True when the reader said yes.
  Future<bool> install();

  /// A newer version has been downloaded. It starts once every Resow tab has
  /// been closed. See web/sw.js.
  ValueListenable<bool> get updateReady;

  /// The shared link Resow was opened with, once. web/index.html has already
  /// taken it out of the address and the history.
  String? takeLink();
}

final webHostProvider = Provider<WebHost>((ref) => createWebHost());

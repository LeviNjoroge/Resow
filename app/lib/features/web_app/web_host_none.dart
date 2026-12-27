import 'package:flutter/foundation.dart';

import 'web_host.dart';

WebHost createWebHost() => const _NoBrowser();

class _NoBrowser implements WebHost {
  const _NoBrowser();

  static final _never = ValueNotifier(false);

  @override
  bool get isWeb => false;
  @override
  bool get isIphone => false;
  @override
  bool get isInstalled => true;
  @override
  ValueListenable<bool> get canInstall => _never;
  @override
  Future<bool> install() async => false;
  @override
  ValueListenable<bool> get updateReady => _never;
  @override
  String? takeLink() => null;
}

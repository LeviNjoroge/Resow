import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'web_host.dart';

WebHost createWebHost() => _Browser();

/// Set by web/index.html before Flutter starts, because the browser may offer
/// to install long before the first screen.
@JS('resow')
external _Early? get _early;

extension type _Early._(JSObject _) implements JSObject {
  external _InstallEvent? install;
  external String? link;
}

extension type _InstallEvent._(JSObject _) implements web.Event {
  external JSPromise<JSAny?> prompt();
  external JSPromise<_Choice> get userChoice;
}

extension type _Choice._(JSObject _) implements JSObject {
  external String get outcome;
}

@JS('navigator.standalone')
external bool? get _iosStandalone;

class _Browser implements WebHost {
  _Browser() {
    void look(web.Event _) => canInstall.value = _early?.install != null;
    web.window
      ..addEventListener('resow-install', look.toJS)
      ..addEventListener('appinstalled', look.toJS);
    _watchForUpdates();
  }

  @override
  bool get isWeb => true;

  @override
  bool get isIphone {
    final browser = web.window.navigator;
    final agent = browser.userAgent;
    return RegExp('iPhone|iPad|iPod').hasMatch(agent) ||
        // An iPad says that it is a Mac, but no Mac has a touch screen.
        (agent.contains('Macintosh') && browser.maxTouchPoints > 1);
  }

  @override
  bool get isInstalled =>
      web.window.matchMedia('(display-mode: standalone)').matches ||
      (_iosStandalone ?? false);

  @override
  final ValueNotifier<bool> canInstall = ValueNotifier(_early?.install != null);

  @override
  Future<bool> install() async {
    final offer = _early?.install;
    if (offer == null) return false;
    // A browser lets each offer be used once.
    _early!.install = null;
    canInstall.value = false;
    await offer.prompt().toDart;
    return (await offer.userChoice.toDart).outcome == 'accepted';
  }

  @override
  final ValueNotifier<bool> updateReady = ValueNotifier(false);

  Future<void> _watchForUpdates() async {
    try {
      final workers = web.window.navigator.serviceWorker;
      final ready = await workers.ready.toDart;
      void look() => updateReady.value = ready.waiting != null;
      void found(web.Event _) => ready.installing?.addEventListener(
        'statechange',
        ((web.Event _) => look()).toJS,
      );
      ready.addEventListener('updatefound', found.toJS);
      look();
    } on Object {
      // A browser without workers has nothing kept to update.
    }
  }

  @override
  String? takeLink() {
    final link = _early?.link;
    _early?.link = null;
    return link;
  }
}

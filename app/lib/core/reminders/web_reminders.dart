import 'dart:math';

import 'package:uuid/uuid.dart';

import 'push_server.dart';
import 'reminder_device.dart';
import 'reminder_rules.dart';

/// One reminder the browser is to be woken for. Our server knows only [ref]
/// and the time. The words stay in this browser, where sw.js finds them.
typedef WaitingPush = ({
  String ref,
  String payload,
  String plan,
  String title,
  String body,
  DateTime at,
});

/// What a browser can do about reminders. In browser_push.dart for real.
abstract interface class BrowserPush {
  bool get supported;
  ReminderPermission get permission;
  Future<bool> ask();

  /// The address there is, or a new one.
  Future<PushAddress> subscribe();
  Future<void> unsubscribe();

  Future<List<WaitingPush>> waiting();
  Future<void> change({
    List<WaitingPush> add = const [],
    List<String> remove = const [],
  });

  /// Small values kept beside them. Null removes one.
  Future<String?> read(String name);
  Future<void> write(String name, String? value);

  /// Takes away what is shown about plans that are not in [open].
  Future<void> closeShown(Set<String> open);

  /// The payloads of reminders that were tapped.
  Stream<String> get tapped;
}

/// Reminders in the web app. A browser cannot wake itself, so our server sends
/// it a push message at the time, with nothing in it but a random ref.
class WebReminders implements ReminderDevice {
  WebReminders(this._browser, this._server, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final BrowserPush _browser;
  final PushServer _server;
  final DateTime Function() _now;

  static const _token = 'token';
  static const _address = 'address';
  static const _sent = 'sent';

  @override
  bool get available => _browser.supported;

  @override
  Future<ReminderPermission> permission() async => _browser.permission;

  @override
  Future<bool> turnOn() async {
    try {
      if (!await _browser.ask()) return false;
      await _register();
      return true;
    } on Object {
      throw const ReminderFailed();
    }
  }

  @override
  Future<void> turnOff() async {
    final token = await _browser.read(_token);
    if (token == null) return;
    try {
      await _server.remove(token);
    } on ReminderFailed {
      // The server forgets an address as soon as it no longer works.
    }
    await _browser.unsubscribe();
    await _browser.change(
      remove: [for (final one in await _browser.waiting()) one.ref],
    );
    for (final name in [_token, _address, _sent]) {
      await _browser.write(name, null);
    }
  }

  @override
  Future<void> Function()? get openSettings => null;

  @override
  Future<void> sync(List<Reminder> wanted, {required Set<String> open}) async {
    final stored = await _browser.waiting();
    if (wanted.isEmpty &&
        stored.isEmpty &&
        await _browser.read(_token) == null) {
      return;
    }
    await _browser.closeShown(open);

    final now = _now();
    final missing = {for (final one in wanted) one.payload: one};
    final kept = <WaitingPush>[];
    final gone = <WaitingPush>[];
    for (final one in stored) {
      if (missing.remove(one.payload) != null) {
        kept.add(one);
      } else if (one.at.isAfter(now) ||
          !open.contains(one.plan) ||
          now.difference(one.at) > const Duration(hours: 2)) {
        gone.add(one);
      }
      // Else it is just due: its message may still be on the way.
    }
    final added = [
      for (final one in missing.values)
        (
          ref: const Uuid().v4(),
          payload: one.payload,
          plan: one.plan,
          title: one.title,
          body: one.body,
          at: one.at,
        ),
    ];
    final last = int.tryParse(await _browser.read(_sent) ?? '');
    if (added.isEmpty &&
        !gone.any((one) => one.at.isAfter(now)) &&
        last != null &&
        now.millisecondsSinceEpoch - last < Duration.millisecondsPerDay) {
      await _browser.change(remove: [for (final one in gone) one.ref]);
      return;
    }
    // Here first. If the server cannot be reached, a cancelled visit already
    // has no words here, and the list is sent again next time.
    await _browser.write(_sent, null);
    await _browser.change(
      add: added,
      remove: [for (final one in gone) one.ref],
    );
    final times = {for (final one in kept.followedBy(added)) one.ref: one.at};
    var token = await _registered();
    if (!await _server.sync(token, times)) {
      token = await _register();
      if (!await _server.sync(token, times)) throw const ReminderFailed();
    }
    await _browser.write(_sent, '${now.millisecondsSinceEpoch}');
  }

  /// Browsers change the address now and then, without telling.
  Future<String> _registered() async {
    final token = await _browser.read(_token);
    final address = await _browser.subscribe();
    return token != null && await _browser.read(_address) == address.endpoint
        ? token
        : _register();
  }

  Future<String> _register() async {
    final random = Random.secure();
    final token =
        await _browser.read(_token) ??
        [
          for (var i = 0; i < 32; i++)
            random.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ].join();
    var address = await _browser.subscribe();
    if (!await _server.register(token, address)) {
      await _browser.unsubscribe();
      address = await _browser.subscribe();
      if (!await _server.register(token, address)) throw const ReminderFailed();
    }
    await _browser.write(_token, token);
    await _browser.write(_address, address.endpoint);
    return token;
  }

  @override
  Stream<String> get tapped => _browser.tapped;
}

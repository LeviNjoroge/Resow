import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart';

import '../backend.dart';
import 'push_server.dart';
import 'reminder_device.dart';
import 'web_reminders.dart';

/// The public half of the key our server signs with, from build settings. The
/// server's VAPID_PUBLIC_KEY must be the same.
const _pushKey = String.fromEnvironment('PUSH_PUBLIC_KEY');

ReminderDevice makeReminderDevice() => hasBackend && _pushKey != ''
    ? WebReminders(_Browser(), PushServer(url: supabaseUrl, key: supabaseKey))
    : const NoReminderDevice();

class _Browser implements BrowserPush {
  // sw.js opens the same store. Change both together.
  static const _waiting = 'waiting';
  static const _state = 'state';

  late final Future<IDBDatabase> _store = _openStore();

  @override
  bool get supported =>
      window.navigator.has('serviceWorker') &&
      window.has('PushManager') &&
      window.has('Notification');

  @override
  ReminderPermission get permission => switch (Notification.permission) {
    'granted' => ReminderPermission.allowed,
    'denied' => ReminderPermission.blocked,
    _ => ReminderPermission.notAsked,
  };

  @override
  Future<bool> ask() async =>
      (await Notification.requestPermission().toDart).toDart == 'granted';

  /// It is registered after the first picture, in flutter_bootstrap.js.
  Future<ServiceWorkerRegistration> get _worker => window
      .navigator
      .serviceWorker
      .ready
      .toDart
      .timeout(const Duration(seconds: 20));

  @override
  Future<PushAddress> subscribe() async {
    final manager = (await _worker).pushManager;
    final found =
        await manager.getSubscription().toDart ??
        await manager
            .subscribe(
              PushSubscriptionOptionsInit(
                userVisibleOnly: true,
                applicationServerKey: _pushKey.toJS,
              ),
            )
            .toDart;
    String key(String name) => base64Url
        .encode(found.getKey(name)!.toDart.asUint8List())
        .replaceAll('=', '');
    return (endpoint: found.endpoint, p256dh: key('p256dh'), auth: key('auth'));
  }

  @override
  Future<void> unsubscribe() async {
    final found = await (await _worker).pushManager.getSubscription().toDart;
    await found?.unsubscribe().toDart;
  }

  @override
  Future<void> closeShown(Set<String> open) async {
    final shown = await (await _worker).getNotifications().toDart;
    for (final one in shown.toDart) {
      if (one.tag != '' && !open.contains(one.tag)) one.close();
    }
  }

  @override
  Future<List<WaitingPush>> waiting() async {
    final rows = await _do(_waiting, 'readonly', (store) => store.getAll());
    return [
      for (final row in (rows! as JSArray<JSObject>).toDart)
        (
          ref: _text(row, 'ref'),
          payload: _text(row, 'payload'),
          plan: _text(row, 'plan'),
          title: _text(row, 'title'),
          body: _text(row, 'body'),
          at: DateTime.fromMillisecondsSinceEpoch(
            row.getProperty<JSNumber>('at'.toJS).toDartInt,
          ),
        ),
    ];
  }

  String _text(JSObject row, String name) =>
      row.getProperty<JSString>(name.toJS).toDart;

  @override
  Future<void> change({
    List<WaitingPush> add = const [],
    List<String> remove = const [],
  }) async {
    for (final ref in remove) {
      await _do(_waiting, 'readwrite', (store) => store.delete(ref.toJS));
    }
    for (final one in add) {
      final row = JSObject()
        ..['ref'] = one.ref.toJS
        ..['payload'] = one.payload.toJS
        ..['plan'] = one.plan.toJS
        ..['title'] = one.title.toJS
        ..['body'] = one.body.toJS
        ..['at'] = one.at.millisecondsSinceEpoch.toJS;
      await _do(_waiting, 'readwrite', (store) => store.put(row));
    }
  }

  @override
  Future<String?> read(String name) async {
    final value = await _do(
      _state,
      'readonly',
      (store) => store.get(name.toJS),
    );
    return (value as JSString?)?.toDart;
  }

  @override
  Future<void> write(String name, String? value) => _do(
    _state,
    'readwrite',
    (store) => value == null
        ? store.delete(name.toJS)
        : store.put(value.toJS, name.toJS),
  );

  /// sw.js writes down what was tapped, then opens the app or tells it.
  @override
  Stream<String> get tapped async* {
    final told = StreamController<void>()..add(null);
    final listener = ((Event _) => told.add(null)).toJS;
    window.navigator.serviceWorker.addEventListener('message', listener);
    try {
      await for (final _ in told.stream) {
        final payload = await read('tapped');
        if (payload == null) continue;
        await write('tapped', null);
        yield payload;
      }
    } finally {
      window.navigator.serviceWorker.removeEventListener('message', listener);
    }
  }

  Future<IDBDatabase> _openStore() async {
    final request = window.indexedDB.open('resow-reminders', 1);
    request.onupgradeneeded = (Event _) {
      final made = request.result! as IDBDatabase;
      made
        ..createObjectStore(
          _waiting,
          IDBObjectStoreParameters(keyPath: 'ref'.toJS),
        )
        ..createObjectStore(_state);
    }.toJS;
    return (await _answer(request))! as IDBDatabase;
  }

  Future<JSAny?> _do(
    String store,
    String mode,
    IDBRequest Function(IDBObjectStore) ask,
  ) async => _answer(
    ask((await _store).transaction(store.toJS, mode).objectStore(store)),
  );

  Future<JSAny?> _answer(IDBRequest request) {
    final done = Completer<JSAny?>();
    request
      ..onsuccess = ((Event _) => done.complete(request.result)).toJS
      ..onerror = ((Event _) => done.completeError(
        const ReminderFailed(),
      )).toJS;
    return done.future;
  }
}

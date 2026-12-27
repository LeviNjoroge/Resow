import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resow/core/reminders/push_server.dart';
import 'package:resow/core/reminders/reminders.dart';
import 'package:resow/core/reminders/web_reminders.dart';

class _Browser implements BrowserPush {
  final rows = <String, WaitingPush>{};
  final state = <String, String>{};
  final shown = <String>{};
  var allows = true;
  var addresses = 0;
  var subscribed = false;

  @override
  bool get supported => true;
  @override
  ReminderPermission get permission => ReminderPermission.allowed;
  @override
  Future<bool> ask() async => allows;
  @override
  Future<PushAddress> subscribe() async {
    if (!subscribed) addresses++;
    subscribed = true;
    return (endpoint: 'https://push/$addresses', p256dh: 'p', auth: 'a');
  }

  @override
  Future<void> unsubscribe() async => subscribed = false;
  @override
  Future<List<WaitingPush>> waiting() async => [...rows.values];
  @override
  Future<void> change({
    List<WaitingPush> add = const [],
    List<String> remove = const [],
  }) async {
    remove.forEach(rows.remove);
    for (final one in add) {
      rows[one.ref] = one;
    }
  }

  @override
  Future<String?> read(String name) async => state[name];
  @override
  Future<void> write(String name, String? value) async =>
      value == null ? state.remove(name) : state[name] = value;
  @override
  Future<void> closeShown(Set<String> open) async =>
      shown.removeWhere((plan) => !open.contains(plan));
  @override
  Stream<String> get tapped => const Stream.empty();
}

/// Answers as the functions do. supabase/tests checks the real ones.
class _Server {
  final calls = <String>[];
  final bodies = <String>[];
  String? device;
  List<Object?> times = [];
  var online = true;
  final refused = <String>{};

  Future<http.Response> answer(http.Request request) async {
    if (!online) throw http.ClientException('no internet');
    final name = request.url.pathSegments.last;
    calls.add(name);
    bodies.add(request.body);
    expect(request.headers['apikey'], 'public');
    final body = jsonDecode(request.body) as Map;
    if (name == 'register-push') {
      if (body['remove'] == true) {
        device = null;
        times = [];
      } else if (refused.contains(body['endpoint'])) {
        return http.Response('', 409);
      } else {
        device = body['endpoint'] as String;
      }
      return http.Response('', 204);
    }
    if (device == null) return http.Response('', 404);
    times = body['times'] as List;
    return http.Response('', 204);
  }
}

final _now = DateTime(2026, 12, 27, 9);

Reminder _reminder(
  String plan, {
  Duration after = const Duration(hours: 5),
  String title = 'Time to resow with Mary',
}) => Reminder(
  key: '$plan/60',
  at: _now.add(after),
  title: title,
  body: 'Today, 2:00 pm',
  personId: 'person-1',
  opens: ReminderOpens.person,
);

void main() {
  late _Browser browser;
  late _Server server;
  late WebReminders web;
  late DateTime now;

  setUp(() {
    browser = _Browser();
    server = _Server();
    now = _now;
    web = WebReminders(
      browser,
      PushServer(
        url: 'https://server.example',
        key: 'public',
        client: MockClient(server.answer),
      ),
      now: () => now,
    );
  });

  test('the server gets a random ref and a time, never a word', () async {
    expect(await web.turnOn(), isTrue);
    await web.sync([_reminder('a')], open: {'a'});
    final row = browser.rows.values.single;
    expect(row.title, 'Time to resow with Mary');
    expect(server.times.single, {
      'ref': row.ref,
      'at': _reminder('a').at.toUtc().toIso8601String(),
    });
    for (final body in server.bodies) {
      expect(body, isNot(contains('Mary')));
      expect(body, isNot(contains('person-1')));
      expect(body, isNot(contains('2:00')));
    }
    expect(row.ref, isNot(contains('a/60')));
  });

  test('calls only when something changed, or once a day', () async {
    await web.turnOn();
    await web.sync([_reminder('a')], open: {'a'});
    server.calls.clear();
    await web.sync([_reminder('a')], open: {'a'});
    expect(server.calls, isEmpty);
    now = _now.add(const Duration(days: 1));
    await web.sync(
      [_reminder('a', after: const Duration(days: 2))],
      open: {'a'},
    );
    expect(server.calls, ['sync-reminders']);
    server.calls.clear();
    now = now.add(const Duration(hours: 24));
    await web.sync(
      [_reminder('a', after: const Duration(days: 2))],
      open: {'a'},
    );
    expect(server.calls, ['sync-reminders']);
  });

  test('new words get a new ref, and the old one means nothing', () async {
    await web.turnOn();
    await web.sync([_reminder('a')], open: {'a'});
    final old = browser.rows.keys.single;
    await web.sync(
      [_reminder('a', title: 'You have a visit planned')],
      open: {'a'},
    );
    expect(browser.rows.values.single.title, 'You have a visit planned');
    expect(browser.rows, isNot(contains(old)));
  });

  test('without internet a cancelled visit still has no words here', () async {
    await web.turnOn();
    await web.sync([_reminder('a'), _reminder('b')], open: {'a', 'b'});
    browser.shown.addAll({'a', 'b'});
    server.online = false;
    await expectLater(
      web.sync([_reminder('b')], open: {'b'}),
      throwsA(isA<ReminderFailed>()),
    );
    expect(browser.rows.values.single.plan, 'b');
    expect(browser.shown, {'b'});
    expect(server.times, hasLength(2));

    server.online = true;
    await web.sync([_reminder('b')], open: {'b'});
    expect(server.times, hasLength(1));
  });

  test('the words of one that is just due wait for its message', () async {
    await web.turnOn();
    final due = _reminder('a', after: const Duration(minutes: 1));
    await web.sync([due], open: {'a'});
    now = _now.add(const Duration(minutes: 2));
    await web.sync([], open: {'a'});
    expect(browser.rows, hasLength(1));
    now = _now.add(const Duration(hours: 3));
    await web.sync([], open: {'a'});
    expect(browser.rows, isEmpty);
  });

  test(
    'registers again when it was forgotten or the address changed',
    () async {
      await web.turnOn();
      server.device = null;
      await web.sync([_reminder('a')], open: {'a'});
      expect(server.device, 'https://push/1');
      expect(server.times, hasLength(1));

      browser.subscribed = false;
      await web.sync([_reminder('b')], open: {'b'});
      expect(server.device, 'https://push/2');

      server.refused.add('https://push/2');
      server.device = null;
      await web.sync([_reminder('c')], open: {'c'});
      expect(server.device, 'https://push/3');
    },
  );

  test('refused, no internet, and turning off', () async {
    browser.allows = false;
    expect(await web.turnOn(), isFalse);
    expect(server.calls, isEmpty);
    await web.sync([], open: {});
    expect(server.calls, isEmpty, reason: 'never turned on');

    browser.allows = true;
    server.online = false;
    await expectLater(web.turnOn(), throwsA(isA<ReminderFailed>()));
    server.online = true;
    await web.turnOn();
    await web.sync([_reminder('a')], open: {'a'});

    server.online = false;
    await web.turnOff();
    expect(browser.subscribed, isFalse);
    expect(browser.rows, isEmpty);
    expect(browser.state, isEmpty);
  });
}

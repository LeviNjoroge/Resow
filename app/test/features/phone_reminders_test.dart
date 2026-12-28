import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resow/core/reminders/phone_reminders.dart';
import 'package:resow/core/reminders/reminders.dart';

/// Answers the plugin as Android does, as far as its own code shows.
class _Android {
  final waiting = <int, Map<Object?, Object?>>{};
  final shown = <(int, String?)>{};
  var enabled = true;
  Map<String, Object?>? launch;

  Future<Object?> answer(MethodCall call) async {
    final args = call.arguments;
    switch (call.method) {
      case 'initialize':
        return true;
      case 'areNotificationsEnabled' || 'requestNotificationsPermission':
        return enabled;
      case 'zonedSchedule':
        waiting[(args as Map)['id']! as int] = args;
      case 'cancel':
        final id = (args as Map)['id']! as int;
        waiting.remove(id);
        shown.remove((id, args['tag'] as String?));
      case 'cancelAll':
        waiting.clear();
        shown.clear();
      case 'pendingNotificationRequests':
        return [
          for (final MapEntry(:key, :value) in waiting.entries)
            {
              'id': key,
              'title': value['title'],
              'body': value['body'],
              'payload': value['payload'],
            },
        ];
      case 'getActiveNotifications':
        return [
          for (final (id, tag) in shown) {'id': id, 'tag': tag},
        ];
      case 'getNotificationAppLaunchDetails':
        return launch;
    }
    return null;
  }
}

Reminder _reminder(String plan, int hour, {String title = 'Visit'}) => Reminder(
  key: '$plan/60',
  at: DateTime(2100, 1, 4, hour),
  title: title,
  body: 'Today',
  personId: 'mary',
  opens: ReminderOpens.person,
);

void main() {
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late _Android android;
  late PhoneReminders phone;

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    android = _Android();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      android.answer,
    );
    phone = PhoneReminders();
  });

  test('schedules only what changed, without exact alarms', () async {
    final (a, b) = (_reminder('a', 9), _reminder('b', 10));
    await phone.sync([a, b], open: {'a', 'b'});
    expect(android.waiting, hasLength(2));
    final first = android.waiting.values.first;
    expect(first['payload'], a.payload);
    final details = first['platformSpecifics']! as Map;
    expect(details['scheduleMode'], 'inexactAllowWhileIdle');
    expect(details['tag'], 'a');
    expect(DateTime.parse('${first['scheduledDateTime']}Z').toLocal(), a.at);

    final kept = android.waiting.entries
        .firstWhere((e) => e.value['payload'] == a.payload)
        .value;
    await phone.sync([a, _reminder('b', 11)], open: {'a', 'b'});
    expect(android.waiting, hasLength(2));
    expect(android.waiting.values, contains(same(kept)));

    // New words, for example after hiding names, replace the waiting ones.
    await phone.sync([_reminder('a', 9, title: 'Hidden')], open: {'a'});
    expect(android.waiting.values.single['title'], 'Hidden');
  });

  test('a moment that has just passed does not stop the others', () async {
    final passed = Reminder(
      key: 'a/60',
      at: DateTime.now().subtract(const Duration(seconds: 1)),
      title: 'Visit',
      body: 'Today',
      personId: 'mary',
      opens: ReminderOpens.person,
    );
    final next = _reminder('b', 9);
    await phone.sync([passed, next], open: {'a', 'b'});
    expect(android.waiting.values.single['payload'], next.payload);
  });

  test('takes away what was shown about a visit that is done', () async {
    android.shown.addAll([(1, 'a'), (2, 'b'), (3, null)]);
    await phone.sync(const [], open: {'b'});
    expect(android.shown, {(2, 'b'), (3, null)});
  });

  test('two reminders never share a number', () async {
    final a = _reminder('a', 9);
    android.waiting[numberFor(a.payload)] = {'payload': 'kept'};
    // Something already holds that number and is wanted too.
    final other = _reminder('b', 9);
    android.waiting[numberFor(a.payload)] = {'payload': other.payload};
    await phone.sync([a, other], open: {'a', 'b'});
    expect(android.waiting.values.map((r) => r['payload']), {
      a.payload,
      other.payload,
    });
  });

  test('permission, turning off, and the tap that opened the app', () async {
    expect(await phone.permission(), ReminderPermission.allowed);
    android.enabled = false;
    expect(await phone.permission(), ReminderPermission.notAsked);
    expect(await phone.turnOn(), isFalse);
    await phone.sync([_reminder('a', 9)], open: {'a'});
    await phone.turnOff();
    expect(android.waiting, isEmpty);

    android.launch = {
      'notificationLaunchedApp': true,
      'notificationResponse': {'notificationResponseType': 0, 'payload': 'x'},
    };
    expect(await phone.tapped.first, 'x');
  });
}

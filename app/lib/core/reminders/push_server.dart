import 'dart:convert';

import 'package:http/http.dart' as http;

import 'reminder_device.dart';

/// Where a browser's push service takes messages, and the keys that lock them.
typedef PushAddress = ({String endpoint, String p256dh, String auth});

/// The two functions on our server that the web app calls. It learns an
/// address, times and random refs: never a name. See docs/BACKEND_SCHEMA.md.
class PushServer {
  PushServer({required this.url, required this.key, http.Client? client})
    : _client = client ?? http.Client();

  final String url;
  final String key;
  final http.Client _client;

  /// False when this address belongs to another token.
  Future<bool> register(String token, PushAddress address) async =>
      switch (await _call('register-push', {
        'token': token,
        'endpoint': address.endpoint,
        'p256dh': address.p256dh,
        'auth': address.auth,
      })) {
        204 => true,
        409 => false,
        _ => throw const ReminderFailed(),
      };

  Future<void> remove(String token) async {
    final status = await _call('register-push', {
      'token': token,
      'remove': true,
    });
    if (status != 204) throw const ReminderFailed();
  }

  /// Replaces the times. False when the server does not know this browser.
  Future<bool> sync(String token, Map<String, DateTime> times) async =>
      switch (await _call('sync-reminders', {
        'token': token,
        'times': [
          for (final MapEntry(key: ref, value: at) in times.entries)
            {'ref': ref, 'at': at.toUtc().toIso8601String()},
        ],
      })) {
        204 => true,
        404 => false,
        _ => throw const ReminderFailed(),
      };

  Future<int> _call(String name, Map<String, Object> body) async {
    try {
      final answer = await _client
          .post(
            Uri.parse('$url/functions/v1/$name'),
            headers: {'apikey': key, 'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      return answer.statusCode;
    } on Object {
      throw const ReminderFailed();
    }
  }
}

import 'reminder_rules.dart';

enum ReminderPermission { allowed, blocked, notAsked }

/// Reminders could not be turned on, for a reason that may pass.
class ReminderFailed implements Exception {
  const ReminderFailed();
}

/// What shows reminders: the phone itself, or the browser with our server.
abstract interface class ReminderDevice {
  /// False when this device or this build cannot remind at all.
  bool get available;

  Future<ReminderPermission> permission();

  /// Shows the system's question if it has to. True when allowed. Call it only
  /// from a tap, after the explanation. Throws [ReminderFailed].
  Future<bool> turnOn();

  /// Forgets every reminder, and on the web the address used to send them.
  Future<void> turnOff();

  /// Null where the app cannot open them.
  Future<void> Function()? get openSettings;

  /// Makes what is scheduled match [wanted]. [open] are the ids of the plans
  /// still open: what was already shown about any other is taken away.
  Future<void> sync(List<Reminder> wanted, {required Set<String> open});

  /// The payloads of reminders that were tapped, starting with the one that
  /// opened the app.
  Stream<String> get tapped;
}

class NoReminderDevice implements ReminderDevice {
  const NoReminderDevice();

  @override
  bool get available => false;
  @override
  Future<ReminderPermission> permission() async => ReminderPermission.notAsked;
  @override
  Future<bool> turnOn() async => false;
  @override
  Future<void> turnOff() async {}
  @override
  Future<void> Function()? get openSettings => null;
  @override
  Future<void> sync(List<Reminder> wanted, {required Set<String> open}) async {}
  @override
  Stream<String> get tapped => const Stream.empty();
}

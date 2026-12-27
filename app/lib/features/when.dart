import 'package:flutter/widgets.dart';

import '../core/data/models.dart';

const weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Keeps "2:00 pm" and "12 December" on one line.
const _join = '\u00A0';

/// Days and times in words. Follows the phone's 24-hour setting.
class When {
  const When({required this.now, this.clock24 = false});

  factory When.of(BuildContext context, DateTime now) =>
      When(now: now, clock24: MediaQuery.alwaysUse24HourFormatOf(context));

  final DateTime now;
  final bool clock24;

  DateTime get _today => DateTime.utc(now.year, now.month, now.day);

  String time(int hour, int minute) {
    final mm = minute.toString().padLeft(2, '0');
    if (clock24) return '${hour.toString().padLeft(2, '0')}:$mm';
    return '${(hour + 11) % 12 + 1}:$mm$_join${hour < 12 ? 'am' : 'pm'}';
  }

  String slotTime(LocalSlot slot) => time(slot.hour, slot.minute);

  /// "Overdue since Tuesday", or a date once a weekday would be unclear.
  String overdue(LocalSlot slot) {
    final days = _today.difference(slot.dayUtc).inDays;
    if (days <= 6) return 'Overdue since ${weekdays[slot.dayUtc.weekday - 1]}';
    // The year only matters when the same date could mean two years.
    final year = days > 330 ? '$_join${slot.year}' : '';
    return 'Overdue since ${slot.day}$_join${months[slot.month - 1]}$year';
  }

  /// "Saturday, 2:00 pm" within the coming six days, otherwise
  /// "Saturday 9 January, 2:00 pm".
  String planned(LocalSlot slot) {
    final days = slot.dayUtc.difference(_today).inDays;
    final weekday = weekdays[slot.dayUtc.weekday - 1];
    final day = switch (days) {
      0 => 'Today',
      > 0 && <= 6 => weekday,
      _ =>
        '$weekday ${slot.day}$_join${months[slot.month - 1]}'
            '${days > 330 ? '$_join${slot.year}' : ''}',
    };
    return '$day, ${slotTime(slot)}';
  }
}

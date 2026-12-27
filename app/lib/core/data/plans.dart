/// Plain values for planning, hours and the map. No Flutter, no database.
library;

import 'models.dart';
import 'people_repository.dart';

/// One line under the calendar: a plan still open, or a visit already made.
class DayVisit {
  const DayVisit({
    required this.personId,
    required this.name,
    required this.slot,
    this.visitId,
    this.outcome,
    this.coveringFor,
  });

  final String personId;
  final String name;
  final LocalSlot slot;

  /// Null while the visit is only planned.
  final String? visitId;
  final VisitOutcome? outcome;

  /// The friend this person belongs to, when the reader is covering.
  final String? coveringFor;
}

/// Time in the ministry on one day.
class MinistryTime {
  const MinistryTime(this.minutes, [this.note]);
  final int minutes;
  final String? note;
}

/// Everything the Schedule shows about one month, by day of the month.
class MonthView {
  const MonthView({required this.visits, required this.time});

  /// Earliest first.
  final Map<int, List<DayVisit>> visits;
  final Map<int, MinistryTime> time;

  Set<int> get marked => {...visits.keys, ...time.keys};
  int get minutes => time.values.fold(0, (sum, day) => sum + day.minutes);
}

/// The month in three numbers.
class MonthSummary {
  const MonthSummary({
    required this.visits,
    required this.studies,
    required this.minutes,
  });

  /// Times the reader met someone. Not at home and visits a friend made on the
  /// reader's behalf are left out.
  final int visits;

  /// People studied with, each counted once.
  final int studies;
  final int minutes;
}

/// An open plan, for the screen that makes or moves it.
class OpenPlan {
  const OpenPlan({required this.id, required this.slot, this.before});

  final String id;
  final LocalSlot slot;

  /// Minutes before the visit. Null means whatever the settings say, and empty
  /// means none.
  final List<int>? before;
}

enum PioneerKind { regular, auxiliary, campaign }

/// Pioneer mode. Off when [kind] is null.
class PioneerSetting {
  const PioneerSetting({this.kind, this.goalHours});

  final PioneerKind? kind;

  /// Hours a month. Null until the reader has typed one.
  final int? goalHours;
}

/// Someone with a place on the map.
class PinnedPerson {
  const PinnedPerson({
    required this.id,
    required this.name,
    required this.status,
    required this.stage,
    required this.pin,
    this.avatar,
    this.address,
    this.due,
    this.coveringFor,
    this.withFriend,
  });

  final String id;

  /// Empty for Do not call, which erases it.
  final String name;
  final PersonStatus status;
  final Stage stage;
  final ({double latitude, double longitude}) pin;
  final ({AvatarKind kind, String value})? avatar;
  final String? address;
  final LocalSlot? due;
  final String? coveringFor;

  /// The friend visiting for the reader, when known.
  final String? withFriend;
}

/// What the reader chose about reminders. One place for the defaults.
class ReminderChoices {
  const ReminderChoices({
    this.wanted = false,
    this.asked = false,
    this.before = const [oneDay, oneHour],
    this.nudgeAfter = oneHour,
    this.showNames = false,
  });

  static const oneDay = 24 * 60;
  static const oneHour = 60;

  /// Turned on in the app. The phone may still refuse.
  final bool wanted;

  /// The explanation has been shown once.
  final bool asked;

  /// Minutes before a visit, longest first.
  final List<int> before;

  /// Minutes after a planned visit until the reader is asked to log it.
  final int nudgeAfter;

  /// Off until the reader says so: the phone keeps the words of a waiting
  /// reminder outside the encrypted records.
  final bool showNames;
}

/// An open plan with someone who may be visited, for making reminders.
class PlanToRemember {
  const PlanToRemember({
    required this.id,
    required this.personId,
    required this.name,
    required this.slot,
    this.before,
    this.nudgeAfter,
  });

  final String id;
  final String personId;
  final String name;
  final LocalSlot slot;

  /// Null means the choice in the settings.
  final List<int>? before;
  final int? nudgeAfter;
}

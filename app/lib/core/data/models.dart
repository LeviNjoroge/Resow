/// Plain values shared by the screens and the records. No Flutter, no database.
library;

enum VisitOutcome { met, notHome }

/// Why a save did not happen, so the screen can say something useful.
enum SaveProblem { storageFull, unknown }

class SaveFailed implements Exception {
  const SaveFailed(this.problem);
  final SaveProblem problem;
}

/// A local wall-clock day and time, as the reader sees it. Never converted to
/// UTC: a visit planned for 2:00 pm stays at 2:00 pm if the time zone changes.
class LocalSlot implements Comparable<LocalSlot> {
  const LocalSlot(this.year, this.month, this.day, this.hour, this.minute);

  LocalSlot.of(DateTime t) : this(t.year, t.month, t.day, t.hour, t.minute);

  final int year;
  final int month;
  final int day;
  final int hour;
  final int minute;

  /// Midnight on this day. Built in UTC only so that day arithmetic is exact.
  DateTime get dayUtc => DateTime.utc(year, month, day);

  @override
  int compareTo(LocalSlot other) {
    final byDay = dayUtc.compareTo(other.dayUtc);
    if (byDay != 0) return byDay;
    return (hour * 60 + minute).compareTo(other.hour * 60 + other.minute);
  }

  @override
  bool operator ==(Object other) => other is LocalSlot && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(year, month, day, hour, minute);
}

/// One person who is due today or earlier.
class DueVisit {
  const DueVisit({
    required this.personId,
    required this.name,
    required this.slot,
    this.nextTopic,
    this.coveringFor,
  });

  final String personId;
  final String name;
  final LocalSlot slot;

  /// What to pick up from, taken from the most recent visit that set one.
  final String? nextTopic;

  /// The friend this person belongs to, when the reader is covering.
  final String? coveringFor;
}

/// Everything the Today screen needs, read in one go.
class TodayView {
  const TodayView({
    required this.hasPeople,
    required this.today,
    required this.overdue,
  });

  final bool hasPeople;

  /// Planned for today, earliest first.
  final List<DueVisit> today;

  /// Planned before today and still open, longest overdue first.
  final List<DueVisit> overdue;
}

/// What the Log visit screen needs about a person.
class LogContext {
  const LogContext({
    required this.personId,
    required this.name,
    required this.suggestedNext,
    this.draft,
  });

  final String personId;
  final String name;

  /// An open plan after today if there is one. Otherwise the person's best day
  /// and time, or the same weekday and time next week.
  final LocalSlot suggestedNext;
  final VisitDraft? draft;
}

/// Something left or shown: a title, and a link if it has one.
typedef Item = ({String title, String? link});

/// Whether two are the same thing. A link says more than a title.
bool isSameItem(Item a, Item b) => a.link != null || b.link != null
    ? a.link == b.link
    : a.title.toLowerCase() == b.title.toLowerCase();

/// Words kept when Log visit is closed without saving.
class VisitDraft {
  const VisitDraft({
    this.discussed = '',
    this.nextTopic = '',
    this.next,
    this.decideLater = false,
    this.items = const [],
  });

  final String discussed;
  final String nextTopic;

  /// Null means the suggestion has not been changed, unless [decideLater].
  final LocalSlot? next;
  final bool decideLater;

  /// Left or shown, in the order they were added.
  final List<Item> items;
}

class NewVisit {
  const NewVisit({
    required this.personId,
    required this.outcome,
    this.discussed = '',
    this.nextTopic = '',
    this.next,
    this.items = const [],
  });

  final String personId;
  final VisitOutcome outcome;
  final String discussed;
  final String nextTopic;

  /// The next visit to plan. Null means decide later.
  final LocalSlot? next;

  /// Left or shown, in the order they were added.
  final List<Item> items;
}

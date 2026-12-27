import '../../core/data/models.dart';
import '../../core/data/people_repository.dart';
import '../../core/data/person_records.dart';
import '../when.dart';

const _join = '\u00A0';

/// How to find someone, in one line.
String placeOf(PersonDetails details) =>
    details.address ?? details.locationNotes ?? '';

const _titles = {
  'mama', 'baba', 'mzee', 'mr', 'mrs', 'ms', 'miss', 'dr', 'bibi', 'babu', //
};

/// What to call someone in a sentence. "Mary" for "Mary Wanjiru" and for "Mary,
/// green door", but all of "Mama Njeri at the fruit stall" and "Blue gate".
String shortName(String name) {
  final start = name.split(',').first.trim();
  final words = start.split(RegExp(r'\s+'));
  bool isName(String word) =>
      word.isNotEmpty && word[0] != word[0].toLowerCase();
  final first = words.first.replaceAll('.', '').toLowerCase();
  if (words.length > 3 || !words.every(isName) || _titles.contains(first)) {
    return start.isEmpty ? name : start;
  }
  return words.first;
}

/// "Once", "twice", then "3 times".
String _times(int n) => switch (n) {
  1 => 'once',
  2 => 'twice',
  _ => '$n times',
};

String _count(int n) => switch (n) {
  3 => 'three',
  6 => 'six',
  9 => 'nine',
  _ => '$n',
};

extension PeopleWords on When {
  /// "19 December", with the year once the same date could mean two.
  String day(DateTime moment) {
    final local = moment.toLocal();
    final day = DateTime.utc(local.year, local.month, local.day);
    final ago = DateTime.utc(now.year, now.month, now.day).difference(day);
    return '${day.day}$_join${months[day.month - 1]}'
        '${ago.inDays.abs() > 330 ? '$_join${day.year}' : ''}';
  }

  bool _isLate(LocalSlot slot) =>
      slot.dayUtc.isBefore(DateTime.utc(now.year, now.month, now.day));

  /// "Today, 2:00 pm, for Daniel" or "Overdue since Tuesday".
  String due(PersonSummary person) {
    final slot = person.due;
    if (slot == null) return 'Nothing planned';
    final friend = person.coveringFor;
    return '${_isLate(slot) ? overdue(slot) : planned(slot)}'
        '${friend == null ? '' : ', for $friend'}';
  }

  /// The line under a name in a list.
  String line(PersonSummary person) => switch (person.status) {
    PersonStatus.doNotCall => person.address ?? '',
    PersonStatus.doNotReturn => 'You stopped visiting',
    PersonStatus.handedOver => 'With a friend',
    PersonStatus.active => switch (person.due) {
      final slot? when person.stage == Stage.study && !_isLate(slot) =>
        due(person).startsWith('Today')
            ? 'Study today${due(person).substring(5)}'
            : 'Study on ${due(person)}',
      _ => due(person),
    },
  };

  /// "19 December", "6 December, not at home" or "13 December, by Daniel".
  String visit(PastVisit visit) => [
    day(visit.happenedAt),
    if (visit.outcome == VisitOutcome.notHome) 'not at home',
    if (visit.authorName case final friend?) 'by $friend',
  ].join(', ');

  /// "You called on three Sundays around 2:00 pm. Nobody was home."
  String misses(Misses misses) => switch (misses.usual) {
    (:final weekday, :final hour, :final minute) =>
      'You called on three ${weekdays[weekday - 1]}s around '
          '${time(hour, minute)}. Nobody was home.',
    null =>
      'You called ${_count(misses.count)} times in a row. Nobody was home.',
  };

  /// "Saturday, 2:00 pm", or either half alone.
  String best(int? day, ({int hour, int minute})? at) => day == null
      ? 'Not set'
      : [
          weekdays[day - 1],
          if (at != null) time(at.hour, at.minute),
        ].join(', ');
}

/// A Do not call person has no name any more.
String nameOf(PersonSummary person) =>
    person.status == PersonStatus.doNotCall ? 'Do not call' : person.name;

/// "Lesson 8, from question 3", or the words as they were typed.
String lessonWords(Study study) => study.lesson.startsWith(RegExp(r'\d'))
    ? 'Lesson ${study.lesson}'
    : study.lesson;

enum Seed { met, notHome, study }

/// Oldest first. Visits from [studySince] on are Bible studies.
List<Seed> seedsOf(List<PastVisit> newestFirst, DateTime? studySince) => [
  for (final visit in newestFirst.reversed)
    visit.outcome == VisitOutcome.notHome
        ? Seed.notHome
        : studySince != null && !visit.happenedAt.isBefore(studySince)
        ? Seed.study
        : Seed.met,
];

/// "Met 3 times, not at home once, then 3 Bible studies".
String seedWords(List<Seed> seeds) {
  int count(Seed seed) => seeds.where((s) => s == seed).length;
  final met = count(Seed.met), missed = count(Seed.notHome);
  final studies = count(Seed.study);
  final words = [
    if (met > 0) 'met ${_times(met)}',
    if (missed > 0) 'not at home ${_times(missed)}',
    if (studies > 0)
      '${met + missed > 0 ? 'then ' : ''}$studies Bible '
          '${studies == 1 ? 'study' : 'studies'}',
  ].join(', ');
  return words.isEmpty ? '' : words[0].toUpperCase() + words.substring(1);
}

/// "0:42".
String length(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

import 'dart:async';

import 'models.dart';
import 'records_repository.dart';

/// Records kept only while the app is open: for previews, tests and design
/// review. Everyone here is invented.
class MemoryRecords implements RecordsRepository {
  MemoryRecords({required this.now});

  /// The people in the drawings, planned around the day [now] gives.
  factory MemoryRecords.sample({required DateTime Function() now}) {
    final t = now();
    LocalSlot at(int days, int hour, int minute) =>
        LocalSlot.of(DateTime(t.year, t.month, t.day + days, hour, minute));
    return MemoryRecords(now: now)
      ..add(
        id: 'mary',
        name: 'Mary Wanjiru',
        plan: at(0, 14, 0),
        nextTopic: 'Pick up at why we can trust the Bible.',
        bestWeekday: DateTime.saturday,
      )
      ..add(
        id: 'grace',
        name: 'Grace Achieng',
        plan: at(0, 16, 30),
        nextTopic: 'Ask how the interview went.',
        coveringFor: 'Daniel',
      )
      ..add(id: 'peter', name: 'Peter Otieno', plan: at(-5, 17, 0));
  }

  final DateTime Function() now;

  /// Set to make the next saves fail.
  SaveProblem? failWith;

  /// Set to make every save take this long.
  Duration delay = Duration.zero;

  final _people = <String, _Person>{};
  final _undo = <String, void Function()>{};
  final _changes = StreamController<void>.broadcast();
  var _nextId = 0;

  /// How many visits have been saved and not undone.
  int get visitCount =>
      _people.values.fold(0, (sum, p) => sum + p.visits.length);

  NewVisit? lastVisit(String personId) => _people[personId]?.visits.lastOrNull;

  VisitDraft? draftOf(String personId) => _people[personId]?.draft;

  void add({
    required String id,
    required String name,
    LocalSlot? plan,
    String? nextTopic,
    String? coveringFor,
    int? bestWeekday,
    VisitDraft? draft,
  }) {
    _people[id] = _Person(name, coveringFor, bestWeekday)
      ..plans = [?plan]
      ..usual = plan
      ..firstTopic = nextTopic
      ..draft = draft;
    _changes.add(null);
  }

  LocalSlot get _today => LocalSlot.of(now());

  @override
  Stream<TodayView> watchToday() => Stream.multi((out) {
    out.add(_view());
    final changes = _changes.stream.listen(
      (_) => out.add(_view()),
      onDone: out.close,
    );
    out.onCancel = changes.cancel;
  });

  TodayView _view() {
    final day = _today.dayUtc;
    final due = [
      for (final MapEntry(key: id, value: p) in _people.entries)
        for (final slot in p.plans)
          if (!slot.dayUtc.isAfter(day))
            DueVisit(
              personId: id,
              name: p.name,
              slot: slot,
              nextTopic: p.topic,
              coveringFor: p.coveringFor,
            ),
    ]..sort((a, b) => a.slot.compareTo(b.slot));
    return TodayView(
      hasPeople: _people.isNotEmpty,
      today: [
        for (final d in due)
          if (d.slot.dayUtc == day) d,
      ],
      overdue: [
        for (final d in due)
          if (d.slot.dayUtc != day) d,
      ],
    );
  }

  @override
  Future<LogContext?> logContext(String personId) async {
    final p = _people[personId];
    if (p == null) return null;
    return LogContext(
      personId: personId,
      name: p.name,
      suggestedNext: _suggest(p),
      draft: p.draft,
    );
  }

  LocalSlot _suggest(_Person p) {
    final today = _today;
    for (final slot in p.plans) {
      if (slot.dayUtc.isAfter(today.dayUtc)) return slot;
    }
    final usual = p.usual ?? today;
    final weekday = p.bestWeekday ?? usual.dayUtc.weekday;
    var ahead = (weekday - today.dayUtc.weekday) % 7;
    if (ahead == 0) ahead = 7;
    final day = today.dayUtc.add(Duration(days: ahead));
    return LocalSlot(day.year, day.month, day.day, usual.hour, usual.minute);
  }

  Future<void> _store() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failWith case final problem?) throw SaveFailed(problem);
  }

  @override
  Future<void> saveDraft(String personId, VisitDraft draft) async {
    await _store();
    _people[personId]?.draft = draft;
  }

  @override
  Future<String> logVisit(NewVisit visit) async {
    await _store();
    final p = _people[visit.personId]!;
    final plans = p.plans, draft = p.draft;
    final id = 'visit-${_nextId++}';
    _undo[id] = () {
      p
        ..plans = plans
        ..draft = draft
        ..visits.remove(visit);
    };
    final met = visit.outcome == VisitOutcome.met;
    p
      ..visits.add(visit)
      ..plans = met
          ? [?visit.next]
          : [
              for (final slot in plans)
                if (slot.dayUtc.isAfter(_today.dayUtc)) slot,
            ];
    if (met) p.draft = null;
    _changes.add(null);
    return id;
  }

  @override
  Future<void> undoLogVisit(String visitId) async {
    _undo.remove(visitId)?.call();
    _changes.add(null);
  }

  @override
  Future<void> close() => _changes.close();
}

class _Person {
  _Person(this.name, this.coveringFor, this.bestWeekday);

  final String name;
  final String? coveringFor;
  final int? bestWeekday;
  LocalSlot? usual;
  String? firstTopic;
  VisitDraft? draft;

  /// Open plans only.
  List<LocalSlot> plans = const [];
  final visits = <NewVisit>[];

  String? get topic {
    for (final visit in visits.reversed) {
      if (visit.nextTopic.isNotEmpty) return visit.nextTopic;
    }
    return firstTopic;
  }
}

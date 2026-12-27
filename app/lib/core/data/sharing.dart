import 'dart:convert';
import 'dart:typed_data';

import 'models.dart';
import 'people_repository.dart';

enum ShareKind {
  /// A copy that stays.
  share('share'),

  /// A friend visits for a while.
  handover('handover'),

  /// The friend's visits, on their way back.
  handBack('hand_back');

  const ShareKind(this.wire);

  /// As the server and the package call it.
  final String wire;
}

/// What the sender may leave out of a share. The name and place always go.
enum SharePart { phone, nextVisit, notes }

/// One person inside a package. A photo, voice notes, an email address and
/// male or female never go along.
class SharedPerson {
  const SharedPerson({
    required this.id,
    required this.name,
    this.emoji,
    this.phone,
    this.address,
    this.locationNotes,
    this.pin,
    this.stage = Stage.returnVisit,
    this.next,
    this.studies = const [],
    this.visits = const [],
  });

  final String id;
  final String name;
  final String? emoji;
  final String? phone;
  final String? address;
  final String? locationNotes;
  final ({double latitude, double longitude})? pin;
  final Stage stage;
  final LocalSlot? next;
  final List<SharedStudy> studies;
  final List<PastVisit> visits;
}

typedef SharedStudy = ({String? publication, String? lesson, String? note});

class SharePackage {
  const SharePackage({
    required this.kind,
    required this.from,
    required this.people,
  });

  final ShareKind kind;

  /// What the sender calls themselves. May be empty.
  final String from;
  final List<SharedPerson> people;

  String get sender => from.isEmpty ? 'a friend' : from;
}

/// A package that opened but does not make sense.
class BadPackage implements Exception {
  const BadPackage();
}

/// Someone who is with a friend, or whose copy here is about to go.
class AwayPerson {
  const AwayPerson({
    required this.id,
    required this.name,
    required this.mine,
    required this.visits,
    this.avatar,
    this.place,
    this.friend,
    this.goesOn,
    this.handedBack = false,
  });

  final String id;
  final String name;

  /// True when this phone handed them over. False for a friend's person whose
  /// cover has ended.
  final bool mine;
  final int visits;
  final ({AvatarKind kind, String value})? avatar;
  final String? place;
  final String? friend;

  /// The day this copy deletes itself.
  final DateTime? goesOn;

  /// Whether the hand back link was sent, rather than the time running out.
  final bool handedBack;
}

/// A friend's person, as the hand back screen needs them.
class CoveredPerson {
  const CoveredPerson({
    required this.name,
    required this.friend,
    required this.newVisits,
  });

  final String name;
  final String friend;
  final int newVisits;
}

/// Whether a person in a package is known here already.
enum Known { no, here, doNotCall }

/// How long a friend visits.
typedef CoverEnd = ({CoverLength length, int? value});

enum CoverLength { visits, weeks, untilChanged, untilOwnerReturns }

/// The private words that cancel a link. Never show or print them.
typedef OpenShare = ({
  String id,
  String serverId,
  String manageToken,
  DateTime expiresAt,
});

const _format = 1;
const _maxPeople = 100;
const _maxVisits = 5000;
const _maxWords = 100000;

String? _none(String? text) => text == null || text.isEmpty ? null : text;

Uint8List encodePackage(SharePackage package) => utf8.encode(
  jsonEncode({
    'format': _format,
    'kind': package.kind.wire,
    'from': package.from,
    'people': [
      for (final p in package.people)
        {
          'id': p.id,
          'name': p.name,
          'emoji': ?p.emoji,
          'phone': ?_none(p.phone),
          'address': ?_none(p.address),
          'location_notes': ?_none(p.locationNotes),
          if (p.pin case final pin?) 'pin': [pin.latitude, pin.longitude],
          if (p.stage == Stage.study) 'study': true,
          if (p.next case final n?)
            'next': [n.year, n.month, n.day, n.hour, n.minute],
          if (p.studies.isNotEmpty)
            'studies': [
              for (final s in p.studies)
                {
                  'publication': ?s.publication,
                  'lesson': ?s.lesson,
                  'note': ?s.note,
                },
            ],
          if (p.visits.isNotEmpty)
            'visits': [
              for (final v in p.visits)
                {
                  'id': v.id,
                  'at': v.happenedAt.millisecondsSinceEpoch,
                  'zone': v.timeZone,
                  'met': v.outcome == VisitOutcome.met,
                  'discussed': ?v.discussed,
                  'next_topic': ?v.nextTopic,
                  'by': ?v.authorName,
                },
            ],
        },
    ],
  }),
);

/// Reads a package from someone else's device. Everything in it is checked,
/// because anyone can make a link.
SharePackage decodePackage(Uint8List bytes, ShareKind expected) {
  try {
    final json = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
    final people = json['people']! as List;
    if (json['format'] != _format ||
        json['kind'] != expected.wire ||
        people.isEmpty ||
        people.length > _maxPeople) {
      throw const BadPackage();
    }
    final read = [
      for (final person in people) _person(person as Map<String, Object?>),
    ];
    if (read.map((p) => p.id).toSet().length != read.length) {
      throw const BadPackage();
    }
    return SharePackage(
      kind: expected,
      from: _short(json['from']) ?? '',
      people: read,
    );
  } on Object {
    // Never the detail: it could hold someone's name.
    throw const BadPackage();
  }
}

SharedPerson _person(Map<String, Object?> p) {
  final visits = (p['visits'] ?? const <Object?>[]) as List;
  final studies = (p['studies'] ?? const <Object?>[]) as List;
  if (visits.length > _maxVisits || studies.length > _maxPeople) {
    throw const BadPackage();
  }
  final read = [for (final v in visits) _visit(v as Map<String, Object?>)];
  if (read.map((v) => v.id).toSet().length != read.length) {
    throw const BadPackage();
  }
  return SharedPerson(
    id: _id(p['id']),
    name: _short(p['name'])!,
    emoji: switch (p['emoji']) {
      null => null,
      final String emoji when emoji.length <= 32 => emoji,
      _ => throw const BadPackage(),
    },
    phone: _short(p['phone']),
    address: _words(p['address']),
    locationNotes: _words(p['location_notes']),
    pin: switch (p['pin']) {
      null => null,
      [final num latitude, final num longitude]
          when latitude.abs() <= 90 && longitude.abs() <= 180 =>
        (latitude: latitude.toDouble(), longitude: longitude.toDouble()),
      _ => throw const BadPackage(),
    },
    stage: p['study'] == true ? Stage.study : Stage.returnVisit,
    next: switch (p['next']) {
      null => null,
      [
        final int year,
        final int month,
        final int day,
        final int hour,
        final int minute,
      ]
          when year > 2000 && year < 2200 =>
        LocalSlot(year, month, day, hour, minute),
      _ => throw const BadPackage(),
    },
    studies: [
      for (final s in studies.cast<Map<String, Object?>>())
        (
          publication: _words(s['publication']),
          lesson: _words(s['lesson']),
          note: _words(s['note']),
        ),
    ],
    visits: read,
  );
}

PastVisit _visit(Map<String, Object?> v) => PastVisit(
  id: _id(v['id']),
  happenedAt: DateTime.fromMillisecondsSinceEpoch(v['at']! as int, isUtc: true),
  timeZone: _short(v['zone'])!,
  outcome: v['met']! as bool ? VisitOutcome.met : VisitOutcome.notHome,
  discussed: _words(v['discussed']),
  nextTopic: _words(v['next_topic']),
  authorName: _short(v['by']),
);

String _id(Object? value) =>
    RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')
        .hasMatch(value! as String)
    ? value as String
    : throw const BadPackage();

String? _words(Object? value, [int max = _maxWords]) {
  final text = (value as String?)?.trim();
  if (text == null || text.isEmpty) return null;
  return text.length <= max ? text : throw const BadPackage();
}

/// A name or a number: one line, and not endless.
String? _short(Object? value) => _words(value, 200);

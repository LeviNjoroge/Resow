/// Plain values for a person's page and the pages around one visit.
library;

/// How a Bible study is going. Blank text is stored as nothing.
class Study {
  const Study({this.publication = '', this.lesson = '', this.progress = ''});

  final String publication;

  /// As typed, such as "8, from question 3".
  final String lesson;
  final String progress;
}

/// What a person's page needs besides the person and their visits.
class PersonMore {
  const PersonMore({
    required this.changedAt,
    this.study,
    this.studySince,
    this.friend,
    this.lastShown,
  });

  /// When the person last changed. For Do not call, the day they asked.
  final DateTime changedAt;

  final Study? study;

  /// Visits from then on are Bible studies.
  final DateTime? studySince;

  /// Who is visiting them, when they were handed over.
  final String? friend;

  /// Where the last visit stopped in something left or shown.
  final ({String title, String covered})? lastShown;
}

/// Something left or shown at one visit.
class VisitItem {
  const VisitItem({
    required this.id,
    required this.title,
    this.link,
    this.covered,
  });

  final String id;
  final String title;
  final String? link;
  final String? covered;
}

/// Something used at an earlier visit, offered again.
class PastItem {
  const PastItem({
    required this.itemId,
    required this.title,
    this.link,
    this.lastUsed,
    this.coveredHere,
  });

  final String itemId;
  final String title;
  final String? link;

  /// In UTC.
  final DateTime? lastUsed;

  /// Where this person stopped in it.
  final String? coveredHere;
}

class VoiceNote {
  const VoiceNote({
    required this.id,
    required this.visitId,
    required this.media,
    required this.seconds,
  });

  final String id;
  final String visitId;

  /// The name of its bytes.
  final String media;
  final int seconds;
}

/// A recording waiting for its visit to be saved, kept like typed words.
class DraftRecording {
  const DraftRecording({required this.media, required this.seconds});

  final String media;
  final int seconds;
}

/// Someone who was not at home three, six or more times in a row.
class Misses {
  const Misses({required this.count, required this.name, this.usual});

  final int count;
  final String name;

  /// The weekday and time, when the last three were on the same weekday at
  /// about the same time.
  final ({int weekday, int hour, int minute})? usual;
}

import 'models.dart';
import 'records_repository.dart';

enum Gender { female, male }

enum AvatarKind { emoji, customEmoji, photo }

enum Stage { returnVisit, study }

enum PersonStatus { active, doNotCall, doNotReturn, handedOver }

/// Thrown when a person has neither a name nor a nickname.
class NameRequired implements Exception {
  const NameRequired();
}

/// Records could not be read. Carries no detail, because the detail could hold
/// someone's name.
class ReadFailed implements Exception {
  const ReadFailed();
}

/// What the reader can type about a person. Only [name] is required. Blank
/// text is stored as nothing.
class PersonDetails {
  const PersonDetails({
    required this.name,
    this.gender,
    this.phone,
    this.email,
    this.address,
    this.locationNotes,
    this.pin,
    this.avatar,
    this.firstVisitOn,
    this.bestDay,
    this.bestTime,
  });

  final String name;
  final Gender? gender;
  final String? phone;
  final String? email;
  final String? address;
  final String? locationNotes;
  final ({double latitude, double longitude})? pin;
  final ({AvatarKind kind, String value})? avatar;

  /// Only the day is used.
  final DateTime? firstVisitOn;

  /// 1 is Monday and 7 is Sunday, as in [DateTime.weekday].
  final int? bestDay;
  final ({int hour, int minute})? bestTime;

  PersonDetails withAvatar(({AvatarKind kind, String value})? avatar) =>
      PersonDetails(
        name: name,
        gender: gender,
        phone: phone,
        email: email,
        address: address,
        locationNotes: locationNotes,
        pin: pin,
        avatar: avatar,
        firstVisitOn: firstVisitOn,
        bestDay: bestDay,
        bestTime: bestTime,
      );
}

/// One line of the People list.
class PersonSummary {
  const PersonSummary({
    required this.id,
    required this.name,
    required this.stage,
    required this.status,
    this.avatar,
    this.address,
    this.due,
    this.coveringFor,
  });

  final String id;

  /// Empty when [status] is [PersonStatus.doNotCall], which erases the name.
  final String name;
  final Stage stage;
  final PersonStatus status;
  final ({AvatarKind kind, String value})? avatar;
  final String? address;

  /// The earliest open plan. Null when there is none, or nobody should call.
  final LocalSlot? due;

  /// The friend this person belongs to, when the reader is covering.
  final String? coveringFor;
}

class PastVisit {
  const PastVisit({
    required this.id,
    required this.happenedAt,
    required this.timeZone,
    required this.outcome,
    this.discussed,
    this.nextTopic,
    this.authorName,
  });

  final String id;

  /// In UTC. Call `toLocal()` to show it.
  final DateTime happenedAt;

  /// The IANA zone the visit happened in.
  final String timeZone;
  final VisitOutcome outcome;
  final String? discussed;
  final String? nextTopic;

  /// The friend who made this visit, when it came from a hand back.
  final String? authorName;
}

class PersonWithVisits {
  const PersonWithVisits({
    required this.summary,
    required this.details,
    required this.visits,
  });

  final PersonSummary summary;
  final PersonDetails details;

  /// Newest first.
  final List<PastVisit> visits;
}

/// People and their history.
///
/// Every change completes only once it is stored. A change that cannot be made
/// throws [SaveFailed] and leaves everything as it was.
abstract interface class PeopleRepository {
  /// Everyone, soonest due first, then those with no plan by name, then those
  /// nobody should call on. [search] looks in names, places and notes.
  ///
  /// Emits at once, then again after any change that affects it.
  Stream<List<PersonSummary>> watchPeople({String search = ''});

  /// Emits null when the person does not exist, or once they are deleted.
  Stream<PersonWithVisits?> watchPerson(String personId);

  /// Returns the new person's id. Throws [NameRequired] when the name is blank.
  Future<String> addPerson(PersonDetails details);

  /// Replaces every detail. Throws [NameRequired] when the name is blank.
  Future<void> updatePerson(String personId, PersonDetails details);

  /// Changes a saved visit's words, outcome or time. Plans are not touched.
  Future<void> updateVisit(
    String visitId, {
    required VisitOutcome outcome,
    required String discussed,
    required String nextTopic,
    DateTime? happenedAt,
  });

  Future<void> deleteVisit(String visitId);

  /// Erases the person and everything linked to them. Only their random id is
  /// kept, so that an old backup cannot bring them back without asking.
  Future<void> deletePerson(String personId);

  /// Erases everything except the pin, the address and the status. The words
  /// cannot come back, so ask first.
  Future<void> markDoNotCall(String personId);

  /// Makes the person active again. Their name was erased, so it is asked for.
  Future<void> undoDoNotCall(String personId, {required String name});

  /// Stops the person being due. Nothing is erased.
  Future<void> markDoNotReturn(String personId);

  /// Puts the person back, with any plan they had.
  Future<void> undoDoNotReturn(String personId);
}

/// What `openRecords` returns: everything the app can do with records.
abstract interface class LocalRecords
    implements RecordsRepository, PeopleRepository {}

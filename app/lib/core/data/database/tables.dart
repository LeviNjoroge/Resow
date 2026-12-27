/// The tables in docs/BACKEND_SCHEMA.md, "On the phone".
///
/// Days are `YYYY-MM-DD` and times are `HH:MM`, always local wall time, so they
/// sort correctly as text and never move when the time zone changes.
library;

import 'package:drift/drift.dart';

import '../models.dart';
import '../people_repository.dart';
import 'converters.dart';

enum PlanState { planned, done, moved, cancelled }

enum CoverRole { owner, friend }

enum CoverEndRule { visits, weeks, untilChanged, untilOwnerReturns }

enum CoverState { active, ended, handedBack }

mixin Stamps on Table {
  IntColumn get createdAt => integer().map(const UtcMillis())();
  IntColumn get updatedAt => integer().map(const UtcMillis())();
}

mixin Record on Table {
  /// A random version 4 UUID, made on this phone.
  TextColumn get id => text().withLength(min: 36, max: 36)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PersonRow')
class People extends Table with Record, Stamps {
  TextColumn get name => text()();
  TextColumn get gender =>
      text().map(const WireEnum(Gender.values)).nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get locationNotes => text().nullable()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get avatarKind =>
      text().map(const WireEnum(AvatarKind.values)).nullable()();
  TextColumn get avatarValue => text().nullable()();
  TextColumn get firstVisitOn => text().nullable()();

  /// 1 is Monday and 7 is Sunday, as in [DateTime.weekday].
  IntColumn get bestDay => integer().nullable()();
  TextColumn get bestTime => text().nullable()();
  TextColumn get stage => text().map(const WireEnum(Stage.values))();
  TextColumn get status => text().map(const WireEnum(PersonStatus.values))();

  // A name is required, except where Do not call has erased it. The last check
  // means that a Do not call row cannot hold anything it should not.
  @override
  List<String> get customConstraints => const [
    "CHECK (stage IN ('return_visit', 'study'))",
    "CHECK (status IN ('active', 'do_not_call', 'do_not_return', 'handed_over'))",
    "CHECK (status = 'do_not_call' OR length(trim(name)) > 0)",
    'CHECK ((latitude IS NULL) = (longitude IS NULL))',
    'CHECK (latitude BETWEEN -90 AND 90)',
    'CHECK (longitude BETWEEN -180 AND 180)',
    'CHECK ((avatar_kind IS NULL) = (avatar_value IS NULL))',
    'CHECK (best_day BETWEEN 1 AND 7)',
    "CHECK (best_time GLOB '[0-2][0-9]:[0-5][0-9]')",
    "CHECK (first_visit_on GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
    "CHECK (status <> 'do_not_call' OR (name = '' AND coalesce(gender, phone, "
        'email, location_notes, avatar_value, first_visit_on, best_day, '
        'best_time) IS NULL))',
  ];
}

@DataClassName('VisitRow')
@TableIndex(name: 'visits_by_person', columns: {#personId, #happenedAt})
@TableIndex.sql(
  'CREATE INDEX visits_by_cover ON visits (cover_id) WHERE cover_id IS NOT NULL',
)
class Visits extends Table with Record, Stamps {
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  IntColumn get happenedAt => integer().map(const UtcMillis())();

  /// The IANA zone the visit happened in, such as `Africa/Nairobi`.
  TextColumn get timeZone => text()();
  TextColumn get outcome => text().map(const WireEnum(VisitOutcome.values))();
  TextColumn get discussed => text().nullable()();
  TextColumn get nextTopic => text().nullable()();
  TextColumn get authorName => text().nullable()();
  TextColumn get coverId =>
      text().nullable().references(Covers, #id, onDelete: KeyAction.setNull)();

  @override
  List<String> get customConstraints => const [
    "CHECK (outcome IN ('met', 'not_home'))",
  ];
}

@DataClassName('PlanRow')
@TableIndex(
  name: 'plans_by_person',
  columns: {#personId, #state, #localDate, #localTime},
)
@TableIndex.sql(
  'CREATE INDEX plans_open_by_day ON planned_visits (local_date, local_time) '
  "WHERE state = 'planned'",
)
class PlannedVisits extends Table with Record, Stamps {
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  TextColumn get localDate => text()();
  TextColumn get localTime => text()();
  TextColumn get timeZone => text()();
  TextColumn get state => text().map(const WireEnum(PlanState.values))();

  /// Null means the delay chosen in settings.
  IntColumn get nudgeMinutes => integer().nullable()();

  @override
  List<String> get customConstraints => const [
    "CHECK (state IN ('planned', 'done', 'moved', 'cancelled'))",
    "CHECK (local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
    "CHECK (local_time GLOB '[0-2][0-9]:[0-5][0-9]')",
  ];
}

@DataClassName('ReminderRow')
@TableIndex(name: 'reminders_by_plan', columns: {#plannedVisitId})
class Reminders extends Table with Record, Stamps {
  TextColumn get plannedVisitId =>
      text().references(PlannedVisits, #id, onDelete: KeyAction.cascade)();
  IntColumn get offsetMinutes => integer()();
  IntColumn get platformId => integer().nullable()();
}

@DataClassName('StudyRow')
@TableIndex(name: 'studies_by_person', columns: {#personId})
class Studies extends Table with Record, Stamps {
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  TextColumn get publication => text().nullable()();
  TextColumn get lesson => text().nullable()();
  TextColumn get progressNote => text().nullable()();
}

@DataClassName('ToolboxItemRow')
class ToolboxItems extends Table with Record, Stamps {
  TextColumn get title => text()();
  TextColumn get link => text().nullable()();
  IntColumn get lastUsedAt => integer().map(const UtcMillis()).nullable()();
}

@DataClassName('VisitItemRow')
@TableIndex(name: 'visit_items_by_visit', columns: {#visitId})
@TableIndex(name: 'visit_items_by_item', columns: {#toolboxItemId})
class VisitItems extends Table with Record, Stamps {
  TextColumn get visitId =>
      text().references(Visits, #id, onDelete: KeyAction.cascade)();

  /// Restricted, so tidying the toolbox can never erase a visit's history.
  TextColumn get toolboxItemId =>
      text().references(ToolboxItems, #id, onDelete: KeyAction.restrict)();
  TextColumn get covered => text().nullable()();
}

@DataClassName('VoiceNoteRow')
@TableIndex(name: 'voice_notes_by_visit', columns: {#visitId})
class VoiceNotes extends Table with Record, Stamps {
  TextColumn get visitId =>
      text().references(Visits, #id, onDelete: KeyAction.cascade)();
  TextColumn get fileName => text()();
  IntColumn get seconds => integer()();
}

@DataClassName('MinistryDayRow')
@TableIndex(name: 'ministry_days_by_day', columns: {#localDate})
class MinistryDays extends Table with Record, Stamps {
  TextColumn get localDate => text()();
  IntColumn get minutes => integer()();
  TextColumn get kind => text().nullable()();
  TextColumn get campaign => text().nullable()();
  TextColumn get note => text().nullable()();

  @override
  List<String> get customConstraints => const [
    "CHECK (local_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
  ];
}

@DataClassName('CoverRow')
@TableIndex(name: 'covers_by_person', columns: {#personId})
class Covers extends Table with Record, Stamps {
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  TextColumn get role => text().map(const WireEnum(CoverRole.values))();
  TextColumn get friendName => text().nullable()();
  TextColumn get endRule =>
      text().map(const WireEnum(CoverEndRule.values)).nullable()();
  IntColumn get endValue => integer().nullable()();
  TextColumn get state => text().map(const WireEnum(CoverState.values))();
  TextColumn get clearOn => text().nullable()();

  @override
  List<String> get customConstraints => const [
    "CHECK (role IN ('owner', 'friend'))",
    "CHECK (end_rule IN ('visits', 'weeks', 'until_changed', 'until_owner_returns'))",
    "CHECK (state IN ('active', 'ended', 'handed_back'))",
    "CHECK (clear_on GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')",
  ];
}

@DataClassName('ShareRow')
class Shares extends Table with Record, Stamps {
  TextColumn get serverId => text().nullable()();

  /// Private to this phone. Never put it in a share or a backup.
  TextColumn get manageToken => text()();

  /// A JSON list of people's random IDs, and nothing else about them.
  TextColumn get personIds => text()();
  TextColumn get state => text()();
  IntColumn get expiresAt => integer().map(const UtcMillis())();
}

@DataClassName('SettingRow')
class Settings extends Table with Stamps {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Not in the schema document. See docs/decisions/0003-schema-additions.md.
@DataClassName('DraftRow')
class Drafts extends Table with Stamps {
  TextColumn get personId =>
      text().references(People, #id, onDelete: KeyAction.cascade)();
  TextColumn get discussed => text()();
  TextColumn get nextTopic => text()();
  TextColumn get nextDate => text().nullable()();
  TextColumn get nextTime => text().nullable()();
  BoolColumn get decideLater => boolean()();

  @override
  Set<Column> get primaryKey => {personId};
}

/// The random IDs of deleted people, so that an old backup cannot bring them
/// back without asking. Nothing else, not even when, is kept.
@DataClassName('DeletedPersonRow')
class DeletedPeople extends Table with Record {}

/// Pictures of people and voice notes, kept inside the database so that they
/// are encrypted with it. Named by [VoiceNotes.fileName] or by the avatar of a
/// person. See docs/decisions/0005-pictures-and-voice-notes.md.
@DataClassName('MediaRow')
class Media extends Table with Stamps {
  /// A random UUID and an ending, such as `.jpg`. Never a word about anyone.
  TextColumn get name => text()();
  BlobColumn get bytes => blob()();

  @override
  Set<Column> get primaryKey => {name};
}

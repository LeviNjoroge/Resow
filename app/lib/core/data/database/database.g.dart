// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $PeopleTable extends People with TableInfo<$PeopleTable, PersonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeopleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PeopleTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PeopleTable.$converterupdatedAt);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Gender?, String> gender =
      GeneratedColumn<String>(
        'gender',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Gender?>($PeopleTable.$convertergendern);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationNotesMeta = const VerificationMeta(
    'locationNotes',
  );
  @override
  late final GeneratedColumn<String> locationNotes = GeneratedColumn<String>(
    'location_notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AvatarKind?, String> avatarKind =
      GeneratedColumn<String>(
        'avatar_kind',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<AvatarKind?>($PeopleTable.$converteravatarKindn);
  static const VerificationMeta _avatarValueMeta = const VerificationMeta(
    'avatarValue',
  );
  @override
  late final GeneratedColumn<String> avatarValue = GeneratedColumn<String>(
    'avatar_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstVisitOnMeta = const VerificationMeta(
    'firstVisitOn',
  );
  @override
  late final GeneratedColumn<String> firstVisitOn = GeneratedColumn<String>(
    'first_visit_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bestDayMeta = const VerificationMeta(
    'bestDay',
  );
  @override
  late final GeneratedColumn<int> bestDay = GeneratedColumn<int>(
    'best_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bestTimeMeta = const VerificationMeta(
    'bestTime',
  );
  @override
  late final GeneratedColumn<String> bestTime = GeneratedColumn<String>(
    'best_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Stage, String> stage =
      GeneratedColumn<String>(
        'stage',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Stage>($PeopleTable.$converterstage);
  @override
  late final GeneratedColumnWithTypeConverter<PersonStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PersonStatus>($PeopleTable.$converterstatus);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    name,
    gender,
    phone,
    email,
    address,
    locationNotes,
    latitude,
    longitude,
    avatarKind,
    avatarValue,
    firstVisitOn,
    bestDay,
    bestTime,
    stage,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'people';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('location_notes')) {
      context.handle(
        _locationNotesMeta,
        locationNotes.isAcceptableOrUnknown(
          data['location_notes']!,
          _locationNotesMeta,
        ),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('avatar_value')) {
      context.handle(
        _avatarValueMeta,
        avatarValue.isAcceptableOrUnknown(
          data['avatar_value']!,
          _avatarValueMeta,
        ),
      );
    }
    if (data.containsKey('first_visit_on')) {
      context.handle(
        _firstVisitOnMeta,
        firstVisitOn.isAcceptableOrUnknown(
          data['first_visit_on']!,
          _firstVisitOnMeta,
        ),
      );
    }
    if (data.containsKey('best_day')) {
      context.handle(
        _bestDayMeta,
        bestDay.isAcceptableOrUnknown(data['best_day']!, _bestDayMeta),
      );
    }
    if (data.containsKey('best_time')) {
      context.handle(
        _bestTimeMeta,
        bestTime.isAcceptableOrUnknown(data['best_time']!, _bestTimeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $PeopleTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $PeopleTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      gender: $PeopleTable.$convertergendern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}gender'],
        ),
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      locationNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_notes'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      avatarKind: $PeopleTable.$converteravatarKindn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}avatar_kind'],
        ),
      ),
      avatarValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_value'],
      ),
      firstVisitOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_visit_on'],
      ),
      bestDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_day'],
      ),
      bestTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}best_time'],
      ),
      stage: $PeopleTable.$converterstage.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}stage'],
        )!,
      ),
      status: $PeopleTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
    );
  }

  @override
  $PeopleTable createAlias(String alias) {
    return $PeopleTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
  static TypeConverter<Gender, String> $convertergender = const WireEnum(
    Gender.values,
  );
  static TypeConverter<Gender?, String?> $convertergendern =
      NullAwareTypeConverter.wrap($convertergender);
  static TypeConverter<AvatarKind, String> $converteravatarKind =
      const WireEnum(AvatarKind.values);
  static TypeConverter<AvatarKind?, String?> $converteravatarKindn =
      NullAwareTypeConverter.wrap($converteravatarKind);
  static TypeConverter<Stage, String> $converterstage = const WireEnum(
    Stage.values,
  );
  static TypeConverter<PersonStatus, String> $converterstatus = const WireEnum(
    PersonStatus.values,
  );
}

class PersonRow extends DataClass implements Insertable<PersonRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final Gender? gender;
  final String? phone;
  final String? email;
  final String? address;
  final String? locationNotes;
  final double? latitude;
  final double? longitude;
  final AvatarKind? avatarKind;
  final String? avatarValue;
  final String? firstVisitOn;

  /// 1 is Monday and 7 is Sunday, as in [DateTime.weekday].
  final int? bestDay;
  final String? bestTime;
  final Stage stage;
  final PersonStatus status;
  const PersonRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    this.gender,
    this.phone,
    this.email,
    this.address,
    this.locationNotes,
    this.latitude,
    this.longitude,
    this.avatarKind,
    this.avatarValue,
    this.firstVisitOn,
    this.bestDay,
    this.bestTime,
    required this.stage,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $PeopleTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $PeopleTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(
        $PeopleTable.$convertergendern.toSql(gender),
      );
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || locationNotes != null) {
      map['location_notes'] = Variable<String>(locationNotes);
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || avatarKind != null) {
      map['avatar_kind'] = Variable<String>(
        $PeopleTable.$converteravatarKindn.toSql(avatarKind),
      );
    }
    if (!nullToAbsent || avatarValue != null) {
      map['avatar_value'] = Variable<String>(avatarValue);
    }
    if (!nullToAbsent || firstVisitOn != null) {
      map['first_visit_on'] = Variable<String>(firstVisitOn);
    }
    if (!nullToAbsent || bestDay != null) {
      map['best_day'] = Variable<int>(bestDay);
    }
    if (!nullToAbsent || bestTime != null) {
      map['best_time'] = Variable<String>(bestTime);
    }
    {
      map['stage'] = Variable<String>(
        $PeopleTable.$converterstage.toSql(stage),
      );
    }
    {
      map['status'] = Variable<String>(
        $PeopleTable.$converterstatus.toSql(status),
      );
    }
    return map;
  }

  PeopleCompanion toCompanion(bool nullToAbsent) {
    return PeopleCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      locationNotes: locationNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(locationNotes),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      avatarKind: avatarKind == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarKind),
      avatarValue: avatarValue == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarValue),
      firstVisitOn: firstVisitOn == null && nullToAbsent
          ? const Value.absent()
          : Value(firstVisitOn),
      bestDay: bestDay == null && nullToAbsent
          ? const Value.absent()
          : Value(bestDay),
      bestTime: bestTime == null && nullToAbsent
          ? const Value.absent()
          : Value(bestTime),
      stage: Value(stage),
      status: Value(status),
    );
  }

  factory PersonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      gender: serializer.fromJson<Gender?>(json['gender']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      address: serializer.fromJson<String?>(json['address']),
      locationNotes: serializer.fromJson<String?>(json['locationNotes']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      avatarKind: serializer.fromJson<AvatarKind?>(json['avatarKind']),
      avatarValue: serializer.fromJson<String?>(json['avatarValue']),
      firstVisitOn: serializer.fromJson<String?>(json['firstVisitOn']),
      bestDay: serializer.fromJson<int?>(json['bestDay']),
      bestTime: serializer.fromJson<String?>(json['bestTime']),
      stage: serializer.fromJson<Stage>(json['stage']),
      status: serializer.fromJson<PersonStatus>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'gender': serializer.toJson<Gender?>(gender),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'address': serializer.toJson<String?>(address),
      'locationNotes': serializer.toJson<String?>(locationNotes),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'avatarKind': serializer.toJson<AvatarKind?>(avatarKind),
      'avatarValue': serializer.toJson<String?>(avatarValue),
      'firstVisitOn': serializer.toJson<String?>(firstVisitOn),
      'bestDay': serializer.toJson<int?>(bestDay),
      'bestTime': serializer.toJson<String?>(bestTime),
      'stage': serializer.toJson<Stage>(stage),
      'status': serializer.toJson<PersonStatus>(status),
    };
  }

  PersonRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    Value<Gender?> gender = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<String?> locationNotes = const Value.absent(),
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<AvatarKind?> avatarKind = const Value.absent(),
    Value<String?> avatarValue = const Value.absent(),
    Value<String?> firstVisitOn = const Value.absent(),
    Value<int?> bestDay = const Value.absent(),
    Value<String?> bestTime = const Value.absent(),
    Stage? stage,
    PersonStatus? status,
  }) => PersonRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    gender: gender.present ? gender.value : this.gender,
    phone: phone.present ? phone.value : this.phone,
    email: email.present ? email.value : this.email,
    address: address.present ? address.value : this.address,
    locationNotes: locationNotes.present
        ? locationNotes.value
        : this.locationNotes,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    avatarKind: avatarKind.present ? avatarKind.value : this.avatarKind,
    avatarValue: avatarValue.present ? avatarValue.value : this.avatarValue,
    firstVisitOn: firstVisitOn.present ? firstVisitOn.value : this.firstVisitOn,
    bestDay: bestDay.present ? bestDay.value : this.bestDay,
    bestTime: bestTime.present ? bestTime.value : this.bestTime,
    stage: stage ?? this.stage,
    status: status ?? this.status,
  );
  PersonRow copyWithCompanion(PeopleCompanion data) {
    return PersonRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      gender: data.gender.present ? data.gender.value : this.gender,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      address: data.address.present ? data.address.value : this.address,
      locationNotes: data.locationNotes.present
          ? data.locationNotes.value
          : this.locationNotes,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      avatarKind: data.avatarKind.present
          ? data.avatarKind.value
          : this.avatarKind,
      avatarValue: data.avatarValue.present
          ? data.avatarValue.value
          : this.avatarValue,
      firstVisitOn: data.firstVisitOn.present
          ? data.firstVisitOn.value
          : this.firstVisitOn,
      bestDay: data.bestDay.present ? data.bestDay.value : this.bestDay,
      bestTime: data.bestTime.present ? data.bestTime.value : this.bestTime,
      stage: data.stage.present ? data.stage.value : this.stage,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('gender: $gender, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('locationNotes: $locationNotes, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('avatarKind: $avatarKind, ')
          ..write('avatarValue: $avatarValue, ')
          ..write('firstVisitOn: $firstVisitOn, ')
          ..write('bestDay: $bestDay, ')
          ..write('bestTime: $bestTime, ')
          ..write('stage: $stage, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    name,
    gender,
    phone,
    email,
    address,
    locationNotes,
    latitude,
    longitude,
    avatarKind,
    avatarValue,
    firstVisitOn,
    bestDay,
    bestTime,
    stage,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.gender == this.gender &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.address == this.address &&
          other.locationNotes == this.locationNotes &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.avatarKind == this.avatarKind &&
          other.avatarValue == this.avatarValue &&
          other.firstVisitOn == this.firstVisitOn &&
          other.bestDay == this.bestDay &&
          other.bestTime == this.bestTime &&
          other.stage == this.stage &&
          other.status == this.status);
}

class PeopleCompanion extends UpdateCompanion<PersonRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<Gender?> gender;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String?> address;
  final Value<String?> locationNotes;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<AvatarKind?> avatarKind;
  final Value<String?> avatarValue;
  final Value<String?> firstVisitOn;
  final Value<int?> bestDay;
  final Value<String?> bestTime;
  final Value<Stage> stage;
  final Value<PersonStatus> status;
  final Value<int> rowid;
  const PeopleCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.gender = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.locationNotes = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.avatarKind = const Value.absent(),
    this.avatarValue = const Value.absent(),
    this.firstVisitOn = const Value.absent(),
    this.bestDay = const Value.absent(),
    this.bestTime = const Value.absent(),
    this.stage = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeopleCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    this.gender = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.locationNotes = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.avatarKind = const Value.absent(),
    this.avatarValue = const Value.absent(),
    this.firstVisitOn = const Value.absent(),
    this.bestDay = const Value.absent(),
    this.bestTime = const Value.absent(),
    required Stage stage,
    required PersonStatus status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       stage = Value(stage),
       status = Value(status);
  static Insertable<PersonRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? name,
    Expression<String>? gender,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? address,
    Expression<String>? locationNotes,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? avatarKind,
    Expression<String>? avatarValue,
    Expression<String>? firstVisitOn,
    Expression<int>? bestDay,
    Expression<String>? bestTime,
    Expression<String>? stage,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (gender != null) 'gender': gender,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (locationNotes != null) 'location_notes': locationNotes,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (avatarKind != null) 'avatar_kind': avatarKind,
      if (avatarValue != null) 'avatar_value': avatarValue,
      if (firstVisitOn != null) 'first_visit_on': firstVisitOn,
      if (bestDay != null) 'best_day': bestDay,
      if (bestTime != null) 'best_time': bestTime,
      if (stage != null) 'stage': stage,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeopleCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<Gender?>? gender,
    Value<String?>? phone,
    Value<String?>? email,
    Value<String?>? address,
    Value<String?>? locationNotes,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<AvatarKind?>? avatarKind,
    Value<String?>? avatarValue,
    Value<String?>? firstVisitOn,
    Value<int?>? bestDay,
    Value<String?>? bestTime,
    Value<Stage>? stage,
    Value<PersonStatus>? status,
    Value<int>? rowid,
  }) {
    return PeopleCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      locationNotes: locationNotes ?? this.locationNotes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      avatarKind: avatarKind ?? this.avatarKind,
      avatarValue: avatarValue ?? this.avatarValue,
      firstVisitOn: firstVisitOn ?? this.firstVisitOn,
      bestDay: bestDay ?? this.bestDay,
      bestTime: bestTime ?? this.bestTime,
      stage: stage ?? this.stage,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $PeopleTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $PeopleTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(
        $PeopleTable.$convertergendern.toSql(gender.value),
      );
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (locationNotes.present) {
      map['location_notes'] = Variable<String>(locationNotes.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (avatarKind.present) {
      map['avatar_kind'] = Variable<String>(
        $PeopleTable.$converteravatarKindn.toSql(avatarKind.value),
      );
    }
    if (avatarValue.present) {
      map['avatar_value'] = Variable<String>(avatarValue.value);
    }
    if (firstVisitOn.present) {
      map['first_visit_on'] = Variable<String>(firstVisitOn.value);
    }
    if (bestDay.present) {
      map['best_day'] = Variable<int>(bestDay.value);
    }
    if (bestTime.present) {
      map['best_time'] = Variable<String>(bestTime.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(
        $PeopleTable.$converterstage.toSql(stage.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $PeopleTable.$converterstatus.toSql(status.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeopleCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('gender: $gender, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('locationNotes: $locationNotes, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('avatarKind: $avatarKind, ')
          ..write('avatarValue: $avatarValue, ')
          ..write('firstVisitOn: $firstVisitOn, ')
          ..write('bestDay: $bestDay, ')
          ..write('bestTime: $bestTime, ')
          ..write('stage: $stage, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CoversTable extends Covers with TableInfo<$CoversTable, CoverRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoversTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CoversTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CoversTable.$converterupdatedAt);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<CoverRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CoverRole>($CoversTable.$converterrole);
  static const VerificationMeta _friendNameMeta = const VerificationMeta(
    'friendName',
  );
  @override
  late final GeneratedColumn<String> friendName = GeneratedColumn<String>(
    'friend_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CoverEndRule?, String> endRule =
      GeneratedColumn<String>(
        'end_rule',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<CoverEndRule?>($CoversTable.$converterendRulen);
  static const VerificationMeta _endValueMeta = const VerificationMeta(
    'endValue',
  );
  @override
  late final GeneratedColumn<int> endValue = GeneratedColumn<int>(
    'end_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CoverState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CoverState>($CoversTable.$converterstate);
  static const VerificationMeta _clearOnMeta = const VerificationMeta(
    'clearOn',
  );
  @override
  late final GeneratedColumn<String> clearOn = GeneratedColumn<String>(
    'clear_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    personId,
    role,
    friendName,
    endRule,
    endValue,
    state,
    clearOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'covers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CoverRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('friend_name')) {
      context.handle(
        _friendNameMeta,
        friendName.isAcceptableOrUnknown(data['friend_name']!, _friendNameMeta),
      );
    }
    if (data.containsKey('end_value')) {
      context.handle(
        _endValueMeta,
        endValue.isAcceptableOrUnknown(data['end_value']!, _endValueMeta),
      );
    }
    if (data.containsKey('clear_on')) {
      context.handle(
        _clearOnMeta,
        clearOn.isAcceptableOrUnknown(data['clear_on']!, _clearOnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CoverRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CoverRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $CoversTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $CoversTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      role: $CoversTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      friendName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}friend_name'],
      ),
      endRule: $CoversTable.$converterendRulen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}end_rule'],
        ),
      ),
      endValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_value'],
      ),
      state: $CoversTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      clearOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clear_on'],
      ),
    );
  }

  @override
  $CoversTable createAlias(String alias) {
    return $CoversTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
  static TypeConverter<CoverRole, String> $converterrole = const WireEnum(
    CoverRole.values,
  );
  static TypeConverter<CoverEndRule, String> $converterendRule = const WireEnum(
    CoverEndRule.values,
  );
  static TypeConverter<CoverEndRule?, String?> $converterendRulen =
      NullAwareTypeConverter.wrap($converterendRule);
  static TypeConverter<CoverState, String> $converterstate = const WireEnum(
    CoverState.values,
  );
}

class CoverRow extends DataClass implements Insertable<CoverRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String personId;
  final CoverRole role;
  final String? friendName;
  final CoverEndRule? endRule;
  final int? endValue;
  final CoverState state;
  final String? clearOn;
  const CoverRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.personId,
    required this.role,
    this.friendName,
    this.endRule,
    this.endValue,
    required this.state,
    this.clearOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $CoversTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $CoversTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['person_id'] = Variable<String>(personId);
    {
      map['role'] = Variable<String>($CoversTable.$converterrole.toSql(role));
    }
    if (!nullToAbsent || friendName != null) {
      map['friend_name'] = Variable<String>(friendName);
    }
    if (!nullToAbsent || endRule != null) {
      map['end_rule'] = Variable<String>(
        $CoversTable.$converterendRulen.toSql(endRule),
      );
    }
    if (!nullToAbsent || endValue != null) {
      map['end_value'] = Variable<int>(endValue);
    }
    {
      map['state'] = Variable<String>(
        $CoversTable.$converterstate.toSql(state),
      );
    }
    if (!nullToAbsent || clearOn != null) {
      map['clear_on'] = Variable<String>(clearOn);
    }
    return map;
  }

  CoversCompanion toCompanion(bool nullToAbsent) {
    return CoversCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      personId: Value(personId),
      role: Value(role),
      friendName: friendName == null && nullToAbsent
          ? const Value.absent()
          : Value(friendName),
      endRule: endRule == null && nullToAbsent
          ? const Value.absent()
          : Value(endRule),
      endValue: endValue == null && nullToAbsent
          ? const Value.absent()
          : Value(endValue),
      state: Value(state),
      clearOn: clearOn == null && nullToAbsent
          ? const Value.absent()
          : Value(clearOn),
    );
  }

  factory CoverRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CoverRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      personId: serializer.fromJson<String>(json['personId']),
      role: serializer.fromJson<CoverRole>(json['role']),
      friendName: serializer.fromJson<String?>(json['friendName']),
      endRule: serializer.fromJson<CoverEndRule?>(json['endRule']),
      endValue: serializer.fromJson<int?>(json['endValue']),
      state: serializer.fromJson<CoverState>(json['state']),
      clearOn: serializer.fromJson<String?>(json['clearOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'personId': serializer.toJson<String>(personId),
      'role': serializer.toJson<CoverRole>(role),
      'friendName': serializer.toJson<String?>(friendName),
      'endRule': serializer.toJson<CoverEndRule?>(endRule),
      'endValue': serializer.toJson<int?>(endValue),
      'state': serializer.toJson<CoverState>(state),
      'clearOn': serializer.toJson<String?>(clearOn),
    };
  }

  CoverRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? personId,
    CoverRole? role,
    Value<String?> friendName = const Value.absent(),
    Value<CoverEndRule?> endRule = const Value.absent(),
    Value<int?> endValue = const Value.absent(),
    CoverState? state,
    Value<String?> clearOn = const Value.absent(),
  }) => CoverRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    personId: personId ?? this.personId,
    role: role ?? this.role,
    friendName: friendName.present ? friendName.value : this.friendName,
    endRule: endRule.present ? endRule.value : this.endRule,
    endValue: endValue.present ? endValue.value : this.endValue,
    state: state ?? this.state,
    clearOn: clearOn.present ? clearOn.value : this.clearOn,
  );
  CoverRow copyWithCompanion(CoversCompanion data) {
    return CoverRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      personId: data.personId.present ? data.personId.value : this.personId,
      role: data.role.present ? data.role.value : this.role,
      friendName: data.friendName.present
          ? data.friendName.value
          : this.friendName,
      endRule: data.endRule.present ? data.endRule.value : this.endRule,
      endValue: data.endValue.present ? data.endValue.value : this.endValue,
      state: data.state.present ? data.state.value : this.state,
      clearOn: data.clearOn.present ? data.clearOn.value : this.clearOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CoverRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('role: $role, ')
          ..write('friendName: $friendName, ')
          ..write('endRule: $endRule, ')
          ..write('endValue: $endValue, ')
          ..write('state: $state, ')
          ..write('clearOn: $clearOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    personId,
    role,
    friendName,
    endRule,
    endValue,
    state,
    clearOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CoverRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.personId == this.personId &&
          other.role == this.role &&
          other.friendName == this.friendName &&
          other.endRule == this.endRule &&
          other.endValue == this.endValue &&
          other.state == this.state &&
          other.clearOn == this.clearOn);
}

class CoversCompanion extends UpdateCompanion<CoverRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> personId;
  final Value<CoverRole> role;
  final Value<String?> friendName;
  final Value<CoverEndRule?> endRule;
  final Value<int?> endValue;
  final Value<CoverState> state;
  final Value<String?> clearOn;
  final Value<int> rowid;
  const CoversCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.personId = const Value.absent(),
    this.role = const Value.absent(),
    this.friendName = const Value.absent(),
    this.endRule = const Value.absent(),
    this.endValue = const Value.absent(),
    this.state = const Value.absent(),
    this.clearOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CoversCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String personId,
    required CoverRole role,
    this.friendName = const Value.absent(),
    this.endRule = const Value.absent(),
    this.endValue = const Value.absent(),
    required CoverState state,
    this.clearOn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       personId = Value(personId),
       role = Value(role),
       state = Value(state);
  static Insertable<CoverRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? personId,
    Expression<String>? role,
    Expression<String>? friendName,
    Expression<String>? endRule,
    Expression<int>? endValue,
    Expression<String>? state,
    Expression<String>? clearOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (personId != null) 'person_id': personId,
      if (role != null) 'role': role,
      if (friendName != null) 'friend_name': friendName,
      if (endRule != null) 'end_rule': endRule,
      if (endValue != null) 'end_value': endValue,
      if (state != null) 'state': state,
      if (clearOn != null) 'clear_on': clearOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CoversCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? personId,
    Value<CoverRole>? role,
    Value<String?>? friendName,
    Value<CoverEndRule?>? endRule,
    Value<int?>? endValue,
    Value<CoverState>? state,
    Value<String?>? clearOn,
    Value<int>? rowid,
  }) {
    return CoversCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      personId: personId ?? this.personId,
      role: role ?? this.role,
      friendName: friendName ?? this.friendName,
      endRule: endRule ?? this.endRule,
      endValue: endValue ?? this.endValue,
      state: state ?? this.state,
      clearOn: clearOn ?? this.clearOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $CoversTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $CoversTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $CoversTable.$converterrole.toSql(role.value),
      );
    }
    if (friendName.present) {
      map['friend_name'] = Variable<String>(friendName.value);
    }
    if (endRule.present) {
      map['end_rule'] = Variable<String>(
        $CoversTable.$converterendRulen.toSql(endRule.value),
      );
    }
    if (endValue.present) {
      map['end_value'] = Variable<int>(endValue.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $CoversTable.$converterstate.toSql(state.value),
      );
    }
    if (clearOn.present) {
      map['clear_on'] = Variable<String>(clearOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoversCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('role: $role, ')
          ..write('friendName: $friendName, ')
          ..write('endRule: $endRule, ')
          ..write('endValue: $endValue, ')
          ..write('state: $state, ')
          ..write('clearOn: $clearOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisitsTable extends Visits with TableInfo<$VisitsTable, VisitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($VisitsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($VisitsTable.$converterupdatedAt);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> happenedAt =
      GeneratedColumn<int>(
        'happened_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($VisitsTable.$converterhappenedAt);
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<VisitOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<VisitOutcome>($VisitsTable.$converteroutcome);
  static const VerificationMeta _discussedMeta = const VerificationMeta(
    'discussed',
  );
  @override
  late final GeneratedColumn<String> discussed = GeneratedColumn<String>(
    'discussed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextTopicMeta = const VerificationMeta(
    'nextTopic',
  );
  @override
  late final GeneratedColumn<String> nextTopic = GeneratedColumn<String>(
    'next_topic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverIdMeta = const VerificationMeta(
    'coverId',
  );
  @override
  late final GeneratedColumn<String> coverId = GeneratedColumn<String>(
    'cover_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES covers (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    personId,
    happenedAt,
    timeZone,
    outcome,
    discussed,
    nextTopic,
    authorName,
    coverId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<VisitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('discussed')) {
      context.handle(
        _discussedMeta,
        discussed.isAcceptableOrUnknown(data['discussed']!, _discussedMeta),
      );
    }
    if (data.containsKey('next_topic')) {
      context.handle(
        _nextTopicMeta,
        nextTopic.isAcceptableOrUnknown(data['next_topic']!, _nextTopicMeta),
      );
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    }
    if (data.containsKey('cover_id')) {
      context.handle(
        _coverIdMeta,
        coverId.isAcceptableOrUnknown(data['cover_id']!, _coverIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VisitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $VisitsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $VisitsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      happenedAt: $VisitsTable.$converterhappenedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}happened_at'],
        )!,
      ),
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      outcome: $VisitsTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      discussed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discussed'],
      ),
      nextTopic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_topic'],
      ),
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      ),
      coverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_id'],
      ),
    );
  }

  @override
  $VisitsTable createAlias(String alias) {
    return $VisitsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterhappenedAt = const UtcMillis();
  static TypeConverter<VisitOutcome, String> $converteroutcome = const WireEnum(
    VisitOutcome.values,
  );
}

class VisitRow extends DataClass implements Insertable<VisitRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String personId;
  final DateTime happenedAt;

  /// The IANA zone the visit happened in, such as `Africa/Nairobi`.
  final String timeZone;
  final VisitOutcome outcome;
  final String? discussed;
  final String? nextTopic;
  final String? authorName;
  final String? coverId;
  const VisitRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.personId,
    required this.happenedAt,
    required this.timeZone,
    required this.outcome,
    this.discussed,
    this.nextTopic,
    this.authorName,
    this.coverId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $VisitsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $VisitsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['person_id'] = Variable<String>(personId);
    {
      map['happened_at'] = Variable<int>(
        $VisitsTable.$converterhappenedAt.toSql(happenedAt),
      );
    }
    map['time_zone'] = Variable<String>(timeZone);
    {
      map['outcome'] = Variable<String>(
        $VisitsTable.$converteroutcome.toSql(outcome),
      );
    }
    if (!nullToAbsent || discussed != null) {
      map['discussed'] = Variable<String>(discussed);
    }
    if (!nullToAbsent || nextTopic != null) {
      map['next_topic'] = Variable<String>(nextTopic);
    }
    if (!nullToAbsent || authorName != null) {
      map['author_name'] = Variable<String>(authorName);
    }
    if (!nullToAbsent || coverId != null) {
      map['cover_id'] = Variable<String>(coverId);
    }
    return map;
  }

  VisitsCompanion toCompanion(bool nullToAbsent) {
    return VisitsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      personId: Value(personId),
      happenedAt: Value(happenedAt),
      timeZone: Value(timeZone),
      outcome: Value(outcome),
      discussed: discussed == null && nullToAbsent
          ? const Value.absent()
          : Value(discussed),
      nextTopic: nextTopic == null && nullToAbsent
          ? const Value.absent()
          : Value(nextTopic),
      authorName: authorName == null && nullToAbsent
          ? const Value.absent()
          : Value(authorName),
      coverId: coverId == null && nullToAbsent
          ? const Value.absent()
          : Value(coverId),
    );
  }

  factory VisitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisitRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      personId: serializer.fromJson<String>(json['personId']),
      happenedAt: serializer.fromJson<DateTime>(json['happenedAt']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      outcome: serializer.fromJson<VisitOutcome>(json['outcome']),
      discussed: serializer.fromJson<String?>(json['discussed']),
      nextTopic: serializer.fromJson<String?>(json['nextTopic']),
      authorName: serializer.fromJson<String?>(json['authorName']),
      coverId: serializer.fromJson<String?>(json['coverId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'personId': serializer.toJson<String>(personId),
      'happenedAt': serializer.toJson<DateTime>(happenedAt),
      'timeZone': serializer.toJson<String>(timeZone),
      'outcome': serializer.toJson<VisitOutcome>(outcome),
      'discussed': serializer.toJson<String?>(discussed),
      'nextTopic': serializer.toJson<String?>(nextTopic),
      'authorName': serializer.toJson<String?>(authorName),
      'coverId': serializer.toJson<String?>(coverId),
    };
  }

  VisitRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? personId,
    DateTime? happenedAt,
    String? timeZone,
    VisitOutcome? outcome,
    Value<String?> discussed = const Value.absent(),
    Value<String?> nextTopic = const Value.absent(),
    Value<String?> authorName = const Value.absent(),
    Value<String?> coverId = const Value.absent(),
  }) => VisitRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    personId: personId ?? this.personId,
    happenedAt: happenedAt ?? this.happenedAt,
    timeZone: timeZone ?? this.timeZone,
    outcome: outcome ?? this.outcome,
    discussed: discussed.present ? discussed.value : this.discussed,
    nextTopic: nextTopic.present ? nextTopic.value : this.nextTopic,
    authorName: authorName.present ? authorName.value : this.authorName,
    coverId: coverId.present ? coverId.value : this.coverId,
  );
  VisitRow copyWithCompanion(VisitsCompanion data) {
    return VisitRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      personId: data.personId.present ? data.personId.value : this.personId,
      happenedAt: data.happenedAt.present
          ? data.happenedAt.value
          : this.happenedAt,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      discussed: data.discussed.present ? data.discussed.value : this.discussed,
      nextTopic: data.nextTopic.present ? data.nextTopic.value : this.nextTopic,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      coverId: data.coverId.present ? data.coverId.value : this.coverId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisitRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('timeZone: $timeZone, ')
          ..write('outcome: $outcome, ')
          ..write('discussed: $discussed, ')
          ..write('nextTopic: $nextTopic, ')
          ..write('authorName: $authorName, ')
          ..write('coverId: $coverId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    personId,
    happenedAt,
    timeZone,
    outcome,
    discussed,
    nextTopic,
    authorName,
    coverId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisitRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.personId == this.personId &&
          other.happenedAt == this.happenedAt &&
          other.timeZone == this.timeZone &&
          other.outcome == this.outcome &&
          other.discussed == this.discussed &&
          other.nextTopic == this.nextTopic &&
          other.authorName == this.authorName &&
          other.coverId == this.coverId);
}

class VisitsCompanion extends UpdateCompanion<VisitRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> personId;
  final Value<DateTime> happenedAt;
  final Value<String> timeZone;
  final Value<VisitOutcome> outcome;
  final Value<String?> discussed;
  final Value<String?> nextTopic;
  final Value<String?> authorName;
  final Value<String?> coverId;
  final Value<int> rowid;
  const VisitsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.personId = const Value.absent(),
    this.happenedAt = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.outcome = const Value.absent(),
    this.discussed = const Value.absent(),
    this.nextTopic = const Value.absent(),
    this.authorName = const Value.absent(),
    this.coverId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisitsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String personId,
    required DateTime happenedAt,
    required String timeZone,
    required VisitOutcome outcome,
    this.discussed = const Value.absent(),
    this.nextTopic = const Value.absent(),
    this.authorName = const Value.absent(),
    this.coverId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       personId = Value(personId),
       happenedAt = Value(happenedAt),
       timeZone = Value(timeZone),
       outcome = Value(outcome);
  static Insertable<VisitRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? personId,
    Expression<int>? happenedAt,
    Expression<String>? timeZone,
    Expression<String>? outcome,
    Expression<String>? discussed,
    Expression<String>? nextTopic,
    Expression<String>? authorName,
    Expression<String>? coverId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (personId != null) 'person_id': personId,
      if (happenedAt != null) 'happened_at': happenedAt,
      if (timeZone != null) 'time_zone': timeZone,
      if (outcome != null) 'outcome': outcome,
      if (discussed != null) 'discussed': discussed,
      if (nextTopic != null) 'next_topic': nextTopic,
      if (authorName != null) 'author_name': authorName,
      if (coverId != null) 'cover_id': coverId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisitsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? personId,
    Value<DateTime>? happenedAt,
    Value<String>? timeZone,
    Value<VisitOutcome>? outcome,
    Value<String?>? discussed,
    Value<String?>? nextTopic,
    Value<String?>? authorName,
    Value<String?>? coverId,
    Value<int>? rowid,
  }) {
    return VisitsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      personId: personId ?? this.personId,
      happenedAt: happenedAt ?? this.happenedAt,
      timeZone: timeZone ?? this.timeZone,
      outcome: outcome ?? this.outcome,
      discussed: discussed ?? this.discussed,
      nextTopic: nextTopic ?? this.nextTopic,
      authorName: authorName ?? this.authorName,
      coverId: coverId ?? this.coverId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $VisitsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $VisitsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (happenedAt.present) {
      map['happened_at'] = Variable<int>(
        $VisitsTable.$converterhappenedAt.toSql(happenedAt.value),
      );
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $VisitsTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (discussed.present) {
      map['discussed'] = Variable<String>(discussed.value);
    }
    if (nextTopic.present) {
      map['next_topic'] = Variable<String>(nextTopic.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (coverId.present) {
      map['cover_id'] = Variable<String>(coverId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('happenedAt: $happenedAt, ')
          ..write('timeZone: $timeZone, ')
          ..write('outcome: $outcome, ')
          ..write('discussed: $discussed, ')
          ..write('nextTopic: $nextTopic, ')
          ..write('authorName: $authorName, ')
          ..write('coverId: $coverId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlannedVisitsTable extends PlannedVisits
    with TableInfo<$PlannedVisitsTable, PlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannedVisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlannedVisitsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlannedVisitsTable.$converterupdatedAt);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localTimeMeta = const VerificationMeta(
    'localTime',
  );
  @override
  late final GeneratedColumn<String> localTime = GeneratedColumn<String>(
    'local_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlanState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlanState>($PlannedVisitsTable.$converterstate);
  static const VerificationMeta _nudgeMinutesMeta = const VerificationMeta(
    'nudgeMinutes',
  );
  @override
  late final GeneratedColumn<int> nudgeMinutes = GeneratedColumn<int>(
    'nudge_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    personId,
    localDate,
    localTime,
    timeZone,
    state,
    nudgeMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planned_visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('local_time')) {
      context.handle(
        _localTimeMeta,
        localTime.isAcceptableOrUnknown(data['local_time']!, _localTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_localTimeMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('nudge_minutes')) {
      context.handle(
        _nudgeMinutesMeta,
        nudgeMinutes.isAcceptableOrUnknown(
          data['nudge_minutes']!,
          _nudgeMinutesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $PlannedVisitsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $PlannedVisitsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      localTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_time'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      state: $PlannedVisitsTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      nudgeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nudge_minutes'],
      ),
    );
  }

  @override
  $PlannedVisitsTable createAlias(String alias) {
    return $PlannedVisitsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
  static TypeConverter<PlanState, String> $converterstate = const WireEnum(
    PlanState.values,
  );
}

class PlanRow extends DataClass implements Insertable<PlanRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String personId;
  final String localDate;
  final String localTime;
  final String timeZone;
  final PlanState state;

  /// Null means the delay chosen in settings.
  final int? nudgeMinutes;
  const PlanRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.personId,
    required this.localDate,
    required this.localTime,
    required this.timeZone,
    required this.state,
    this.nudgeMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $PlannedVisitsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $PlannedVisitsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['person_id'] = Variable<String>(personId);
    map['local_date'] = Variable<String>(localDate);
    map['local_time'] = Variable<String>(localTime);
    map['time_zone'] = Variable<String>(timeZone);
    {
      map['state'] = Variable<String>(
        $PlannedVisitsTable.$converterstate.toSql(state),
      );
    }
    if (!nullToAbsent || nudgeMinutes != null) {
      map['nudge_minutes'] = Variable<int>(nudgeMinutes);
    }
    return map;
  }

  PlannedVisitsCompanion toCompanion(bool nullToAbsent) {
    return PlannedVisitsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      personId: Value(personId),
      localDate: Value(localDate),
      localTime: Value(localTime),
      timeZone: Value(timeZone),
      state: Value(state),
      nudgeMinutes: nudgeMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(nudgeMinutes),
    );
  }

  factory PlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      personId: serializer.fromJson<String>(json['personId']),
      localDate: serializer.fromJson<String>(json['localDate']),
      localTime: serializer.fromJson<String>(json['localTime']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      state: serializer.fromJson<PlanState>(json['state']),
      nudgeMinutes: serializer.fromJson<int?>(json['nudgeMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'personId': serializer.toJson<String>(personId),
      'localDate': serializer.toJson<String>(localDate),
      'localTime': serializer.toJson<String>(localTime),
      'timeZone': serializer.toJson<String>(timeZone),
      'state': serializer.toJson<PlanState>(state),
      'nudgeMinutes': serializer.toJson<int?>(nudgeMinutes),
    };
  }

  PlanRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? personId,
    String? localDate,
    String? localTime,
    String? timeZone,
    PlanState? state,
    Value<int?> nudgeMinutes = const Value.absent(),
  }) => PlanRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    personId: personId ?? this.personId,
    localDate: localDate ?? this.localDate,
    localTime: localTime ?? this.localTime,
    timeZone: timeZone ?? this.timeZone,
    state: state ?? this.state,
    nudgeMinutes: nudgeMinutes.present ? nudgeMinutes.value : this.nudgeMinutes,
  );
  PlanRow copyWithCompanion(PlannedVisitsCompanion data) {
    return PlanRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      personId: data.personId.present ? data.personId.value : this.personId,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      localTime: data.localTime.present ? data.localTime.value : this.localTime,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      state: data.state.present ? data.state.value : this.state,
      nudgeMinutes: data.nudgeMinutes.present
          ? data.nudgeMinutes.value
          : this.nudgeMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('localDate: $localDate, ')
          ..write('localTime: $localTime, ')
          ..write('timeZone: $timeZone, ')
          ..write('state: $state, ')
          ..write('nudgeMinutes: $nudgeMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    personId,
    localDate,
    localTime,
    timeZone,
    state,
    nudgeMinutes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.personId == this.personId &&
          other.localDate == this.localDate &&
          other.localTime == this.localTime &&
          other.timeZone == this.timeZone &&
          other.state == this.state &&
          other.nudgeMinutes == this.nudgeMinutes);
}

class PlannedVisitsCompanion extends UpdateCompanion<PlanRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> personId;
  final Value<String> localDate;
  final Value<String> localTime;
  final Value<String> timeZone;
  final Value<PlanState> state;
  final Value<int?> nudgeMinutes;
  final Value<int> rowid;
  const PlannedVisitsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.personId = const Value.absent(),
    this.localDate = const Value.absent(),
    this.localTime = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.state = const Value.absent(),
    this.nudgeMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlannedVisitsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String personId,
    required String localDate,
    required String localTime,
    required String timeZone,
    required PlanState state,
    this.nudgeMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       personId = Value(personId),
       localDate = Value(localDate),
       localTime = Value(localTime),
       timeZone = Value(timeZone),
       state = Value(state);
  static Insertable<PlanRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? personId,
    Expression<String>? localDate,
    Expression<String>? localTime,
    Expression<String>? timeZone,
    Expression<String>? state,
    Expression<int>? nudgeMinutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (personId != null) 'person_id': personId,
      if (localDate != null) 'local_date': localDate,
      if (localTime != null) 'local_time': localTime,
      if (timeZone != null) 'time_zone': timeZone,
      if (state != null) 'state': state,
      if (nudgeMinutes != null) 'nudge_minutes': nudgeMinutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlannedVisitsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? personId,
    Value<String>? localDate,
    Value<String>? localTime,
    Value<String>? timeZone,
    Value<PlanState>? state,
    Value<int?>? nudgeMinutes,
    Value<int>? rowid,
  }) {
    return PlannedVisitsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      personId: personId ?? this.personId,
      localDate: localDate ?? this.localDate,
      localTime: localTime ?? this.localTime,
      timeZone: timeZone ?? this.timeZone,
      state: state ?? this.state,
      nudgeMinutes: nudgeMinutes ?? this.nudgeMinutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $PlannedVisitsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $PlannedVisitsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (localTime.present) {
      map['local_time'] = Variable<String>(localTime.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $PlannedVisitsTable.$converterstate.toSql(state.value),
      );
    }
    if (nudgeMinutes.present) {
      map['nudge_minutes'] = Variable<int>(nudgeMinutes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannedVisitsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('localDate: $localDate, ')
          ..write('localTime: $localTime, ')
          ..write('timeZone: $timeZone, ')
          ..write('state: $state, ')
          ..write('nudgeMinutes: $nudgeMinutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, ReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RemindersTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($RemindersTable.$converterupdatedAt);
  static const VerificationMeta _plannedVisitIdMeta = const VerificationMeta(
    'plannedVisitId',
  );
  @override
  late final GeneratedColumn<String> plannedVisitId = GeneratedColumn<String>(
    'planned_visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES planned_visits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _offsetMinutesMeta = const VerificationMeta(
    'offsetMinutes',
  );
  @override
  late final GeneratedColumn<int> offsetMinutes = GeneratedColumn<int>(
    'offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformIdMeta = const VerificationMeta(
    'platformId',
  );
  @override
  late final GeneratedColumn<int> platformId = GeneratedColumn<int>(
    'platform_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    plannedVisitId,
    offsetMinutes,
    platformId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('planned_visit_id')) {
      context.handle(
        _plannedVisitIdMeta,
        plannedVisitId.isAcceptableOrUnknown(
          data['planned_visit_id']!,
          _plannedVisitIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plannedVisitIdMeta);
    }
    if (data.containsKey('offset_minutes')) {
      context.handle(
        _offsetMinutesMeta,
        offsetMinutes.isAcceptableOrUnknown(
          data['offset_minutes']!,
          _offsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_offsetMinutesMeta);
    }
    if (data.containsKey('platform_id')) {
      context.handle(
        _platformIdMeta,
        platformId.isAcceptableOrUnknown(data['platform_id']!, _platformIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $RemindersTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $RemindersTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      plannedVisitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_visit_id'],
      )!,
      offsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_minutes'],
      )!,
      platformId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}platform_id'],
      ),
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
}

class ReminderRow extends DataClass implements Insertable<ReminderRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String plannedVisitId;
  final int offsetMinutes;
  final int? platformId;
  const ReminderRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.plannedVisitId,
    required this.offsetMinutes,
    this.platformId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $RemindersTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $RemindersTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['planned_visit_id'] = Variable<String>(plannedVisitId);
    map['offset_minutes'] = Variable<int>(offsetMinutes);
    if (!nullToAbsent || platformId != null) {
      map['platform_id'] = Variable<int>(platformId);
    }
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      plannedVisitId: Value(plannedVisitId),
      offsetMinutes: Value(offsetMinutes),
      platformId: platformId == null && nullToAbsent
          ? const Value.absent()
          : Value(platformId),
    );
  }

  factory ReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      plannedVisitId: serializer.fromJson<String>(json['plannedVisitId']),
      offsetMinutes: serializer.fromJson<int>(json['offsetMinutes']),
      platformId: serializer.fromJson<int?>(json['platformId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'plannedVisitId': serializer.toJson<String>(plannedVisitId),
      'offsetMinutes': serializer.toJson<int>(offsetMinutes),
      'platformId': serializer.toJson<int?>(platformId),
    };
  }

  ReminderRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? plannedVisitId,
    int? offsetMinutes,
    Value<int?> platformId = const Value.absent(),
  }) => ReminderRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    plannedVisitId: plannedVisitId ?? this.plannedVisitId,
    offsetMinutes: offsetMinutes ?? this.offsetMinutes,
    platformId: platformId.present ? platformId.value : this.platformId,
  );
  ReminderRow copyWithCompanion(RemindersCompanion data) {
    return ReminderRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      plannedVisitId: data.plannedVisitId.present
          ? data.plannedVisitId.value
          : this.plannedVisitId,
      offsetMinutes: data.offsetMinutes.present
          ? data.offsetMinutes.value
          : this.offsetMinutes,
      platformId: data.platformId.present
          ? data.platformId.value
          : this.platformId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('plannedVisitId: $plannedVisitId, ')
          ..write('offsetMinutes: $offsetMinutes, ')
          ..write('platformId: $platformId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    plannedVisitId,
    offsetMinutes,
    platformId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.plannedVisitId == this.plannedVisitId &&
          other.offsetMinutes == this.offsetMinutes &&
          other.platformId == this.platformId);
}

class RemindersCompanion extends UpdateCompanion<ReminderRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> plannedVisitId;
  final Value<int> offsetMinutes;
  final Value<int?> platformId;
  final Value<int> rowid;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.plannedVisitId = const Value.absent(),
    this.offsetMinutes = const Value.absent(),
    this.platformId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RemindersCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String plannedVisitId,
    required int offsetMinutes,
    this.platformId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       plannedVisitId = Value(plannedVisitId),
       offsetMinutes = Value(offsetMinutes);
  static Insertable<ReminderRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? plannedVisitId,
    Expression<int>? offsetMinutes,
    Expression<int>? platformId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (plannedVisitId != null) 'planned_visit_id': plannedVisitId,
      if (offsetMinutes != null) 'offset_minutes': offsetMinutes,
      if (platformId != null) 'platform_id': platformId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RemindersCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? plannedVisitId,
    Value<int>? offsetMinutes,
    Value<int?>? platformId,
    Value<int>? rowid,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      plannedVisitId: plannedVisitId ?? this.plannedVisitId,
      offsetMinutes: offsetMinutes ?? this.offsetMinutes,
      platformId: platformId ?? this.platformId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $RemindersTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $RemindersTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (plannedVisitId.present) {
      map['planned_visit_id'] = Variable<String>(plannedVisitId.value);
    }
    if (offsetMinutes.present) {
      map['offset_minutes'] = Variable<int>(offsetMinutes.value);
    }
    if (platformId.present) {
      map['platform_id'] = Variable<int>(platformId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('plannedVisitId: $plannedVisitId, ')
          ..write('offsetMinutes: $offsetMinutes, ')
          ..write('platformId: $platformId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudiesTable extends Studies with TableInfo<$StudiesTable, StudyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($StudiesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($StudiesTable.$converterupdatedAt);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _publicationMeta = const VerificationMeta(
    'publication',
  );
  @override
  late final GeneratedColumn<String> publication = GeneratedColumn<String>(
    'publication',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lessonMeta = const VerificationMeta('lesson');
  @override
  late final GeneratedColumn<String> lesson = GeneratedColumn<String>(
    'lesson',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressNoteMeta = const VerificationMeta(
    'progressNote',
  );
  @override
  late final GeneratedColumn<String> progressNote = GeneratedColumn<String>(
    'progress_note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    personId,
    publication,
    lesson,
    progressNote,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'studies';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('publication')) {
      context.handle(
        _publicationMeta,
        publication.isAcceptableOrUnknown(
          data['publication']!,
          _publicationMeta,
        ),
      );
    }
    if (data.containsKey('lesson')) {
      context.handle(
        _lessonMeta,
        lesson.isAcceptableOrUnknown(data['lesson']!, _lessonMeta),
      );
    }
    if (data.containsKey('progress_note')) {
      context.handle(
        _progressNoteMeta,
        progressNote.isAcceptableOrUnknown(
          data['progress_note']!,
          _progressNoteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $StudiesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $StudiesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      publication: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publication'],
      ),
      lesson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson'],
      ),
      progressNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}progress_note'],
      ),
    );
  }

  @override
  $StudiesTable createAlias(String alias) {
    return $StudiesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
}

class StudyRow extends DataClass implements Insertable<StudyRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String personId;
  final String? publication;
  final String? lesson;
  final String? progressNote;
  const StudyRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.personId,
    this.publication,
    this.lesson,
    this.progressNote,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $StudiesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $StudiesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['person_id'] = Variable<String>(personId);
    if (!nullToAbsent || publication != null) {
      map['publication'] = Variable<String>(publication);
    }
    if (!nullToAbsent || lesson != null) {
      map['lesson'] = Variable<String>(lesson);
    }
    if (!nullToAbsent || progressNote != null) {
      map['progress_note'] = Variable<String>(progressNote);
    }
    return map;
  }

  StudiesCompanion toCompanion(bool nullToAbsent) {
    return StudiesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      personId: Value(personId),
      publication: publication == null && nullToAbsent
          ? const Value.absent()
          : Value(publication),
      lesson: lesson == null && nullToAbsent
          ? const Value.absent()
          : Value(lesson),
      progressNote: progressNote == null && nullToAbsent
          ? const Value.absent()
          : Value(progressNote),
    );
  }

  factory StudyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      personId: serializer.fromJson<String>(json['personId']),
      publication: serializer.fromJson<String?>(json['publication']),
      lesson: serializer.fromJson<String?>(json['lesson']),
      progressNote: serializer.fromJson<String?>(json['progressNote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'personId': serializer.toJson<String>(personId),
      'publication': serializer.toJson<String?>(publication),
      'lesson': serializer.toJson<String?>(lesson),
      'progressNote': serializer.toJson<String?>(progressNote),
    };
  }

  StudyRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? personId,
    Value<String?> publication = const Value.absent(),
    Value<String?> lesson = const Value.absent(),
    Value<String?> progressNote = const Value.absent(),
  }) => StudyRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    personId: personId ?? this.personId,
    publication: publication.present ? publication.value : this.publication,
    lesson: lesson.present ? lesson.value : this.lesson,
    progressNote: progressNote.present ? progressNote.value : this.progressNote,
  );
  StudyRow copyWithCompanion(StudiesCompanion data) {
    return StudyRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      personId: data.personId.present ? data.personId.value : this.personId,
      publication: data.publication.present
          ? data.publication.value
          : this.publication,
      lesson: data.lesson.present ? data.lesson.value : this.lesson,
      progressNote: data.progressNote.present
          ? data.progressNote.value
          : this.progressNote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('publication: $publication, ')
          ..write('lesson: $lesson, ')
          ..write('progressNote: $progressNote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    personId,
    publication,
    lesson,
    progressNote,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.personId == this.personId &&
          other.publication == this.publication &&
          other.lesson == this.lesson &&
          other.progressNote == this.progressNote);
}

class StudiesCompanion extends UpdateCompanion<StudyRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> personId;
  final Value<String?> publication;
  final Value<String?> lesson;
  final Value<String?> progressNote;
  final Value<int> rowid;
  const StudiesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.personId = const Value.absent(),
    this.publication = const Value.absent(),
    this.lesson = const Value.absent(),
    this.progressNote = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudiesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String personId,
    this.publication = const Value.absent(),
    this.lesson = const Value.absent(),
    this.progressNote = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       personId = Value(personId);
  static Insertable<StudyRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? personId,
    Expression<String>? publication,
    Expression<String>? lesson,
    Expression<String>? progressNote,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (personId != null) 'person_id': personId,
      if (publication != null) 'publication': publication,
      if (lesson != null) 'lesson': lesson,
      if (progressNote != null) 'progress_note': progressNote,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudiesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? personId,
    Value<String?>? publication,
    Value<String?>? lesson,
    Value<String?>? progressNote,
    Value<int>? rowid,
  }) {
    return StudiesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      personId: personId ?? this.personId,
      publication: publication ?? this.publication,
      lesson: lesson ?? this.lesson,
      progressNote: progressNote ?? this.progressNote,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $StudiesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $StudiesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (publication.present) {
      map['publication'] = Variable<String>(publication.value);
    }
    if (lesson.present) {
      map['lesson'] = Variable<String>(lesson.value);
    }
    if (progressNote.present) {
      map['progress_note'] = Variable<String>(progressNote.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudiesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('publication: $publication, ')
          ..write('lesson: $lesson, ')
          ..write('progressNote: $progressNote, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ToolboxItemsTable extends ToolboxItems
    with TableInfo<$ToolboxItemsTable, ToolboxItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ToolboxItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ToolboxItemsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ToolboxItemsTable.$converterupdatedAt);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastUsedAt =
      GeneratedColumn<int>(
        'last_used_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ToolboxItemsTable.$converterlastUsedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    title,
    link,
    lastUsedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'toolbox_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ToolboxItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ToolboxItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ToolboxItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $ToolboxItemsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ToolboxItemsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      ),
      lastUsedAt: $ToolboxItemsTable.$converterlastUsedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_used_at'],
        ),
      ),
    );
  }

  @override
  $ToolboxItemsTable createAlias(String alias) {
    return $ToolboxItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterlastUsedAt = const UtcMillis();
  static TypeConverter<DateTime?, int?> $converterlastUsedAtn =
      NullAwareTypeConverter.wrap($converterlastUsedAt);
}

class ToolboxItemRow extends DataClass implements Insertable<ToolboxItemRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String title;
  final String? link;
  final DateTime? lastUsedAt;
  const ToolboxItemRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.title,
    this.link,
    this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $ToolboxItemsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $ToolboxItemsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || link != null) {
      map['link'] = Variable<String>(link);
    }
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<int>(
        $ToolboxItemsTable.$converterlastUsedAtn.toSql(lastUsedAt),
      );
    }
    return map;
  }

  ToolboxItemsCompanion toCompanion(bool nullToAbsent) {
    return ToolboxItemsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      title: Value(title),
      link: link == null && nullToAbsent ? const Value.absent() : Value(link),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
    );
  }

  factory ToolboxItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ToolboxItemRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      title: serializer.fromJson<String>(json['title']),
      link: serializer.fromJson<String?>(json['link']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'title': serializer.toJson<String>(title),
      'link': serializer.toJson<String?>(link),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
    };
  }

  ToolboxItemRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? title,
    Value<String?> link = const Value.absent(),
    Value<DateTime?> lastUsedAt = const Value.absent(),
  }) => ToolboxItemRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    title: title ?? this.title,
    link: link.present ? link.value : this.link,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
  );
  ToolboxItemRow copyWithCompanion(ToolboxItemsCompanion data) {
    return ToolboxItemRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      title: data.title.present ? data.title.value : this.title,
      link: data.link.present ? data.link.value : this.link,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ToolboxItemRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('link: $link, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, title, link, lastUsedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ToolboxItemRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.title == this.title &&
          other.link == this.link &&
          other.lastUsedAt == this.lastUsedAt);
}

class ToolboxItemsCompanion extends UpdateCompanion<ToolboxItemRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> title;
  final Value<String?> link;
  final Value<DateTime?> lastUsedAt;
  final Value<int> rowid;
  const ToolboxItemsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.title = const Value.absent(),
    this.link = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ToolboxItemsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String title,
    this.link = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       title = Value(title);
  static Insertable<ToolboxItemRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? title,
    Expression<String>? link,
    Expression<int>? lastUsedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (title != null) 'title': title,
      if (link != null) 'link': link,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ToolboxItemsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? title,
    Value<String?>? link,
    Value<DateTime?>? lastUsedAt,
    Value<int>? rowid,
  }) {
    return ToolboxItemsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      title: title ?? this.title,
      link: link ?? this.link,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $ToolboxItemsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $ToolboxItemsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<int>(
        $ToolboxItemsTable.$converterlastUsedAtn.toSql(lastUsedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ToolboxItemsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('title: $title, ')
          ..write('link: $link, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisitItemsTable extends VisitItems
    with TableInfo<$VisitItemsTable, VisitItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($VisitItemsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($VisitItemsTable.$converterupdatedAt);
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES visits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _toolboxItemIdMeta = const VerificationMeta(
    'toolboxItemId',
  );
  @override
  late final GeneratedColumn<String> toolboxItemId = GeneratedColumn<String>(
    'toolbox_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toolbox_items (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _coveredMeta = const VerificationMeta(
    'covered',
  );
  @override
  late final GeneratedColumn<String> covered = GeneratedColumn<String>(
    'covered',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    visitId,
    toolboxItemId,
    covered,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visit_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<VisitItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
    if (data.containsKey('toolbox_item_id')) {
      context.handle(
        _toolboxItemIdMeta,
        toolboxItemId.isAcceptableOrUnknown(
          data['toolbox_item_id']!,
          _toolboxItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toolboxItemIdMeta);
    }
    if (data.containsKey('covered')) {
      context.handle(
        _coveredMeta,
        covered.isAcceptableOrUnknown(data['covered']!, _coveredMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VisitItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisitItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $VisitItemsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $VisitItemsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      toolboxItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toolbox_item_id'],
      )!,
      covered: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}covered'],
      ),
    );
  }

  @override
  $VisitItemsTable createAlias(String alias) {
    return $VisitItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
}

class VisitItemRow extends DataClass implements Insertable<VisitItemRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String visitId;

  /// Restricted, so tidying the toolbox can never erase a visit's history.
  final String toolboxItemId;
  final String? covered;
  const VisitItemRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.visitId,
    required this.toolboxItemId,
    this.covered,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $VisitItemsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $VisitItemsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['visit_id'] = Variable<String>(visitId);
    map['toolbox_item_id'] = Variable<String>(toolboxItemId);
    if (!nullToAbsent || covered != null) {
      map['covered'] = Variable<String>(covered);
    }
    return map;
  }

  VisitItemsCompanion toCompanion(bool nullToAbsent) {
    return VisitItemsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      visitId: Value(visitId),
      toolboxItemId: Value(toolboxItemId),
      covered: covered == null && nullToAbsent
          ? const Value.absent()
          : Value(covered),
    );
  }

  factory VisitItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisitItemRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      visitId: serializer.fromJson<String>(json['visitId']),
      toolboxItemId: serializer.fromJson<String>(json['toolboxItemId']),
      covered: serializer.fromJson<String?>(json['covered']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'visitId': serializer.toJson<String>(visitId),
      'toolboxItemId': serializer.toJson<String>(toolboxItemId),
      'covered': serializer.toJson<String?>(covered),
    };
  }

  VisitItemRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? visitId,
    String? toolboxItemId,
    Value<String?> covered = const Value.absent(),
  }) => VisitItemRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    visitId: visitId ?? this.visitId,
    toolboxItemId: toolboxItemId ?? this.toolboxItemId,
    covered: covered.present ? covered.value : this.covered,
  );
  VisitItemRow copyWithCompanion(VisitItemsCompanion data) {
    return VisitItemRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      toolboxItemId: data.toolboxItemId.present
          ? data.toolboxItemId.value
          : this.toolboxItemId,
      covered: data.covered.present ? data.covered.value : this.covered,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisitItemRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('visitId: $visitId, ')
          ..write('toolboxItemId: $toolboxItemId, ')
          ..write('covered: $covered')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, visitId, toolboxItemId, covered);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisitItemRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.visitId == this.visitId &&
          other.toolboxItemId == this.toolboxItemId &&
          other.covered == this.covered);
}

class VisitItemsCompanion extends UpdateCompanion<VisitItemRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> visitId;
  final Value<String> toolboxItemId;
  final Value<String?> covered;
  final Value<int> rowid;
  const VisitItemsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.visitId = const Value.absent(),
    this.toolboxItemId = const Value.absent(),
    this.covered = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisitItemsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String visitId,
    required String toolboxItemId,
    this.covered = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       visitId = Value(visitId),
       toolboxItemId = Value(toolboxItemId);
  static Insertable<VisitItemRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? visitId,
    Expression<String>? toolboxItemId,
    Expression<String>? covered,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (visitId != null) 'visit_id': visitId,
      if (toolboxItemId != null) 'toolbox_item_id': toolboxItemId,
      if (covered != null) 'covered': covered,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisitItemsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? visitId,
    Value<String>? toolboxItemId,
    Value<String?>? covered,
    Value<int>? rowid,
  }) {
    return VisitItemsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      visitId: visitId ?? this.visitId,
      toolboxItemId: toolboxItemId ?? this.toolboxItemId,
      covered: covered ?? this.covered,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $VisitItemsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $VisitItemsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (toolboxItemId.present) {
      map['toolbox_item_id'] = Variable<String>(toolboxItemId.value);
    }
    if (covered.present) {
      map['covered'] = Variable<String>(covered.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitItemsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('visitId: $visitId, ')
          ..write('toolboxItemId: $toolboxItemId, ')
          ..write('covered: $covered, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VoiceNotesTable extends VoiceNotes
    with TableInfo<$VoiceNotesTable, VoiceNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VoiceNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($VoiceNotesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($VoiceNotesTable.$converterupdatedAt);
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES visits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    visitId,
    fileName,
    seconds,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voice_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<VoiceNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VoiceNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VoiceNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $VoiceNotesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $VoiceNotesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
    );
  }

  @override
  $VoiceNotesTable createAlias(String alias) {
    return $VoiceNotesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
}

class VoiceNoteRow extends DataClass implements Insertable<VoiceNoteRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String visitId;
  final String fileName;
  final int seconds;
  const VoiceNoteRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.visitId,
    required this.fileName,
    required this.seconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $VoiceNotesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $VoiceNotesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['visit_id'] = Variable<String>(visitId);
    map['file_name'] = Variable<String>(fileName);
    map['seconds'] = Variable<int>(seconds);
    return map;
  }

  VoiceNotesCompanion toCompanion(bool nullToAbsent) {
    return VoiceNotesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      visitId: Value(visitId),
      fileName: Value(fileName),
      seconds: Value(seconds),
    );
  }

  factory VoiceNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VoiceNoteRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      visitId: serializer.fromJson<String>(json['visitId']),
      fileName: serializer.fromJson<String>(json['fileName']),
      seconds: serializer.fromJson<int>(json['seconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'visitId': serializer.toJson<String>(visitId),
      'fileName': serializer.toJson<String>(fileName),
      'seconds': serializer.toJson<int>(seconds),
    };
  }

  VoiceNoteRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? visitId,
    String? fileName,
    int? seconds,
  }) => VoiceNoteRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    visitId: visitId ?? this.visitId,
    fileName: fileName ?? this.fileName,
    seconds: seconds ?? this.seconds,
  );
  VoiceNoteRow copyWithCompanion(VoiceNotesCompanion data) {
    return VoiceNoteRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VoiceNoteRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('visitId: $visitId, ')
          ..write('fileName: $fileName, ')
          ..write('seconds: $seconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, visitId, fileName, seconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VoiceNoteRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.visitId == this.visitId &&
          other.fileName == this.fileName &&
          other.seconds == this.seconds);
}

class VoiceNotesCompanion extends UpdateCompanion<VoiceNoteRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> visitId;
  final Value<String> fileName;
  final Value<int> seconds;
  final Value<int> rowid;
  const VoiceNotesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.visitId = const Value.absent(),
    this.fileName = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VoiceNotesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String visitId,
    required String fileName,
    required int seconds,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       visitId = Value(visitId),
       fileName = Value(fileName),
       seconds = Value(seconds);
  static Insertable<VoiceNoteRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? visitId,
    Expression<String>? fileName,
    Expression<int>? seconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (visitId != null) 'visit_id': visitId,
      if (fileName != null) 'file_name': fileName,
      if (seconds != null) 'seconds': seconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VoiceNotesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? visitId,
    Value<String>? fileName,
    Value<int>? seconds,
    Value<int>? rowid,
  }) {
    return VoiceNotesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      visitId: visitId ?? this.visitId,
      fileName: fileName ?? this.fileName,
      seconds: seconds ?? this.seconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $VoiceNotesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $VoiceNotesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VoiceNotesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('visitId: $visitId, ')
          ..write('fileName: $fileName, ')
          ..write('seconds: $seconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MinistryDaysTable extends MinistryDays
    with TableInfo<$MinistryDaysTable, MinistryDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MinistryDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MinistryDaysTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MinistryDaysTable.$converterupdatedAt);
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutesMeta = const VerificationMeta(
    'minutes',
  );
  @override
  late final GeneratedColumn<int> minutes = GeneratedColumn<int>(
    'minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _campaignMeta = const VerificationMeta(
    'campaign',
  );
  @override
  late final GeneratedColumn<String> campaign = GeneratedColumn<String>(
    'campaign',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    localDate,
    minutes,
    kind,
    campaign,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ministry_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<MinistryDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('minutes')) {
      context.handle(
        _minutesMeta,
        minutes.isAcceptableOrUnknown(data['minutes']!, _minutesMeta),
      );
    } else if (isInserting) {
      context.missing(_minutesMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('campaign')) {
      context.handle(
        _campaignMeta,
        campaign.isAcceptableOrUnknown(data['campaign']!, _campaignMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MinistryDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MinistryDayRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $MinistryDaysTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $MinistryDaysTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      minutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutes'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      ),
      campaign: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campaign'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $MinistryDaysTable createAlias(String alias) {
    return $MinistryDaysTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
}

class MinistryDayRow extends DataClass implements Insertable<MinistryDayRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String localDate;
  final int minutes;
  final String? kind;
  final String? campaign;
  final String? note;
  const MinistryDayRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.localDate,
    required this.minutes,
    this.kind,
    this.campaign,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $MinistryDaysTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $MinistryDaysTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['local_date'] = Variable<String>(localDate);
    map['minutes'] = Variable<int>(minutes);
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || campaign != null) {
      map['campaign'] = Variable<String>(campaign);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  MinistryDaysCompanion toCompanion(bool nullToAbsent) {
    return MinistryDaysCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      localDate: Value(localDate),
      minutes: Value(minutes),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      campaign: campaign == null && nullToAbsent
          ? const Value.absent()
          : Value(campaign),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory MinistryDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MinistryDayRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      localDate: serializer.fromJson<String>(json['localDate']),
      minutes: serializer.fromJson<int>(json['minutes']),
      kind: serializer.fromJson<String?>(json['kind']),
      campaign: serializer.fromJson<String?>(json['campaign']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'localDate': serializer.toJson<String>(localDate),
      'minutes': serializer.toJson<int>(minutes),
      'kind': serializer.toJson<String?>(kind),
      'campaign': serializer.toJson<String?>(campaign),
      'note': serializer.toJson<String?>(note),
    };
  }

  MinistryDayRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? localDate,
    int? minutes,
    Value<String?> kind = const Value.absent(),
    Value<String?> campaign = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => MinistryDayRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    localDate: localDate ?? this.localDate,
    minutes: minutes ?? this.minutes,
    kind: kind.present ? kind.value : this.kind,
    campaign: campaign.present ? campaign.value : this.campaign,
    note: note.present ? note.value : this.note,
  );
  MinistryDayRow copyWithCompanion(MinistryDaysCompanion data) {
    return MinistryDayRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      minutes: data.minutes.present ? data.minutes.value : this.minutes,
      kind: data.kind.present ? data.kind.value : this.kind,
      campaign: data.campaign.present ? data.campaign.value : this.campaign,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MinistryDayRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localDate: $localDate, ')
          ..write('minutes: $minutes, ')
          ..write('kind: $kind, ')
          ..write('campaign: $campaign, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    localDate,
    minutes,
    kind,
    campaign,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MinistryDayRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.localDate == this.localDate &&
          other.minutes == this.minutes &&
          other.kind == this.kind &&
          other.campaign == this.campaign &&
          other.note == this.note);
}

class MinistryDaysCompanion extends UpdateCompanion<MinistryDayRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> localDate;
  final Value<int> minutes;
  final Value<String?> kind;
  final Value<String?> campaign;
  final Value<String?> note;
  final Value<int> rowid;
  const MinistryDaysCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.localDate = const Value.absent(),
    this.minutes = const Value.absent(),
    this.kind = const Value.absent(),
    this.campaign = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MinistryDaysCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required String localDate,
    required int minutes,
    this.kind = const Value.absent(),
    this.campaign = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       localDate = Value(localDate),
       minutes = Value(minutes);
  static Insertable<MinistryDayRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? localDate,
    Expression<int>? minutes,
    Expression<String>? kind,
    Expression<String>? campaign,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (localDate != null) 'local_date': localDate,
      if (minutes != null) 'minutes': minutes,
      if (kind != null) 'kind': kind,
      if (campaign != null) 'campaign': campaign,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MinistryDaysCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? localDate,
    Value<int>? minutes,
    Value<String?>? kind,
    Value<String?>? campaign,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return MinistryDaysCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      localDate: localDate ?? this.localDate,
      minutes: minutes ?? this.minutes,
      kind: kind ?? this.kind,
      campaign: campaign ?? this.campaign,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $MinistryDaysTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $MinistryDaysTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (minutes.present) {
      map['minutes'] = Variable<int>(minutes.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (campaign.present) {
      map['campaign'] = Variable<String>(campaign.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MinistryDaysCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('localDate: $localDate, ')
          ..write('minutes: $minutes, ')
          ..write('kind: $kind, ')
          ..write('campaign: $campaign, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SharesTable extends Shares with TableInfo<$SharesTable, ShareRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SharesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SharesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SharesTable.$converterupdatedAt);
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<String> serverId = GeneratedColumn<String>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _manageTokenMeta = const VerificationMeta(
    'manageToken',
  );
  @override
  late final GeneratedColumn<String> manageToken = GeneratedColumn<String>(
    'manage_token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personIdsMeta = const VerificationMeta(
    'personIds',
  );
  @override
  late final GeneratedColumn<String> personIds = GeneratedColumn<String>(
    'person_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> expiresAt =
      GeneratedColumn<int>(
        'expires_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SharesTable.$converterexpiresAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    serverId,
    manageToken,
    personIds,
    state,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shares';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShareRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('manage_token')) {
      context.handle(
        _manageTokenMeta,
        manageToken.isAcceptableOrUnknown(
          data['manage_token']!,
          _manageTokenMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_manageTokenMeta);
    }
    if (data.containsKey('person_ids')) {
      context.handle(
        _personIdsMeta,
        personIds.isAcceptableOrUnknown(data['person_ids']!, _personIdsMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdsMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShareRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShareRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: $SharesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $SharesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_id'],
      ),
      manageToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manage_token'],
      )!,
      personIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_ids'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      expiresAt: $SharesTable.$converterexpiresAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}expires_at'],
        )!,
      ),
    );
  }

  @override
  $SharesTable createAlias(String alias) {
    return $SharesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterexpiresAt = const UtcMillis();
}

class ShareRow extends DataClass implements Insertable<ShareRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? serverId;

  /// Private to this phone. Never put it in a share or a backup.
  final String manageToken;

  /// A JSON list of people's random IDs, and nothing else about them.
  final String personIds;
  final String state;
  final DateTime expiresAt;
  const ShareRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.serverId,
    required this.manageToken,
    required this.personIds,
    required this.state,
    required this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['created_at'] = Variable<int>(
        $SharesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $SharesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<String>(serverId);
    }
    map['manage_token'] = Variable<String>(manageToken);
    map['person_ids'] = Variable<String>(personIds);
    map['state'] = Variable<String>(state);
    {
      map['expires_at'] = Variable<int>(
        $SharesTable.$converterexpiresAt.toSql(expiresAt),
      );
    }
    return map;
  }

  SharesCompanion toCompanion(bool nullToAbsent) {
    return SharesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      serverId: serverId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverId),
      manageToken: Value(manageToken),
      personIds: Value(personIds),
      state: Value(state),
      expiresAt: Value(expiresAt),
    );
  }

  factory ShareRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShareRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      serverId: serializer.fromJson<String?>(json['serverId']),
      manageToken: serializer.fromJson<String>(json['manageToken']),
      personIds: serializer.fromJson<String>(json['personIds']),
      state: serializer.fromJson<String>(json['state']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'serverId': serializer.toJson<String?>(serverId),
      'manageToken': serializer.toJson<String>(manageToken),
      'personIds': serializer.toJson<String>(personIds),
      'state': serializer.toJson<String>(state),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
    };
  }

  ShareRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> serverId = const Value.absent(),
    String? manageToken,
    String? personIds,
    String? state,
    DateTime? expiresAt,
  }) => ShareRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    serverId: serverId.present ? serverId.value : this.serverId,
    manageToken: manageToken ?? this.manageToken,
    personIds: personIds ?? this.personIds,
    state: state ?? this.state,
    expiresAt: expiresAt ?? this.expiresAt,
  );
  ShareRow copyWithCompanion(SharesCompanion data) {
    return ShareRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      manageToken: data.manageToken.present
          ? data.manageToken.value
          : this.manageToken,
      personIds: data.personIds.present ? data.personIds.value : this.personIds,
      state: data.state.present ? data.state.value : this.state,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShareRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverId: $serverId, ')
          ..write('manageToken: $manageToken, ')
          ..write('personIds: $personIds, ')
          ..write('state: $state, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    serverId,
    manageToken,
    personIds,
    state,
    expiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShareRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.serverId == this.serverId &&
          other.manageToken == this.manageToken &&
          other.personIds == this.personIds &&
          other.state == this.state &&
          other.expiresAt == this.expiresAt);
}

class SharesCompanion extends UpdateCompanion<ShareRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> serverId;
  final Value<String> manageToken;
  final Value<String> personIds;
  final Value<String> state;
  final Value<DateTime> expiresAt;
  final Value<int> rowid;
  const SharesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.serverId = const Value.absent(),
    this.manageToken = const Value.absent(),
    this.personIds = const Value.absent(),
    this.state = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SharesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.serverId = const Value.absent(),
    required String manageToken,
    required String personIds,
    required String state,
    required DateTime expiresAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       manageToken = Value(manageToken),
       personIds = Value(personIds),
       state = Value(state),
       expiresAt = Value(expiresAt);
  static Insertable<ShareRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? serverId,
    Expression<String>? manageToken,
    Expression<String>? personIds,
    Expression<String>? state,
    Expression<int>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (serverId != null) 'server_id': serverId,
      if (manageToken != null) 'manage_token': manageToken,
      if (personIds != null) 'person_ids': personIds,
      if (state != null) 'state': state,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SharesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? serverId,
    Value<String>? manageToken,
    Value<String>? personIds,
    Value<String>? state,
    Value<DateTime>? expiresAt,
    Value<int>? rowid,
  }) {
    return SharesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      serverId: serverId ?? this.serverId,
      manageToken: manageToken ?? this.manageToken,
      personIds: personIds ?? this.personIds,
      state: state ?? this.state,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $SharesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $SharesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (serverId.present) {
      map['server_id'] = Variable<String>(serverId.value);
    }
    if (manageToken.present) {
      map['manage_token'] = Variable<String>(manageToken.value);
    }
    if (personIds.present) {
      map['person_ids'] = Variable<String>(personIds.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(
        $SharesTable.$converterexpiresAt.toSql(expiresAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SharesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('serverId: $serverId, ')
          ..write('manageToken: $manageToken, ')
          ..write('personIds: $personIds, ')
          ..write('state: $state, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SettingsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SettingsTable.$converterupdatedAt);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [createdAt, updatedAt, key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      createdAt: $SettingsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $SettingsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final DateTime createdAt;
  final DateTime updatedAt;
  final String key;
  final String value;
  const SettingRow({
    required this.createdAt,
    required this.updatedAt,
    required this.key,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['created_at'] = Variable<int>(
        $SettingsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $SettingsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      key: Value(key),
      value: Value(value),
    );
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SettingRow copyWith({
    DateTime? createdAt,
    DateTime? updatedAt,
    String? key,
    String? value,
  }) => SettingRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    key: key ?? this.key,
    value: value ?? this.value,
  );
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(createdAt, updatedAt, key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required DateTime createdAt,
    required DateTime updatedAt,
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $SettingsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $SettingsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftsTable extends Drafts with TableInfo<$DraftsTable, DraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DraftsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DraftsTable.$converterupdatedAt);
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<String> personId = GeneratedColumn<String>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES people (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _discussedMeta = const VerificationMeta(
    'discussed',
  );
  @override
  late final GeneratedColumn<String> discussed = GeneratedColumn<String>(
    'discussed',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextTopicMeta = const VerificationMeta(
    'nextTopic',
  );
  @override
  late final GeneratedColumn<String> nextTopic = GeneratedColumn<String>(
    'next_topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextDateMeta = const VerificationMeta(
    'nextDate',
  );
  @override
  late final GeneratedColumn<String> nextDate = GeneratedColumn<String>(
    'next_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextTimeMeta = const VerificationMeta(
    'nextTime',
  );
  @override
  late final GeneratedColumn<String> nextTime = GeneratedColumn<String>(
    'next_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decideLaterMeta = const VerificationMeta(
    'decideLater',
  );
  @override
  late final GeneratedColumn<bool> decideLater = GeneratedColumn<bool>(
    'decide_later',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("decide_later" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    personId,
    discussed,
    nextTopic,
    nextDate,
    nextTime,
    decideLater,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('discussed')) {
      context.handle(
        _discussedMeta,
        discussed.isAcceptableOrUnknown(data['discussed']!, _discussedMeta),
      );
    } else if (isInserting) {
      context.missing(_discussedMeta);
    }
    if (data.containsKey('next_topic')) {
      context.handle(
        _nextTopicMeta,
        nextTopic.isAcceptableOrUnknown(data['next_topic']!, _nextTopicMeta),
      );
    } else if (isInserting) {
      context.missing(_nextTopicMeta);
    }
    if (data.containsKey('next_date')) {
      context.handle(
        _nextDateMeta,
        nextDate.isAcceptableOrUnknown(data['next_date']!, _nextDateMeta),
      );
    }
    if (data.containsKey('next_time')) {
      context.handle(
        _nextTimeMeta,
        nextTime.isAcceptableOrUnknown(data['next_time']!, _nextTimeMeta),
      );
    }
    if (data.containsKey('decide_later')) {
      context.handle(
        _decideLaterMeta,
        decideLater.isAcceptableOrUnknown(
          data['decide_later']!,
          _decideLaterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_decideLaterMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personId};
  @override
  DraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRow(
      createdAt: $DraftsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $DraftsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_id'],
      )!,
      discussed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discussed'],
      )!,
      nextTopic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_topic'],
      )!,
      nextDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_date'],
      ),
      nextTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_time'],
      ),
      decideLater: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}decide_later'],
      )!,
    );
  }

  @override
  $DraftsTable createAlias(String alias) {
    return $DraftsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
}

class DraftRow extends DataClass implements Insertable<DraftRow> {
  final DateTime createdAt;
  final DateTime updatedAt;
  final String personId;
  final String discussed;
  final String nextTopic;
  final String? nextDate;
  final String? nextTime;
  final bool decideLater;
  const DraftRow({
    required this.createdAt,
    required this.updatedAt,
    required this.personId,
    required this.discussed,
    required this.nextTopic,
    this.nextDate,
    this.nextTime,
    required this.decideLater,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['created_at'] = Variable<int>(
        $DraftsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $DraftsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['person_id'] = Variable<String>(personId);
    map['discussed'] = Variable<String>(discussed);
    map['next_topic'] = Variable<String>(nextTopic);
    if (!nullToAbsent || nextDate != null) {
      map['next_date'] = Variable<String>(nextDate);
    }
    if (!nullToAbsent || nextTime != null) {
      map['next_time'] = Variable<String>(nextTime);
    }
    map['decide_later'] = Variable<bool>(decideLater);
    return map;
  }

  DraftsCompanion toCompanion(bool nullToAbsent) {
    return DraftsCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      personId: Value(personId),
      discussed: Value(discussed),
      nextTopic: Value(nextTopic),
      nextDate: nextDate == null && nullToAbsent
          ? const Value.absent()
          : Value(nextDate),
      nextTime: nextTime == null && nullToAbsent
          ? const Value.absent()
          : Value(nextTime),
      decideLater: Value(decideLater),
    );
  }

  factory DraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRow(
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      personId: serializer.fromJson<String>(json['personId']),
      discussed: serializer.fromJson<String>(json['discussed']),
      nextTopic: serializer.fromJson<String>(json['nextTopic']),
      nextDate: serializer.fromJson<String?>(json['nextDate']),
      nextTime: serializer.fromJson<String?>(json['nextTime']),
      decideLater: serializer.fromJson<bool>(json['decideLater']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'personId': serializer.toJson<String>(personId),
      'discussed': serializer.toJson<String>(discussed),
      'nextTopic': serializer.toJson<String>(nextTopic),
      'nextDate': serializer.toJson<String?>(nextDate),
      'nextTime': serializer.toJson<String?>(nextTime),
      'decideLater': serializer.toJson<bool>(decideLater),
    };
  }

  DraftRow copyWith({
    DateTime? createdAt,
    DateTime? updatedAt,
    String? personId,
    String? discussed,
    String? nextTopic,
    Value<String?> nextDate = const Value.absent(),
    Value<String?> nextTime = const Value.absent(),
    bool? decideLater,
  }) => DraftRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    personId: personId ?? this.personId,
    discussed: discussed ?? this.discussed,
    nextTopic: nextTopic ?? this.nextTopic,
    nextDate: nextDate.present ? nextDate.value : this.nextDate,
    nextTime: nextTime.present ? nextTime.value : this.nextTime,
    decideLater: decideLater ?? this.decideLater,
  );
  DraftRow copyWithCompanion(DraftsCompanion data) {
    return DraftRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      personId: data.personId.present ? data.personId.value : this.personId,
      discussed: data.discussed.present ? data.discussed.value : this.discussed,
      nextTopic: data.nextTopic.present ? data.nextTopic.value : this.nextTopic,
      nextDate: data.nextDate.present ? data.nextDate.value : this.nextDate,
      nextTime: data.nextTime.present ? data.nextTime.value : this.nextTime,
      decideLater: data.decideLater.present
          ? data.decideLater.value
          : this.decideLater,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('discussed: $discussed, ')
          ..write('nextTopic: $nextTopic, ')
          ..write('nextDate: $nextDate, ')
          ..write('nextTime: $nextTime, ')
          ..write('decideLater: $decideLater')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    personId,
    discussed,
    nextTopic,
    nextDate,
    nextTime,
    decideLater,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.personId == this.personId &&
          other.discussed == this.discussed &&
          other.nextTopic == this.nextTopic &&
          other.nextDate == this.nextDate &&
          other.nextTime == this.nextTime &&
          other.decideLater == this.decideLater);
}

class DraftsCompanion extends UpdateCompanion<DraftRow> {
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> personId;
  final Value<String> discussed;
  final Value<String> nextTopic;
  final Value<String?> nextDate;
  final Value<String?> nextTime;
  final Value<bool> decideLater;
  final Value<int> rowid;
  const DraftsCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.personId = const Value.absent(),
    this.discussed = const Value.absent(),
    this.nextTopic = const Value.absent(),
    this.nextDate = const Value.absent(),
    this.nextTime = const Value.absent(),
    this.decideLater = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftsCompanion.insert({
    required DateTime createdAt,
    required DateTime updatedAt,
    required String personId,
    required String discussed,
    required String nextTopic,
    this.nextDate = const Value.absent(),
    this.nextTime = const Value.absent(),
    required bool decideLater,
    this.rowid = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       personId = Value(personId),
       discussed = Value(discussed),
       nextTopic = Value(nextTopic),
       decideLater = Value(decideLater);
  static Insertable<DraftRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? personId,
    Expression<String>? discussed,
    Expression<String>? nextTopic,
    Expression<String>? nextDate,
    Expression<String>? nextTime,
    Expression<bool>? decideLater,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (personId != null) 'person_id': personId,
      if (discussed != null) 'discussed': discussed,
      if (nextTopic != null) 'next_topic': nextTopic,
      if (nextDate != null) 'next_date': nextDate,
      if (nextTime != null) 'next_time': nextTime,
      if (decideLater != null) 'decide_later': decideLater,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftsCompanion copyWith({
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? personId,
    Value<String>? discussed,
    Value<String>? nextTopic,
    Value<String?>? nextDate,
    Value<String?>? nextTime,
    Value<bool>? decideLater,
    Value<int>? rowid,
  }) {
    return DraftsCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      personId: personId ?? this.personId,
      discussed: discussed ?? this.discussed,
      nextTopic: nextTopic ?? this.nextTopic,
      nextDate: nextDate ?? this.nextDate,
      nextTime: nextTime ?? this.nextTime,
      decideLater: decideLater ?? this.decideLater,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $DraftsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $DraftsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (personId.present) {
      map['person_id'] = Variable<String>(personId.value);
    }
    if (discussed.present) {
      map['discussed'] = Variable<String>(discussed.value);
    }
    if (nextTopic.present) {
      map['next_topic'] = Variable<String>(nextTopic.value);
    }
    if (nextDate.present) {
      map['next_date'] = Variable<String>(nextDate.value);
    }
    if (nextTime.present) {
      map['next_time'] = Variable<String>(nextTime.value);
    }
    if (decideLater.present) {
      map['decide_later'] = Variable<bool>(decideLater.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftsCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('personId: $personId, ')
          ..write('discussed: $discussed, ')
          ..write('nextTopic: $nextTopic, ')
          ..write('nextDate: $nextDate, ')
          ..write('nextTime: $nextTime, ')
          ..write('decideLater: $decideLater, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeletedPeopleTable extends DeletedPeople
    with TableInfo<$DeletedPeopleTable, DeletedPersonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeletedPeopleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deleted_people';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeletedPersonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeletedPersonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeletedPersonRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
    );
  }

  @override
  $DeletedPeopleTable createAlias(String alias) {
    return $DeletedPeopleTable(attachedDatabase, alias);
  }
}

class DeletedPersonRow extends DataClass
    implements Insertable<DeletedPersonRow> {
  /// A random version 4 UUID, made on this phone.
  final String id;
  const DeletedPersonRow({required this.id});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    return map;
  }

  DeletedPeopleCompanion toCompanion(bool nullToAbsent) {
    return DeletedPeopleCompanion(id: Value(id));
  }

  factory DeletedPersonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeletedPersonRow(id: serializer.fromJson<String>(json['id']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<String>(id)};
  }

  DeletedPersonRow copyWith({String? id}) =>
      DeletedPersonRow(id: id ?? this.id);
  DeletedPersonRow copyWithCompanion(DeletedPeopleCompanion data) {
    return DeletedPersonRow(id: data.id.present ? data.id.value : this.id);
  }

  @override
  String toString() {
    return (StringBuffer('DeletedPersonRow(')
          ..write('id: $id')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => id.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeletedPersonRow && other.id == this.id);
}

class DeletedPeopleCompanion extends UpdateCompanion<DeletedPersonRow> {
  final Value<String> id;
  final Value<int> rowid;
  const DeletedPeopleCompanion({
    this.id = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeletedPeopleCompanion.insert({
    required String id,
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<DeletedPersonRow> custom({
    Expression<String>? id,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeletedPeopleCompanion copyWith({Value<String>? id, Value<int>? rowid}) {
    return DeletedPeopleCompanion(
      id: id ?? this.id,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeletedPeopleCompanion(')
          ..write('id: $id, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MediaTable extends Media with TableInfo<$MediaTable, MediaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MediaTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MediaTable.$converterupdatedAt);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [createdAt, updatedAt, name, bytes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  MediaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaRow(
      createdAt: $MediaTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $MediaTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
    );
  }

  @override
  $MediaTable createAlias(String alias) {
    return $MediaTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt = const UtcMillis();
  static TypeConverter<DateTime, int> $converterupdatedAt = const UtcMillis();
}

class MediaRow extends DataClass implements Insertable<MediaRow> {
  final DateTime createdAt;
  final DateTime updatedAt;

  /// A random UUID and an ending, such as `.jpg`. Never a word about anyone.
  final String name;
  final Uint8List bytes;
  const MediaRow({
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.bytes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['created_at'] = Variable<int>(
        $MediaTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $MediaTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    map['name'] = Variable<String>(name);
    map['bytes'] = Variable<Uint8List>(bytes);
    return map;
  }

  MediaCompanion toCompanion(bool nullToAbsent) {
    return MediaCompanion(
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      name: Value(name),
      bytes: Value(bytes),
    );
  }

  factory MediaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaRow(
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'name': serializer.toJson<String>(name),
      'bytes': serializer.toJson<Uint8List>(bytes),
    };
  }

  MediaRow copyWith({
    DateTime? createdAt,
    DateTime? updatedAt,
    String? name,
    Uint8List? bytes,
  }) => MediaRow(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    name: name ?? this.name,
    bytes: bytes ?? this.bytes,
  );
  MediaRow copyWithCompanion(MediaCompanion data) {
    return MediaRow(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaRow(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(createdAt, updatedAt, name, $driftBlobEquality.hash(bytes));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaRow &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          $driftBlobEquality.equals(other.bytes, this.bytes));
}

class MediaCompanion extends UpdateCompanion<MediaRow> {
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String> name;
  final Value<Uint8List> bytes;
  final Value<int> rowid;
  const MediaCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.bytes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaCompanion.insert({
    required DateTime createdAt,
    required DateTime updatedAt,
    required String name,
    required Uint8List bytes,
    this.rowid = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       bytes = Value(bytes);
  static Insertable<MediaRow> custom({
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<String>? name,
    Expression<Uint8List>? bytes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (bytes != null) 'bytes': bytes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaCompanion copyWith({
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String>? name,
    Value<Uint8List>? bytes,
    Value<int>? rowid,
  }) {
    return MediaCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      bytes: bytes ?? this.bytes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $MediaTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $MediaTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('bytes: $bytes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ResowDatabase extends GeneratedDatabase {
  _$ResowDatabase(QueryExecutor e) : super(e);
  $ResowDatabaseManager get managers => $ResowDatabaseManager(this);
  late final $PeopleTable people = $PeopleTable(this);
  late final $CoversTable covers = $CoversTable(this);
  late final $VisitsTable visits = $VisitsTable(this);
  late final $PlannedVisitsTable plannedVisits = $PlannedVisitsTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $StudiesTable studies = $StudiesTable(this);
  late final $ToolboxItemsTable toolboxItems = $ToolboxItemsTable(this);
  late final $VisitItemsTable visitItems = $VisitItemsTable(this);
  late final $VoiceNotesTable voiceNotes = $VoiceNotesTable(this);
  late final $MinistryDaysTable ministryDays = $MinistryDaysTable(this);
  late final $SharesTable shares = $SharesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $DraftsTable drafts = $DraftsTable(this);
  late final $DeletedPeopleTable deletedPeople = $DeletedPeopleTable(this);
  late final $MediaTable media = $MediaTable(this);
  late final Index visitsByPerson = Index(
    'visits_by_person',
    'CREATE INDEX visits_by_person ON visits (person_id, happened_at)',
  );
  late final Index visitsByCover = Index(
    'visits_by_cover',
    'CREATE INDEX visits_by_cover ON visits (cover_id) WHERE cover_id IS NOT NULL',
  );
  late final Index plansByPerson = Index(
    'plans_by_person',
    'CREATE INDEX plans_by_person ON planned_visits (person_id, state, local_date, local_time)',
  );
  late final Index plansOpenByDay = Index(
    'plans_open_by_day',
    'CREATE INDEX plans_open_by_day ON planned_visits (local_date, local_time) WHERE state = \'planned\'',
  );
  late final Index remindersByPlan = Index(
    'reminders_by_plan',
    'CREATE INDEX reminders_by_plan ON reminders (planned_visit_id)',
  );
  late final Index studiesByPerson = Index(
    'studies_by_person',
    'CREATE INDEX studies_by_person ON studies (person_id)',
  );
  late final Index visitItemsByVisit = Index(
    'visit_items_by_visit',
    'CREATE INDEX visit_items_by_visit ON visit_items (visit_id)',
  );
  late final Index visitItemsByItem = Index(
    'visit_items_by_item',
    'CREATE INDEX visit_items_by_item ON visit_items (toolbox_item_id)',
  );
  late final Index voiceNotesByVisit = Index(
    'voice_notes_by_visit',
    'CREATE INDEX voice_notes_by_visit ON voice_notes (visit_id)',
  );
  late final Index ministryDaysByDay = Index(
    'ministry_days_by_day',
    'CREATE INDEX ministry_days_by_day ON ministry_days (local_date)',
  );
  late final Index coversByPerson = Index(
    'covers_by_person',
    'CREATE INDEX covers_by_person ON covers (person_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    people,
    covers,
    visits,
    plannedVisits,
    reminders,
    studies,
    toolboxItems,
    visitItems,
    voiceNotes,
    ministryDays,
    shares,
    settings,
    drafts,
    deletedPeople,
    media,
    visitsByPerson,
    visitsByCover,
    plansByPerson,
    plansOpenByDay,
    remindersByPlan,
    studiesByPerson,
    visitItemsByVisit,
    visitItemsByItem,
    voiceNotesByVisit,
    ministryDaysByDay,
    coversByPerson,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'people',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('covers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'people',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('visits', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'covers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('visits', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'people',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('planned_visits', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'planned_visits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reminders', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'people',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('studies', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'visits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('visit_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'visits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('voice_notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'people',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('drafts', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PeopleTableCreateCompanionBuilder = PeopleCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String name,
  Value<Gender?> gender,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> address,
  Value<String?> locationNotes,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<AvatarKind?> avatarKind,
  Value<String?> avatarValue,
  Value<String?> firstVisitOn,
  Value<int?> bestDay,
  Value<String?> bestTime,
  required Stage stage,
  required PersonStatus status,
  Value<int> rowid,
});
typedef $$PeopleTableUpdateCompanionBuilder = PeopleCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> name,
  Value<Gender?> gender,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> address,
  Value<String?> locationNotes,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<AvatarKind?> avatarKind,
  Value<String?> avatarValue,
  Value<String?> firstVisitOn,
  Value<int?> bestDay,
  Value<String?> bestTime,
  Value<Stage> stage,
  Value<PersonStatus> status,
  Value<int> rowid,
});

final class $$PeopleTableReferences
    extends BaseReferences<_$ResowDatabase, $PeopleTable, PersonRow> {
  $$PeopleTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CoversTable, List<CoverRow>> _coversRefsTable(
    _$ResowDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.covers,
    aliasName: 'people__id__covers__person_id',
  );

  $$CoversTableProcessedTableManager get coversRefs {
    final manager = $$CoversTableTableManager(
      $_db,
      $_db.covers,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_coversRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VisitsTable, List<VisitRow>> _visitsRefsTable(
    _$ResowDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.visits,
    aliasName: 'people__id__visits__person_id',
  );

  $$VisitsTableProcessedTableManager get visitsRefs {
    final manager = $$VisitsTableTableManager(
      $_db,
      $_db.visits,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_visitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlannedVisitsTable, List<PlanRow>>
  _plannedVisitsRefsTable(_$ResowDatabase db) => MultiTypedResultKey.fromTable(
    db.plannedVisits,
    aliasName: 'people__id__planned_visits__person_id',
  );

  $$PlannedVisitsTableProcessedTableManager get plannedVisitsRefs {
    final manager = $$PlannedVisitsTableTableManager(
      $_db,
      $_db.plannedVisits,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_plannedVisitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StudiesTable, List<StudyRow>> _studiesRefsTable(
    _$ResowDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.studies,
    aliasName: 'people__id__studies__person_id',
  );

  $$StudiesTableProcessedTableManager get studiesRefs {
    final manager = $$StudiesTableTableManager(
      $_db,
      $_db.studies,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_studiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DraftsTable, List<DraftRow>> _draftsRefsTable(
    _$ResowDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.drafts,
    aliasName: 'people__id__drafts__person_id',
  );

  $$DraftsTableProcessedTableManager get draftsRefs {
    final manager = $$DraftsTableTableManager(
      $_db,
      $_db.drafts,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_draftsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PeopleTableFilterComposer
    extends Composer<_$ResowDatabase, $PeopleTable> {
  $$PeopleTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Gender?, Gender, String> get gender =>
      $composableBuilder(
        column: $table.gender,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationNotes => $composableBuilder(
    column: $table.locationNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AvatarKind?, AvatarKind, String>
  get avatarKind => $composableBuilder(
    column: $table.avatarKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get avatarValue => $composableBuilder(
    column: $table.avatarValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstVisitOn => $composableBuilder(
    column: $table.firstVisitOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestDay => $composableBuilder(
    column: $table.bestDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bestTime => $composableBuilder(
    column: $table.bestTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Stage, Stage, String> get stage =>
      $composableBuilder(
        column: $table.stage,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<PersonStatus, PersonStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> coversRefs(
    Expression<bool> Function($$CoversTableFilterComposer f) f,
  ) {
    final $$CoversTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.covers,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoversTableFilterComposer(
            $db: $db,
            $table: $db.covers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> visitsRefs(
    Expression<bool> Function($$VisitsTableFilterComposer f) f,
  ) {
    final $$VisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableFilterComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> plannedVisitsRefs(
    Expression<bool> Function($$PlannedVisitsTableFilterComposer f) f,
  ) {
    final $$PlannedVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plannedVisits,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannedVisitsTableFilterComposer(
            $db: $db,
            $table: $db.plannedVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> studiesRefs(
    Expression<bool> Function($$StudiesTableFilterComposer f) f,
  ) {
    final $$StudiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studies,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudiesTableFilterComposer(
            $db: $db,
            $table: $db.studies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> draftsRefs(
    Expression<bool> Function($$DraftsTableFilterComposer f) f,
  ) {
    final $$DraftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.drafts,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftsTableFilterComposer(
            $db: $db,
            $table: $db.drafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PeopleTableOrderingComposer
    extends Composer<_$ResowDatabase, $PeopleTable> {
  $$PeopleTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationNotes => $composableBuilder(
    column: $table.locationNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarKind => $composableBuilder(
    column: $table.avatarKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarValue => $composableBuilder(
    column: $table.avatarValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstVisitOn => $composableBuilder(
    column: $table.firstVisitOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestDay => $composableBuilder(
    column: $table.bestDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bestTime => $composableBuilder(
    column: $table.bestTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeopleTableAnnotationComposer
    extends Composer<_$ResowDatabase, $PeopleTable> {
  $$PeopleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Gender?, String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get locationNotes => $composableBuilder(
    column: $table.locationNotes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AvatarKind?, String> get avatarKind =>
      $composableBuilder(
        column: $table.avatarKind,
        builder: (column) => column,
      );

  GeneratedColumn<String> get avatarValue => $composableBuilder(
    column: $table.avatarValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstVisitOn => $composableBuilder(
    column: $table.firstVisitOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bestDay =>
      $composableBuilder(column: $table.bestDay, builder: (column) => column);

  GeneratedColumn<String> get bestTime =>
      $composableBuilder(column: $table.bestTime, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Stage, String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PersonStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  Expression<T> coversRefs<T extends Object>(
    Expression<T> Function($$CoversTableAnnotationComposer a) f,
  ) {
    final $$CoversTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.covers,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoversTableAnnotationComposer(
            $db: $db,
            $table: $db.covers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> visitsRefs<T extends Object>(
    Expression<T> Function($$VisitsTableAnnotationComposer a) f,
  ) {
    final $$VisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> plannedVisitsRefs<T extends Object>(
    Expression<T> Function($$PlannedVisitsTableAnnotationComposer a) f,
  ) {
    final $$PlannedVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plannedVisits,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannedVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.plannedVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> studiesRefs<T extends Object>(
    Expression<T> Function($$StudiesTableAnnotationComposer a) f,
  ) {
    final $$StudiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.studies,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StudiesTableAnnotationComposer(
            $db: $db,
            $table: $db.studies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> draftsRefs<T extends Object>(
    Expression<T> Function($$DraftsTableAnnotationComposer a) f,
  ) {
    final $$DraftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.drafts,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DraftsTableAnnotationComposer(
            $db: $db,
            $table: $db.drafts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PeopleTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $PeopleTable,
          PersonRow,
          $$PeopleTableFilterComposer,
          $$PeopleTableOrderingComposer,
          $$PeopleTableAnnotationComposer,
          $$PeopleTableCreateCompanionBuilder,
          $$PeopleTableUpdateCompanionBuilder,
          (PersonRow, $$PeopleTableReferences),
          PersonRow,
          PrefetchHooks Function({
            bool coversRefs,
            bool visitsRefs,
            bool plannedVisitsRefs,
            bool studiesRefs,
            bool draftsRefs,
          })
        > {
  $$PeopleTableTableManager(_$ResowDatabase db, $PeopleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeopleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeopleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeopleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Gender?> gender = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> locationNotes = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<AvatarKind?> avatarKind = const Value.absent(),
                Value<String?> avatarValue = const Value.absent(),
                Value<String?> firstVisitOn = const Value.absent(),
                Value<int?> bestDay = const Value.absent(),
                Value<String?> bestTime = const Value.absent(),
                Value<Stage> stage = const Value.absent(),
                Value<PersonStatus> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                gender: gender,
                phone: phone,
                email: email,
                address: address,
                locationNotes: locationNotes,
                latitude: latitude,
                longitude: longitude,
                avatarKind: avatarKind,
                avatarValue: avatarValue,
                firstVisitOn: firstVisitOn,
                bestDay: bestDay,
                bestTime: bestTime,
                stage: stage,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String name,
                Value<Gender?> gender = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> locationNotes = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<AvatarKind?> avatarKind = const Value.absent(),
                Value<String?> avatarValue = const Value.absent(),
                Value<String?> firstVisitOn = const Value.absent(),
                Value<int?> bestDay = const Value.absent(),
                Value<String?> bestTime = const Value.absent(),
                required Stage stage,
                required PersonStatus status,
                Value<int> rowid = const Value.absent(),
              }) => PeopleCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                gender: gender,
                phone: phone,
                email: email,
                address: address,
                locationNotes: locationNotes,
                latitude: latitude,
                longitude: longitude,
                avatarKind: avatarKind,
                avatarValue: avatarValue,
                firstVisitOn: firstVisitOn,
                bestDay: bestDay,
                bestTime: bestTime,
                stage: stage,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeopleTable, PersonRow>(table),
                  $$PeopleTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                coversRefs = false,
                visitsRefs = false,
                plannedVisitsRefs = false,
                studiesRefs = false,
                draftsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (coversRefs) db.covers,
                    if (visitsRefs) db.visits,
                    if (plannedVisitsRefs) db.plannedVisits,
                    if (studiesRefs) db.studies,
                    if (draftsRefs) db.drafts,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (coversRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonRow,
                          $PeopleTable,
                          CoverRow,
                          $CoversTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._coversRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(db, table, p0).coversRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (visitsRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonRow,
                          $PeopleTable,
                          VisitRow,
                          $VisitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._visitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(db, table, p0).visitsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (plannedVisitsRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonRow,
                          $PeopleTable,
                          PlanRow,
                          $PlannedVisitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._plannedVisitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).plannedVisitsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (studiesRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonRow,
                          $PeopleTable,
                          StudyRow,
                          $StudiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._studiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).studiesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                      if (draftsRefs)
                        await $_getPrefetchedDataByColumns<
                          PersonRow,
                          $PeopleTable,
                          DraftRow,
                          $DraftsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeopleTableReferences
                              ._draftsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeopleTableReferences(db, table, p0).draftsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'person_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PeopleTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $PeopleTable,
      PersonRow,
      $$PeopleTableFilterComposer,
      $$PeopleTableOrderingComposer,
      $$PeopleTableAnnotationComposer,
      $$PeopleTableCreateCompanionBuilder,
      $$PeopleTableUpdateCompanionBuilder,
      (PersonRow, $$PeopleTableReferences),
      PersonRow,
      PrefetchHooks Function({
        bool coversRefs,
        bool visitsRefs,
        bool plannedVisitsRefs,
        bool studiesRefs,
        bool draftsRefs,
      })
    >;
typedef $$CoversTableCreateCompanionBuilder = CoversCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String personId,
  required CoverRole role,
  Value<String?> friendName,
  Value<CoverEndRule?> endRule,
  Value<int?> endValue,
  required CoverState state,
  Value<String?> clearOn,
  Value<int> rowid,
});
typedef $$CoversTableUpdateCompanionBuilder = CoversCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> personId,
  Value<CoverRole> role,
  Value<String?> friendName,
  Value<CoverEndRule?> endRule,
  Value<int?> endValue,
  Value<CoverState> state,
  Value<String?> clearOn,
  Value<int> rowid,
});

final class $$CoversTableReferences
    extends BaseReferences<_$ResowDatabase, $CoversTable, CoverRow> {
  $$CoversTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PeopleTable _personIdTable(_$ResowDatabase db) =>
      db.people.createAlias('covers__person_id__people__id');

  $$PeopleTableProcessedTableManager get personId {
    final $_column = $_itemColumn<String>('person_id')!;

    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$VisitsTable, List<VisitRow>> _visitsRefsTable(
    _$ResowDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.visits,
    aliasName: 'covers__id__visits__cover_id',
  );

  $$VisitsTableProcessedTableManager get visitsRefs {
    final manager = $$VisitsTableTableManager(
      $_db,
      $_db.visits,
    ).filter((f) => f.coverId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_visitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CoversTableFilterComposer
    extends Composer<_$ResowDatabase, $CoversTable> {
  $$CoversTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<CoverRole, CoverRole, String> get role =>
      $composableBuilder(
        column: $table.role,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get friendName => $composableBuilder(
    column: $table.friendName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CoverEndRule?, CoverEndRule, String>
  get endRule => $composableBuilder(
    column: $table.endRule,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get endValue => $composableBuilder(
    column: $table.endValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CoverState, CoverState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get clearOn => $composableBuilder(
    column: $table.clearOn,
    builder: (column) => ColumnFilters(column),
  );

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> visitsRefs(
    Expression<bool> Function($$VisitsTableFilterComposer f) f,
  ) {
    final $$VisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.coverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableFilterComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CoversTableOrderingComposer
    extends Composer<_$ResowDatabase, $CoversTable> {
  $$CoversTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get friendName => $composableBuilder(
    column: $table.friendName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endRule => $composableBuilder(
    column: $table.endRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endValue => $composableBuilder(
    column: $table.endValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clearOn => $composableBuilder(
    column: $table.clearOn,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CoversTableAnnotationComposer
    extends Composer<_$ResowDatabase, $CoversTable> {
  $$CoversTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CoverRole, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get friendName => $composableBuilder(
    column: $table.friendName,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<CoverEndRule?, String> get endRule =>
      $composableBuilder(column: $table.endRule, builder: (column) => column);

  GeneratedColumn<int> get endValue =>
      $composableBuilder(column: $table.endValue, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CoverState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get clearOn =>
      $composableBuilder(column: $table.clearOn, builder: (column) => column);

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> visitsRefs<T extends Object>(
    Expression<T> Function($$VisitsTableAnnotationComposer a) f,
  ) {
    final $$VisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.coverId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CoversTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $CoversTable,
          CoverRow,
          $$CoversTableFilterComposer,
          $$CoversTableOrderingComposer,
          $$CoversTableAnnotationComposer,
          $$CoversTableCreateCompanionBuilder,
          $$CoversTableUpdateCompanionBuilder,
          (CoverRow, $$CoversTableReferences),
          CoverRow,
          PrefetchHooks Function({bool personId, bool visitsRefs})
        > {
  $$CoversTableTableManager(_$ResowDatabase db, $CoversTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoversTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoversTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CoversTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<CoverRole> role = const Value.absent(),
                Value<String?> friendName = const Value.absent(),
                Value<CoverEndRule?> endRule = const Value.absent(),
                Value<int?> endValue = const Value.absent(),
                Value<CoverState> state = const Value.absent(),
                Value<String?> clearOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoversCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                role: role,
                friendName: friendName,
                endRule: endRule,
                endValue: endValue,
                state: state,
                clearOn: clearOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String personId,
                required CoverRole role,
                Value<String?> friendName = const Value.absent(),
                Value<CoverEndRule?> endRule = const Value.absent(),
                Value<int?> endValue = const Value.absent(),
                required CoverState state,
                Value<String?> clearOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoversCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                role: role,
                friendName: friendName,
                endRule: endRule,
                endValue: endValue,
                state: state,
                clearOn: clearOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CoversTable, CoverRow>(table),
                  $$CoversTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false, visitsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (visitsRefs) db.visits],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personId,
                        referencedTable: $$CoversTableReferences._personIdTable(
                          db,
                        ),
                        referencedColumn: $$CoversTableReferences
                            ._personIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (visitsRefs)
                    await $_getPrefetchedDataByColumns<
                      CoverRow,
                      $CoversTable,
                      VisitRow,
                      $VisitsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CoversTableReferences._visitsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$CoversTableReferences(db, table, p0).visitsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'cover_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CoversTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $CoversTable,
      CoverRow,
      $$CoversTableFilterComposer,
      $$CoversTableOrderingComposer,
      $$CoversTableAnnotationComposer,
      $$CoversTableCreateCompanionBuilder,
      $$CoversTableUpdateCompanionBuilder,
      (CoverRow, $$CoversTableReferences),
      CoverRow,
      PrefetchHooks Function({bool personId, bool visitsRefs})
    >;
typedef $$VisitsTableCreateCompanionBuilder = VisitsCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String personId,
  required DateTime happenedAt,
  required String timeZone,
  required VisitOutcome outcome,
  Value<String?> discussed,
  Value<String?> nextTopic,
  Value<String?> authorName,
  Value<String?> coverId,
  Value<int> rowid,
});
typedef $$VisitsTableUpdateCompanionBuilder = VisitsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> personId,
  Value<DateTime> happenedAt,
  Value<String> timeZone,
  Value<VisitOutcome> outcome,
  Value<String?> discussed,
  Value<String?> nextTopic,
  Value<String?> authorName,
  Value<String?> coverId,
  Value<int> rowid,
});

final class $$VisitsTableReferences
    extends BaseReferences<_$ResowDatabase, $VisitsTable, VisitRow> {
  $$VisitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PeopleTable _personIdTable(_$ResowDatabase db) =>
      db.people.createAlias('visits__person_id__people__id');

  $$PeopleTableProcessedTableManager get personId {
    final $_column = $_itemColumn<String>('person_id')!;

    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CoversTable _coverIdTable(_$ResowDatabase db) =>
      db.covers.createAlias('visits__cover_id__covers__id');

  $$CoversTableProcessedTableManager? get coverId {
    final $_column = $_itemColumn<String>('cover_id');
    if ($_column == null) return null;
    final manager = $$CoversTableTableManager(
      $_db,
      $_db.covers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_coverIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$VisitItemsTable, List<VisitItemRow>>
  _visitItemsRefsTable(_$ResowDatabase db) => MultiTypedResultKey.fromTable(
    db.visitItems,
    aliasName: 'visits__id__visit_items__visit_id',
  );

  $$VisitItemsTableProcessedTableManager get visitItemsRefs {
    final manager = $$VisitItemsTableTableManager(
      $_db,
      $_db.visitItems,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_visitItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VoiceNotesTable, List<VoiceNoteRow>>
  _voiceNotesRefsTable(_$ResowDatabase db) => MultiTypedResultKey.fromTable(
    db.voiceNotes,
    aliasName: 'visits__id__voice_notes__visit_id',
  );

  $$VoiceNotesTableProcessedTableManager get voiceNotesRefs {
    final manager = $$VoiceNotesTableTableManager(
      $_db,
      $_db.voiceNotes,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_voiceNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VisitsTableFilterComposer
    extends Composer<_$ResowDatabase, $VisitsTable> {
  $$VisitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get happenedAt =>
      $composableBuilder(
        column: $table.happenedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<VisitOutcome, VisitOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get discussed => $composableBuilder(
    column: $table.discussed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextTopic => $composableBuilder(
    column: $table.nextTopic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CoversTableFilterComposer get coverId {
    final $$CoversTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.coverId,
      referencedTable: $db.covers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoversTableFilterComposer(
            $db: $db,
            $table: $db.covers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> visitItemsRefs(
    Expression<bool> Function($$VisitItemsTableFilterComposer f) f,
  ) {
    final $$VisitItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.visitItems,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitItemsTableFilterComposer(
            $db: $db,
            $table: $db.visitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> voiceNotesRefs(
    Expression<bool> Function($$VoiceNotesTableFilterComposer f) f,
  ) {
    final $$VoiceNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.voiceNotes,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VoiceNotesTableFilterComposer(
            $db: $db,
            $table: $db.voiceNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VisitsTableOrderingComposer
    extends Composer<_$ResowDatabase, $VisitsTable> {
  $$VisitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get happenedAt => $composableBuilder(
    column: $table.happenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discussed => $composableBuilder(
    column: $table.discussed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextTopic => $composableBuilder(
    column: $table.nextTopic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CoversTableOrderingComposer get coverId {
    final $$CoversTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.coverId,
      referencedTable: $db.covers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoversTableOrderingComposer(
            $db: $db,
            $table: $db.covers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VisitsTableAnnotationComposer
    extends Composer<_$ResowDatabase, $VisitsTable> {
  $$VisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get happenedAt =>
      $composableBuilder(
        column: $table.happenedAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumnWithTypeConverter<VisitOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get discussed =>
      $composableBuilder(column: $table.discussed, builder: (column) => column);

  GeneratedColumn<String> get nextTopic =>
      $composableBuilder(column: $table.nextTopic, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CoversTableAnnotationComposer get coverId {
    final $$CoversTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.coverId,
      referencedTable: $db.covers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CoversTableAnnotationComposer(
            $db: $db,
            $table: $db.covers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> visitItemsRefs<T extends Object>(
    Expression<T> Function($$VisitItemsTableAnnotationComposer a) f,
  ) {
    final $$VisitItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.visitItems,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.visitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> voiceNotesRefs<T extends Object>(
    Expression<T> Function($$VoiceNotesTableAnnotationComposer a) f,
  ) {
    final $$VoiceNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.voiceNotes,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VoiceNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.voiceNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VisitsTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $VisitsTable,
          VisitRow,
          $$VisitsTableFilterComposer,
          $$VisitsTableOrderingComposer,
          $$VisitsTableAnnotationComposer,
          $$VisitsTableCreateCompanionBuilder,
          $$VisitsTableUpdateCompanionBuilder,
          (VisitRow, $$VisitsTableReferences),
          VisitRow,
          PrefetchHooks Function({
            bool personId,
            bool coverId,
            bool visitItemsRefs,
            bool voiceNotesRefs,
          })
        > {
  $$VisitsTableTableManager(_$ResowDatabase db, $VisitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<DateTime> happenedAt = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<VisitOutcome> outcome = const Value.absent(),
                Value<String?> discussed = const Value.absent(),
                Value<String?> nextTopic = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String?> coverId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                happenedAt: happenedAt,
                timeZone: timeZone,
                outcome: outcome,
                discussed: discussed,
                nextTopic: nextTopic,
                authorName: authorName,
                coverId: coverId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String personId,
                required DateTime happenedAt,
                required String timeZone,
                required VisitOutcome outcome,
                Value<String?> discussed = const Value.absent(),
                Value<String?> nextTopic = const Value.absent(),
                Value<String?> authorName = const Value.absent(),
                Value<String?> coverId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                happenedAt: happenedAt,
                timeZone: timeZone,
                outcome: outcome,
                discussed: discussed,
                nextTopic: nextTopic,
                authorName: authorName,
                coverId: coverId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VisitsTable, VisitRow>(table),
                  $$VisitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                personId = false,
                coverId = false,
                visitItemsRefs = false,
                voiceNotesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (visitItemsRefs) db.visitItems,
                    if (voiceNotesRefs) db.voiceNotes,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (personId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.personId,
                            referencedTable: $$VisitsTableReferences
                                ._personIdTable(db),
                            referencedColumn: $$VisitsTableReferences
                                ._personIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (coverId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.coverId,
                            referencedTable: $$VisitsTableReferences
                                ._coverIdTable(db),
                            referencedColumn: $$VisitsTableReferences
                                ._coverIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (visitItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          VisitRow,
                          $VisitsTable,
                          VisitItemRow,
                          $VisitItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VisitsTableReferences
                              ._visitItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).visitItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                      if (voiceNotesRefs)
                        await $_getPrefetchedDataByColumns<
                          VisitRow,
                          $VisitsTable,
                          VoiceNoteRow,
                          $VoiceNotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VisitsTableReferences
                              ._voiceNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).voiceNotesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $VisitsTable,
      VisitRow,
      $$VisitsTableFilterComposer,
      $$VisitsTableOrderingComposer,
      $$VisitsTableAnnotationComposer,
      $$VisitsTableCreateCompanionBuilder,
      $$VisitsTableUpdateCompanionBuilder,
      (VisitRow, $$VisitsTableReferences),
      VisitRow,
      PrefetchHooks Function({
        bool personId,
        bool coverId,
        bool visitItemsRefs,
        bool voiceNotesRefs,
      })
    >;
typedef $$PlannedVisitsTableCreateCompanionBuilder =
    PlannedVisitsCompanion Function({
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required String personId,
      required String localDate,
      required String localTime,
      required String timeZone,
      required PlanState state,
      Value<int?> nudgeMinutes,
      Value<int> rowid,
    });
typedef $$PlannedVisitsTableUpdateCompanionBuilder =
    PlannedVisitsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> personId,
      Value<String> localDate,
      Value<String> localTime,
      Value<String> timeZone,
      Value<PlanState> state,
      Value<int?> nudgeMinutes,
      Value<int> rowid,
    });

final class $$PlannedVisitsTableReferences
    extends BaseReferences<_$ResowDatabase, $PlannedVisitsTable, PlanRow> {
  $$PlannedVisitsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PeopleTable _personIdTable(_$ResowDatabase db) =>
      db.people.createAlias('planned_visits__person_id__people__id');

  $$PeopleTableProcessedTableManager get personId {
    final $_column = $_itemColumn<String>('person_id')!;

    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RemindersTable, List<ReminderRow>>
  _remindersRefsTable(_$ResowDatabase db) => MultiTypedResultKey.fromTable(
    db.reminders,
    aliasName: 'planned_visits__id__reminders__planned_visit_id',
  );

  $$RemindersTableProcessedTableManager get remindersRefs {
    final manager = $$RemindersTableTableManager(
      $_db,
      $_db.reminders,
    ).filter((f) => f.plannedVisitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_remindersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlannedVisitsTableFilterComposer
    extends Composer<_$ResowDatabase, $PlannedVisitsTable> {
  $$PlannedVisitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localTime => $composableBuilder(
    column: $table.localTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PlanState, PlanState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get nudgeMinutes => $composableBuilder(
    column: $table.nudgeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> remindersRefs(
    Expression<bool> Function($$RemindersTableFilterComposer f) f,
  ) {
    final $$RemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.plannedVisitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableFilterComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlannedVisitsTableOrderingComposer
    extends Composer<_$ResowDatabase, $PlannedVisitsTable> {
  $$PlannedVisitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localTime => $composableBuilder(
    column: $table.localTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nudgeMinutes => $composableBuilder(
    column: $table.nudgeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlannedVisitsTableAnnotationComposer
    extends Composer<_$ResowDatabase, $PlannedVisitsTable> {
  $$PlannedVisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get localTime =>
      $composableBuilder(column: $table.localTime, builder: (column) => column);

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlanState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get nudgeMinutes => $composableBuilder(
    column: $table.nudgeMinutes,
    builder: (column) => column,
  );

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> remindersRefs<T extends Object>(
    Expression<T> Function($$RemindersTableAnnotationComposer a) f,
  ) {
    final $$RemindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reminders,
      getReferencedColumn: (t) => t.plannedVisitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RemindersTableAnnotationComposer(
            $db: $db,
            $table: $db.reminders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlannedVisitsTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $PlannedVisitsTable,
          PlanRow,
          $$PlannedVisitsTableFilterComposer,
          $$PlannedVisitsTableOrderingComposer,
          $$PlannedVisitsTableAnnotationComposer,
          $$PlannedVisitsTableCreateCompanionBuilder,
          $$PlannedVisitsTableUpdateCompanionBuilder,
          (PlanRow, $$PlannedVisitsTableReferences),
          PlanRow,
          PrefetchHooks Function({bool personId, bool remindersRefs})
        > {
  $$PlannedVisitsTableTableManager(
    _$ResowDatabase db,
    $PlannedVisitsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannedVisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannedVisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannedVisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> localTime = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<PlanState> state = const Value.absent(),
                Value<int?> nudgeMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannedVisitsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                localDate: localDate,
                localTime: localTime,
                timeZone: timeZone,
                state: state,
                nudgeMinutes: nudgeMinutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String personId,
                required String localDate,
                required String localTime,
                required String timeZone,
                required PlanState state,
                Value<int?> nudgeMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlannedVisitsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                localDate: localDate,
                localTime: localTime,
                timeZone: timeZone,
                state: state,
                nudgeMinutes: nudgeMinutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannedVisitsTable, PlanRow>(table),
                  $$PlannedVisitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false, remindersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (remindersRefs) db.reminders],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personId,
                        referencedTable: $$PlannedVisitsTableReferences
                            ._personIdTable(db),
                        referencedColumn: $$PlannedVisitsTableReferences
                            ._personIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (remindersRefs)
                    await $_getPrefetchedDataByColumns<
                      PlanRow,
                      $PlannedVisitsTable,
                      ReminderRow,
                      $RemindersTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlannedVisitsTableReferences
                          ._remindersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PlannedVisitsTableReferences(
                            db,
                            table,
                            p0,
                          ).remindersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'planned_visit_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlannedVisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $PlannedVisitsTable,
      PlanRow,
      $$PlannedVisitsTableFilterComposer,
      $$PlannedVisitsTableOrderingComposer,
      $$PlannedVisitsTableAnnotationComposer,
      $$PlannedVisitsTableCreateCompanionBuilder,
      $$PlannedVisitsTableUpdateCompanionBuilder,
      (PlanRow, $$PlannedVisitsTableReferences),
      PlanRow,
      PrefetchHooks Function({bool personId, bool remindersRefs})
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String plannedVisitId,
  required int offsetMinutes,
  Value<int?> platformId,
  Value<int> rowid,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> plannedVisitId,
  Value<int> offsetMinutes,
  Value<int?> platformId,
  Value<int> rowid,
});

final class $$RemindersTableReferences
    extends BaseReferences<_$ResowDatabase, $RemindersTable, ReminderRow> {
  $$RemindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlannedVisitsTable _plannedVisitIdTable(_$ResowDatabase db) => db
      .plannedVisits
      .createAlias('reminders__planned_visit_id__planned_visits__id');

  $$PlannedVisitsTableProcessedTableManager get plannedVisitId {
    final $_column = $_itemColumn<String>('planned_visit_id')!;

    final manager = $$PlannedVisitsTableTableManager(
      $_db,
      $_db.plannedVisits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_plannedVisitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RemindersTableFilterComposer
    extends Composer<_$ResowDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get offsetMinutes => $composableBuilder(
    column: $table.offsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => ColumnFilters(column),
  );

  $$PlannedVisitsTableFilterComposer get plannedVisitId {
    final $$PlannedVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plannedVisitId,
      referencedTable: $db.plannedVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannedVisitsTableFilterComposer(
            $db: $db,
            $table: $db.plannedVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableOrderingComposer
    extends Composer<_$ResowDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetMinutes => $composableBuilder(
    column: $table.offsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlannedVisitsTableOrderingComposer get plannedVisitId {
    final $$PlannedVisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plannedVisitId,
      referencedTable: $db.plannedVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannedVisitsTableOrderingComposer(
            $db: $db,
            $table: $db.plannedVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$ResowDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get offsetMinutes => $composableBuilder(
    column: $table.offsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => column,
  );

  $$PlannedVisitsTableAnnotationComposer get plannedVisitId {
    final $$PlannedVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plannedVisitId,
      referencedTable: $db.plannedVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlannedVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.plannedVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $RemindersTable,
          ReminderRow,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (ReminderRow, $$RemindersTableReferences),
          ReminderRow,
          PrefetchHooks Function({bool plannedVisitId})
        > {
  $$RemindersTableTableManager(_$ResowDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> plannedVisitId = const Value.absent(),
                Value<int> offsetMinutes = const Value.absent(),
                Value<int?> platformId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                plannedVisitId: plannedVisitId,
                offsetMinutes: offsetMinutes,
                platformId: platformId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String plannedVisitId,
                required int offsetMinutes,
                Value<int?> platformId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                plannedVisitId: plannedVisitId,
                offsetMinutes: offsetMinutes,
                platformId: platformId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, ReminderRow>(table),
                  $$RemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({plannedVisitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (plannedVisitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.plannedVisitId,
                        referencedTable: $$RemindersTableReferences
                            ._plannedVisitIdTable(db),
                        referencedColumn: $$RemindersTableReferences
                            ._plannedVisitIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $RemindersTable,
      ReminderRow,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (ReminderRow, $$RemindersTableReferences),
      ReminderRow,
      PrefetchHooks Function({bool plannedVisitId})
    >;
typedef $$StudiesTableCreateCompanionBuilder = StudiesCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String personId,
  Value<String?> publication,
  Value<String?> lesson,
  Value<String?> progressNote,
  Value<int> rowid,
});
typedef $$StudiesTableUpdateCompanionBuilder = StudiesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> personId,
  Value<String?> publication,
  Value<String?> lesson,
  Value<String?> progressNote,
  Value<int> rowid,
});

final class $$StudiesTableReferences
    extends BaseReferences<_$ResowDatabase, $StudiesTable, StudyRow> {
  $$StudiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PeopleTable _personIdTable(_$ResowDatabase db) =>
      db.people.createAlias('studies__person_id__people__id');

  $$PeopleTableProcessedTableManager get personId {
    final $_column = $_itemColumn<String>('person_id')!;

    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StudiesTableFilterComposer
    extends Composer<_$ResowDatabase, $StudiesTable> {
  $$StudiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lesson => $composableBuilder(
    column: $table.lesson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get progressNote => $composableBuilder(
    column: $table.progressNote,
    builder: (column) => ColumnFilters(column),
  );

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudiesTableOrderingComposer
    extends Composer<_$ResowDatabase, $StudiesTable> {
  $$StudiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lesson => $composableBuilder(
    column: $table.lesson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get progressNote => $composableBuilder(
    column: $table.progressNote,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudiesTableAnnotationComposer
    extends Composer<_$ResowDatabase, $StudiesTable> {
  $$StudiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get publication => $composableBuilder(
    column: $table.publication,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lesson =>
      $composableBuilder(column: $table.lesson, builder: (column) => column);

  GeneratedColumn<String> get progressNote => $composableBuilder(
    column: $table.progressNote,
    builder: (column) => column,
  );

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StudiesTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $StudiesTable,
          StudyRow,
          $$StudiesTableFilterComposer,
          $$StudiesTableOrderingComposer,
          $$StudiesTableAnnotationComposer,
          $$StudiesTableCreateCompanionBuilder,
          $$StudiesTableUpdateCompanionBuilder,
          (StudyRow, $$StudiesTableReferences),
          StudyRow,
          PrefetchHooks Function({bool personId})
        > {
  $$StudiesTableTableManager(_$ResowDatabase db, $StudiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String?> publication = const Value.absent(),
                Value<String?> lesson = const Value.absent(),
                Value<String?> progressNote = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudiesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                publication: publication,
                lesson: lesson,
                progressNote: progressNote,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String personId,
                Value<String?> publication = const Value.absent(),
                Value<String?> lesson = const Value.absent(),
                Value<String?> progressNote = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StudiesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                publication: publication,
                lesson: lesson,
                progressNote: progressNote,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudiesTable, StudyRow>(table),
                  $$StudiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personId,
                        referencedTable: $$StudiesTableReferences
                            ._personIdTable(db),
                        referencedColumn: $$StudiesTableReferences
                            ._personIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StudiesTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $StudiesTable,
      StudyRow,
      $$StudiesTableFilterComposer,
      $$StudiesTableOrderingComposer,
      $$StudiesTableAnnotationComposer,
      $$StudiesTableCreateCompanionBuilder,
      $$StudiesTableUpdateCompanionBuilder,
      (StudyRow, $$StudiesTableReferences),
      StudyRow,
      PrefetchHooks Function({bool personId})
    >;
typedef $$ToolboxItemsTableCreateCompanionBuilder =
    ToolboxItemsCompanion Function({
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required String title,
      Value<String?> link,
      Value<DateTime?> lastUsedAt,
      Value<int> rowid,
    });
typedef $$ToolboxItemsTableUpdateCompanionBuilder =
    ToolboxItemsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> title,
      Value<String?> link,
      Value<DateTime?> lastUsedAt,
      Value<int> rowid,
    });

final class $$ToolboxItemsTableReferences
    extends
        BaseReferences<_$ResowDatabase, $ToolboxItemsTable, ToolboxItemRow> {
  $$ToolboxItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$VisitItemsTable, List<VisitItemRow>>
  _visitItemsRefsTable(_$ResowDatabase db) => MultiTypedResultKey.fromTable(
    db.visitItems,
    aliasName: 'toolbox_items__id__visit_items__toolbox_item_id',
  );

  $$VisitItemsTableProcessedTableManager get visitItemsRefs {
    final manager = $$VisitItemsTableTableManager(
      $_db,
      $_db.visitItems,
    ).filter((f) => f.toolboxItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_visitItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ToolboxItemsTableFilterComposer
    extends Composer<_$ResowDatabase, $ToolboxItemsTable> {
  $$ToolboxItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get lastUsedAt =>
      $composableBuilder(
        column: $table.lastUsedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> visitItemsRefs(
    Expression<bool> Function($$VisitItemsTableFilterComposer f) f,
  ) {
    final $$VisitItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.visitItems,
      getReferencedColumn: (t) => t.toolboxItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitItemsTableFilterComposer(
            $db: $db,
            $table: $db.visitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ToolboxItemsTableOrderingComposer
    extends Composer<_$ResowDatabase, $ToolboxItemsTable> {
  $$ToolboxItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ToolboxItemsTableAnnotationComposer
    extends Composer<_$ResowDatabase, $ToolboxItemsTable> {
  $$ToolboxItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastUsedAt =>
      $composableBuilder(
        column: $table.lastUsedAt,
        builder: (column) => column,
      );

  Expression<T> visitItemsRefs<T extends Object>(
    Expression<T> Function($$VisitItemsTableAnnotationComposer a) f,
  ) {
    final $$VisitItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.visitItems,
      getReferencedColumn: (t) => t.toolboxItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.visitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ToolboxItemsTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $ToolboxItemsTable,
          ToolboxItemRow,
          $$ToolboxItemsTableFilterComposer,
          $$ToolboxItemsTableOrderingComposer,
          $$ToolboxItemsTableAnnotationComposer,
          $$ToolboxItemsTableCreateCompanionBuilder,
          $$ToolboxItemsTableUpdateCompanionBuilder,
          (ToolboxItemRow, $$ToolboxItemsTableReferences),
          ToolboxItemRow,
          PrefetchHooks Function({bool visitItemsRefs})
        > {
  $$ToolboxItemsTableTableManager(_$ResowDatabase db, $ToolboxItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ToolboxItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ToolboxItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ToolboxItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ToolboxItemsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                title: title,
                link: link,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String title,
                Value<String?> link = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ToolboxItemsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                title: title,
                link: link,
                lastUsedAt: lastUsedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ToolboxItemsTable, ToolboxItemRow>(table),
                  $$ToolboxItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({visitItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (visitItemsRefs) db.visitItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (visitItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      ToolboxItemRow,
                      $ToolboxItemsTable,
                      VisitItemRow,
                      $VisitItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ToolboxItemsTableReferences
                          ._visitItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ToolboxItemsTableReferences(
                            db,
                            table,
                            p0,
                          ).visitItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'toolbox_item_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ToolboxItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $ToolboxItemsTable,
      ToolboxItemRow,
      $$ToolboxItemsTableFilterComposer,
      $$ToolboxItemsTableOrderingComposer,
      $$ToolboxItemsTableAnnotationComposer,
      $$ToolboxItemsTableCreateCompanionBuilder,
      $$ToolboxItemsTableUpdateCompanionBuilder,
      (ToolboxItemRow, $$ToolboxItemsTableReferences),
      ToolboxItemRow,
      PrefetchHooks Function({bool visitItemsRefs})
    >;
typedef $$VisitItemsTableCreateCompanionBuilder = VisitItemsCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String visitId,
  required String toolboxItemId,
  Value<String?> covered,
  Value<int> rowid,
});
typedef $$VisitItemsTableUpdateCompanionBuilder = VisitItemsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> visitId,
  Value<String> toolboxItemId,
  Value<String?> covered,
  Value<int> rowid,
});

final class $$VisitItemsTableReferences
    extends BaseReferences<_$ResowDatabase, $VisitItemsTable, VisitItemRow> {
  $$VisitItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VisitsTable _visitIdTable(_$ResowDatabase db) =>
      db.visits.createAlias('visit_items__visit_id__visits__id');

  $$VisitsTableProcessedTableManager get visitId {
    final $_column = $_itemColumn<String>('visit_id')!;

    final manager = $$VisitsTableTableManager(
      $_db,
      $_db.visits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ToolboxItemsTable _toolboxItemIdTable(_$ResowDatabase db) => db
      .toolboxItems
      .createAlias('visit_items__toolbox_item_id__toolbox_items__id');

  $$ToolboxItemsTableProcessedTableManager get toolboxItemId {
    final $_column = $_itemColumn<String>('toolbox_item_id')!;

    final manager = $$ToolboxItemsTableTableManager(
      $_db,
      $_db.toolboxItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toolboxItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VisitItemsTableFilterComposer
    extends Composer<_$ResowDatabase, $VisitItemsTable> {
  $$VisitItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get covered => $composableBuilder(
    column: $table.covered,
    builder: (column) => ColumnFilters(column),
  );

  $$VisitsTableFilterComposer get visitId {
    final $$VisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableFilterComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ToolboxItemsTableFilterComposer get toolboxItemId {
    final $$ToolboxItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toolboxItemId,
      referencedTable: $db.toolboxItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ToolboxItemsTableFilterComposer(
            $db: $db,
            $table: $db.toolboxItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VisitItemsTableOrderingComposer
    extends Composer<_$ResowDatabase, $VisitItemsTable> {
  $$VisitItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get covered => $composableBuilder(
    column: $table.covered,
    builder: (column) => ColumnOrderings(column),
  );

  $$VisitsTableOrderingComposer get visitId {
    final $$VisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableOrderingComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ToolboxItemsTableOrderingComposer get toolboxItemId {
    final $$ToolboxItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toolboxItemId,
      referencedTable: $db.toolboxItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ToolboxItemsTableOrderingComposer(
            $db: $db,
            $table: $db.toolboxItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VisitItemsTableAnnotationComposer
    extends Composer<_$ResowDatabase, $VisitItemsTable> {
  $$VisitItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get covered =>
      $composableBuilder(column: $table.covered, builder: (column) => column);

  $$VisitsTableAnnotationComposer get visitId {
    final $$VisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ToolboxItemsTableAnnotationComposer get toolboxItemId {
    final $$ToolboxItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toolboxItemId,
      referencedTable: $db.toolboxItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ToolboxItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.toolboxItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VisitItemsTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $VisitItemsTable,
          VisitItemRow,
          $$VisitItemsTableFilterComposer,
          $$VisitItemsTableOrderingComposer,
          $$VisitItemsTableAnnotationComposer,
          $$VisitItemsTableCreateCompanionBuilder,
          $$VisitItemsTableUpdateCompanionBuilder,
          (VisitItemRow, $$VisitItemsTableReferences),
          VisitItemRow,
          PrefetchHooks Function({bool visitId, bool toolboxItemId})
        > {
  $$VisitItemsTableTableManager(_$ResowDatabase db, $VisitItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> visitId = const Value.absent(),
                Value<String> toolboxItemId = const Value.absent(),
                Value<String?> covered = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitItemsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                visitId: visitId,
                toolboxItemId: toolboxItemId,
                covered: covered,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String visitId,
                required String toolboxItemId,
                Value<String?> covered = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitItemsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                visitId: visitId,
                toolboxItemId: toolboxItemId,
                covered: covered,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VisitItemsTable, VisitItemRow>(table),
                  $$VisitItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({visitId = false, toolboxItemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (visitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.visitId,
                        referencedTable: $$VisitItemsTableReferences
                            ._visitIdTable(db),
                        referencedColumn: $$VisitItemsTableReferences
                            ._visitIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (toolboxItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.toolboxItemId,
                        referencedTable: $$VisitItemsTableReferences
                            ._toolboxItemIdTable(db),
                        referencedColumn: $$VisitItemsTableReferences
                            ._toolboxItemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VisitItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $VisitItemsTable,
      VisitItemRow,
      $$VisitItemsTableFilterComposer,
      $$VisitItemsTableOrderingComposer,
      $$VisitItemsTableAnnotationComposer,
      $$VisitItemsTableCreateCompanionBuilder,
      $$VisitItemsTableUpdateCompanionBuilder,
      (VisitItemRow, $$VisitItemsTableReferences),
      VisitItemRow,
      PrefetchHooks Function({bool visitId, bool toolboxItemId})
    >;
typedef $$VoiceNotesTableCreateCompanionBuilder = VoiceNotesCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  required String visitId,
  required String fileName,
  required int seconds,
  Value<int> rowid,
});
typedef $$VoiceNotesTableUpdateCompanionBuilder = VoiceNotesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> visitId,
  Value<String> fileName,
  Value<int> seconds,
  Value<int> rowid,
});

final class $$VoiceNotesTableReferences
    extends BaseReferences<_$ResowDatabase, $VoiceNotesTable, VoiceNoteRow> {
  $$VoiceNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VisitsTable _visitIdTable(_$ResowDatabase db) =>
      db.visits.createAlias('voice_notes__visit_id__visits__id');

  $$VisitsTableProcessedTableManager get visitId {
    final $_column = $_itemColumn<String>('visit_id')!;

    final manager = $$VisitsTableTableManager(
      $_db,
      $_db.visits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VoiceNotesTableFilterComposer
    extends Composer<_$ResowDatabase, $VoiceNotesTable> {
  $$VoiceNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  $$VisitsTableFilterComposer get visitId {
    final $$VisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableFilterComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VoiceNotesTableOrderingComposer
    extends Composer<_$ResowDatabase, $VoiceNotesTable> {
  $$VoiceNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  $$VisitsTableOrderingComposer get visitId {
    final $$VisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableOrderingComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VoiceNotesTableAnnotationComposer
    extends Composer<_$ResowDatabase, $VoiceNotesTable> {
  $$VoiceNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  $$VisitsTableAnnotationComposer get visitId {
    final $$VisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VoiceNotesTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $VoiceNotesTable,
          VoiceNoteRow,
          $$VoiceNotesTableFilterComposer,
          $$VoiceNotesTableOrderingComposer,
          $$VoiceNotesTableAnnotationComposer,
          $$VoiceNotesTableCreateCompanionBuilder,
          $$VoiceNotesTableUpdateCompanionBuilder,
          (VoiceNoteRow, $$VoiceNotesTableReferences),
          VoiceNoteRow,
          PrefetchHooks Function({bool visitId})
        > {
  $$VoiceNotesTableTableManager(_$ResowDatabase db, $VoiceNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VoiceNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VoiceNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VoiceNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> visitId = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoiceNotesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                visitId: visitId,
                fileName: fileName,
                seconds: seconds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String visitId,
                required String fileName,
                required int seconds,
                Value<int> rowid = const Value.absent(),
              }) => VoiceNotesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                visitId: visitId,
                fileName: fileName,
                seconds: seconds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VoiceNotesTable, VoiceNoteRow>(table),
                  $$VoiceNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({visitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (visitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.visitId,
                        referencedTable: $$VoiceNotesTableReferences
                            ._visitIdTable(db),
                        referencedColumn: $$VoiceNotesTableReferences
                            ._visitIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VoiceNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $VoiceNotesTable,
      VoiceNoteRow,
      $$VoiceNotesTableFilterComposer,
      $$VoiceNotesTableOrderingComposer,
      $$VoiceNotesTableAnnotationComposer,
      $$VoiceNotesTableCreateCompanionBuilder,
      $$VoiceNotesTableUpdateCompanionBuilder,
      (VoiceNoteRow, $$VoiceNotesTableReferences),
      VoiceNoteRow,
      PrefetchHooks Function({bool visitId})
    >;
typedef $$MinistryDaysTableCreateCompanionBuilder =
    MinistryDaysCompanion Function({
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      required String localDate,
      required int minutes,
      Value<String?> kind,
      Value<String?> campaign,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$MinistryDaysTableUpdateCompanionBuilder =
    MinistryDaysCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<String> localDate,
      Value<int> minutes,
      Value<String?> kind,
      Value<String?> campaign,
      Value<String?> note,
      Value<int> rowid,
    });

class $$MinistryDaysTableFilterComposer
    extends Composer<_$ResowDatabase, $MinistryDaysTable> {
  $$MinistryDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campaign => $composableBuilder(
    column: $table.campaign,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MinistryDaysTableOrderingComposer
    extends Composer<_$ResowDatabase, $MinistryDaysTable> {
  $$MinistryDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutes => $composableBuilder(
    column: $table.minutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campaign => $composableBuilder(
    column: $table.campaign,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MinistryDaysTableAnnotationComposer
    extends Composer<_$ResowDatabase, $MinistryDaysTable> {
  $$MinistryDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get minutes =>
      $composableBuilder(column: $table.minutes, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get campaign =>
      $composableBuilder(column: $table.campaign, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$MinistryDaysTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $MinistryDaysTable,
          MinistryDayRow,
          $$MinistryDaysTableFilterComposer,
          $$MinistryDaysTableOrderingComposer,
          $$MinistryDaysTableAnnotationComposer,
          $$MinistryDaysTableCreateCompanionBuilder,
          $$MinistryDaysTableUpdateCompanionBuilder,
          (
            MinistryDayRow,
            BaseReferences<_$ResowDatabase, $MinistryDaysTable, MinistryDayRow>,
          ),
          MinistryDayRow,
          PrefetchHooks Function()
        > {
  $$MinistryDaysTableTableManager(_$ResowDatabase db, $MinistryDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MinistryDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MinistryDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MinistryDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> minutes = const Value.absent(),
                Value<String?> kind = const Value.absent(),
                Value<String?> campaign = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MinistryDaysCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                localDate: localDate,
                minutes: minutes,
                kind: kind,
                campaign: campaign,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                required String localDate,
                required int minutes,
                Value<String?> kind = const Value.absent(),
                Value<String?> campaign = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MinistryDaysCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                localDate: localDate,
                minutes: minutes,
                kind: kind,
                campaign: campaign,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MinistryDaysTable, MinistryDayRow>(table),
                  BaseReferences<
                    _$ResowDatabase,
                    $MinistryDaysTable,
                    MinistryDayRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MinistryDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $MinistryDaysTable,
      MinistryDayRow,
      $$MinistryDaysTableFilterComposer,
      $$MinistryDaysTableOrderingComposer,
      $$MinistryDaysTableAnnotationComposer,
      $$MinistryDaysTableCreateCompanionBuilder,
      $$MinistryDaysTableUpdateCompanionBuilder,
      (
        MinistryDayRow,
        BaseReferences<_$ResowDatabase, $MinistryDaysTable, MinistryDayRow>,
      ),
      MinistryDayRow,
      PrefetchHooks Function()
    >;
typedef $$SharesTableCreateCompanionBuilder = SharesCompanion Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<String?> serverId,
  required String manageToken,
  required String personIds,
  required String state,
  required DateTime expiresAt,
  Value<int> rowid,
});
typedef $$SharesTableUpdateCompanionBuilder = SharesCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String?> serverId,
  Value<String> manageToken,
  Value<String> personIds,
  Value<String> state,
  Value<DateTime> expiresAt,
  Value<int> rowid,
});

class $$SharesTableFilterComposer
    extends Composer<_$ResowDatabase, $SharesTable> {
  $$SharesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manageToken => $composableBuilder(
    column: $table.manageToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personIds => $composableBuilder(
    column: $table.personIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get expiresAt =>
      $composableBuilder(
        column: $table.expiresAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$SharesTableOrderingComposer
    extends Composer<_$ResowDatabase, $SharesTable> {
  $$SharesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manageToken => $composableBuilder(
    column: $table.manageToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personIds => $composableBuilder(
    column: $table.personIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SharesTableAnnotationComposer
    extends Composer<_$ResowDatabase, $SharesTable> {
  $$SharesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get manageToken => $composableBuilder(
    column: $table.manageToken,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personIds =>
      $composableBuilder(column: $table.personIds, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$SharesTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $SharesTable,
          ShareRow,
          $$SharesTableFilterComposer,
          $$SharesTableOrderingComposer,
          $$SharesTableAnnotationComposer,
          $$SharesTableCreateCompanionBuilder,
          $$SharesTableUpdateCompanionBuilder,
          (ShareRow, BaseReferences<_$ResowDatabase, $SharesTable, ShareRow>),
          ShareRow,
          PrefetchHooks Function()
        > {
  $$SharesTableTableManager(_$ResowDatabase db, $SharesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SharesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SharesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SharesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> serverId = const Value.absent(),
                Value<String> manageToken = const Value.absent(),
                Value<String> personIds = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SharesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverId: serverId,
                manageToken: manageToken,
                personIds: personIds,
                state: state,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String?> serverId = const Value.absent(),
                required String manageToken,
                required String personIds,
                required String state,
                required DateTime expiresAt,
                Value<int> rowid = const Value.absent(),
              }) => SharesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                serverId: serverId,
                manageToken: manageToken,
                personIds: personIds,
                state: state,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SharesTable, ShareRow>(table),
                  BaseReferences<_$ResowDatabase, $SharesTable, ShareRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SharesTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $SharesTable,
      ShareRow,
      $$SharesTableFilterComposer,
      $$SharesTableOrderingComposer,
      $$SharesTableAnnotationComposer,
      $$SharesTableCreateCompanionBuilder,
      $$SharesTableUpdateCompanionBuilder,
      (ShareRow, BaseReferences<_$ResowDatabase, $SharesTable, ShareRow>),
      ShareRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required DateTime createdAt,
  required DateTime updatedAt,
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$ResowDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$ResowDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$ResowDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$ResowDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$ResowDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                key: key,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime createdAt,
                required DateTime updatedAt,
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$ResowDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$ResowDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$DraftsTableCreateCompanionBuilder = DraftsCompanion Function({
  required DateTime createdAt,
  required DateTime updatedAt,
  required String personId,
  required String discussed,
  required String nextTopic,
  Value<String?> nextDate,
  Value<String?> nextTime,
  required bool decideLater,
  Value<int> rowid,
});
typedef $$DraftsTableUpdateCompanionBuilder = DraftsCompanion Function({
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> personId,
  Value<String> discussed,
  Value<String> nextTopic,
  Value<String?> nextDate,
  Value<String?> nextTime,
  Value<bool> decideLater,
  Value<int> rowid,
});

final class $$DraftsTableReferences
    extends BaseReferences<_$ResowDatabase, $DraftsTable, DraftRow> {
  $$DraftsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PeopleTable _personIdTable(_$ResowDatabase db) =>
      db.people.createAlias('drafts__person_id__people__id');

  $$PeopleTableProcessedTableManager get personId {
    final $_column = $_itemColumn<String>('person_id')!;

    final manager = $$PeopleTableTableManager(
      $_db,
      $_db.people,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DraftsTableFilterComposer
    extends Composer<_$ResowDatabase, $DraftsTable> {
  $$DraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get discussed => $composableBuilder(
    column: $table.discussed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextTopic => $composableBuilder(
    column: $table.nextTopic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextDate => $composableBuilder(
    column: $table.nextDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextTime => $composableBuilder(
    column: $table.nextTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get decideLater => $composableBuilder(
    column: $table.decideLater,
    builder: (column) => ColumnFilters(column),
  );

  $$PeopleTableFilterComposer get personId {
    final $$PeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableFilterComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftsTableOrderingComposer
    extends Composer<_$ResowDatabase, $DraftsTable> {
  $$DraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discussed => $composableBuilder(
    column: $table.discussed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextTopic => $composableBuilder(
    column: $table.nextTopic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextDate => $composableBuilder(
    column: $table.nextDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextTime => $composableBuilder(
    column: $table.nextTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get decideLater => $composableBuilder(
    column: $table.decideLater,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeopleTableOrderingComposer get personId {
    final $$PeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableOrderingComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftsTableAnnotationComposer
    extends Composer<_$ResowDatabase, $DraftsTable> {
  $$DraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get discussed =>
      $composableBuilder(column: $table.discussed, builder: (column) => column);

  GeneratedColumn<String> get nextTopic =>
      $composableBuilder(column: $table.nextTopic, builder: (column) => column);

  GeneratedColumn<String> get nextDate =>
      $composableBuilder(column: $table.nextDate, builder: (column) => column);

  GeneratedColumn<String> get nextTime =>
      $composableBuilder(column: $table.nextTime, builder: (column) => column);

  GeneratedColumn<bool> get decideLater => $composableBuilder(
    column: $table.decideLater,
    builder: (column) => column,
  );

  $$PeopleTableAnnotationComposer get personId {
    final $$PeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.people,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.people,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DraftsTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $DraftsTable,
          DraftRow,
          $$DraftsTableFilterComposer,
          $$DraftsTableOrderingComposer,
          $$DraftsTableAnnotationComposer,
          $$DraftsTableCreateCompanionBuilder,
          $$DraftsTableUpdateCompanionBuilder,
          (DraftRow, $$DraftsTableReferences),
          DraftRow,
          PrefetchHooks Function({bool personId})
        > {
  $$DraftsTableTableManager(_$ResowDatabase db, $DraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> personId = const Value.absent(),
                Value<String> discussed = const Value.absent(),
                Value<String> nextTopic = const Value.absent(),
                Value<String?> nextDate = const Value.absent(),
                Value<String?> nextTime = const Value.absent(),
                Value<bool> decideLater = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                discussed: discussed,
                nextTopic: nextTopic,
                nextDate: nextDate,
                nextTime: nextTime,
                decideLater: decideLater,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime createdAt,
                required DateTime updatedAt,
                required String personId,
                required String discussed,
                required String nextTopic,
                Value<String?> nextDate = const Value.absent(),
                Value<String?> nextTime = const Value.absent(),
                required bool decideLater,
                Value<int> rowid = const Value.absent(),
              }) => DraftsCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                personId: personId,
                discussed: discussed,
                nextTopic: nextTopic,
                nextDate: nextDate,
                nextTime: nextTime,
                decideLater: decideLater,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DraftsTable, DraftRow>(table),
                  $$DraftsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personId,
                        referencedTable: $$DraftsTableReferences._personIdTable(
                          db,
                        ),
                        referencedColumn: $$DraftsTableReferences
                            ._personIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $DraftsTable,
      DraftRow,
      $$DraftsTableFilterComposer,
      $$DraftsTableOrderingComposer,
      $$DraftsTableAnnotationComposer,
      $$DraftsTableCreateCompanionBuilder,
      $$DraftsTableUpdateCompanionBuilder,
      (DraftRow, $$DraftsTableReferences),
      DraftRow,
      PrefetchHooks Function({bool personId})
    >;
typedef $$DeletedPeopleTableCreateCompanionBuilder =
    DeletedPeopleCompanion Function({required String id, Value<int> rowid});
typedef $$DeletedPeopleTableUpdateCompanionBuilder =
    DeletedPeopleCompanion Function({Value<String> id, Value<int> rowid});

class $$DeletedPeopleTableFilterComposer
    extends Composer<_$ResowDatabase, $DeletedPeopleTable> {
  $$DeletedPeopleTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeletedPeopleTableOrderingComposer
    extends Composer<_$ResowDatabase, $DeletedPeopleTable> {
  $$DeletedPeopleTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeletedPeopleTableAnnotationComposer
    extends Composer<_$ResowDatabase, $DeletedPeopleTable> {
  $$DeletedPeopleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);
}

class $$DeletedPeopleTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $DeletedPeopleTable,
          DeletedPersonRow,
          $$DeletedPeopleTableFilterComposer,
          $$DeletedPeopleTableOrderingComposer,
          $$DeletedPeopleTableAnnotationComposer,
          $$DeletedPeopleTableCreateCompanionBuilder,
          $$DeletedPeopleTableUpdateCompanionBuilder,
          (
            DeletedPersonRow,
            BaseReferences<
              _$ResowDatabase,
              $DeletedPeopleTable,
              DeletedPersonRow
            >,
          ),
          DeletedPersonRow,
          PrefetchHooks Function()
        > {
  $$DeletedPeopleTableTableManager(
    _$ResowDatabase db,
    $DeletedPeopleTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeletedPeopleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeletedPeopleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeletedPeopleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => DeletedPeopleCompanion(id: id, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            Value<int> rowid = const Value.absent(),
          }) => DeletedPeopleCompanion.insert(id: id, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeletedPeopleTable, DeletedPersonRow>(table),
                  BaseReferences<
                    _$ResowDatabase,
                    $DeletedPeopleTable,
                    DeletedPersonRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeletedPeopleTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $DeletedPeopleTable,
      DeletedPersonRow,
      $$DeletedPeopleTableFilterComposer,
      $$DeletedPeopleTableOrderingComposer,
      $$DeletedPeopleTableAnnotationComposer,
      $$DeletedPeopleTableCreateCompanionBuilder,
      $$DeletedPeopleTableUpdateCompanionBuilder,
      (
        DeletedPersonRow,
        BaseReferences<_$ResowDatabase, $DeletedPeopleTable, DeletedPersonRow>,
      ),
      DeletedPersonRow,
      PrefetchHooks Function()
    >;
typedef $$MediaTableCreateCompanionBuilder = MediaCompanion Function({
  required DateTime createdAt,
  required DateTime updatedAt,
  required String name,
  required Uint8List bytes,
  Value<int> rowid,
});
typedef $$MediaTableUpdateCompanionBuilder = MediaCompanion Function({
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String> name,
  Value<Uint8List> bytes,
  Value<int> rowid,
});

class $$MediaTableFilterComposer
    extends Composer<_$ResowDatabase, $MediaTable> {
  $$MediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MediaTableOrderingComposer
    extends Composer<_$ResowDatabase, $MediaTable> {
  $$MediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaTableAnnotationComposer
    extends Composer<_$ResowDatabase, $MediaTable> {
  $$MediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);
}

class $$MediaTableTableManager
    extends
        RootTableManager<
          _$ResowDatabase,
          $MediaTable,
          MediaRow,
          $$MediaTableFilterComposer,
          $$MediaTableOrderingComposer,
          $$MediaTableAnnotationComposer,
          $$MediaTableCreateCompanionBuilder,
          $$MediaTableUpdateCompanionBuilder,
          (MediaRow, BaseReferences<_$ResowDatabase, $MediaTable, MediaRow>),
          MediaRow,
          PrefetchHooks Function()
        > {
  $$MediaTableTableManager(_$ResowDatabase db, $MediaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                bytes: bytes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime createdAt,
                required DateTime updatedAt,
                required String name,
                required Uint8List bytes,
                Value<int> rowid = const Value.absent(),
              }) => MediaCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                bytes: bytes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaTable, MediaRow>(table),
                  BaseReferences<_$ResowDatabase, $MediaTable, MediaRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MediaTableProcessedTableManager =
    ProcessedTableManager<
      _$ResowDatabase,
      $MediaTable,
      MediaRow,
      $$MediaTableFilterComposer,
      $$MediaTableOrderingComposer,
      $$MediaTableAnnotationComposer,
      $$MediaTableCreateCompanionBuilder,
      $$MediaTableUpdateCompanionBuilder,
      (MediaRow, BaseReferences<_$ResowDatabase, $MediaTable, MediaRow>),
      MediaRow,
      PrefetchHooks Function()
    >;

class $ResowDatabaseManager {
  final _$ResowDatabase _db;
  $ResowDatabaseManager(this._db);
  $$PeopleTableTableManager get people =>
      $$PeopleTableTableManager(_db, _db.people);
  $$CoversTableTableManager get covers =>
      $$CoversTableTableManager(_db, _db.covers);
  $$VisitsTableTableManager get visits =>
      $$VisitsTableTableManager(_db, _db.visits);
  $$PlannedVisitsTableTableManager get plannedVisits =>
      $$PlannedVisitsTableTableManager(_db, _db.plannedVisits);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$StudiesTableTableManager get studies =>
      $$StudiesTableTableManager(_db, _db.studies);
  $$ToolboxItemsTableTableManager get toolboxItems =>
      $$ToolboxItemsTableTableManager(_db, _db.toolboxItems);
  $$VisitItemsTableTableManager get visitItems =>
      $$VisitItemsTableTableManager(_db, _db.visitItems);
  $$VoiceNotesTableTableManager get voiceNotes =>
      $$VoiceNotesTableTableManager(_db, _db.voiceNotes);
  $$MinistryDaysTableTableManager get ministryDays =>
      $$MinistryDaysTableTableManager(_db, _db.ministryDays);
  $$SharesTableTableManager get shares =>
      $$SharesTableTableManager(_db, _db.shares);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$DraftsTableTableManager get drafts =>
      $$DraftsTableTableManager(_db, _db.drafts);
  $$DeletedPeopleTableTableManager get deletedPeople =>
      $$DeletedPeopleTableTableManager(_db, _db.deletedPeople);
  $$MediaTableTableManager get media =>
      $$MediaTableTableManager(_db, _db.media);
}

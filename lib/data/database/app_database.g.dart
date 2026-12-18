// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preferredCycleLengthMeta =
      const VerificationMeta('preferredCycleLength');
  @override
  late final GeneratedColumn<int> preferredCycleLength = GeneratedColumn<int>(
    'preferred_cycle_length',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferredBleedingDurationMeta =
      const VerificationMeta('preferredBleedingDuration');
  @override
  late final GeneratedColumn<int> preferredBleedingDuration =
      GeneratedColumn<int>(
        'preferred_bleeding_duration',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _themePreferenceMeta = const VerificationMeta(
    'themePreference',
  );
  @override
  late final GeneratedColumn<String> themePreference = GeneratedColumn<String>(
    'theme_preference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('light'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    email,
    createdAt,
    updatedAt,
    preferredCycleLength,
    preferredBleedingDuration,
    onboardingCompleted,
    themePreference,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('preferred_cycle_length')) {
      context.handle(
        _preferredCycleLengthMeta,
        preferredCycleLength.isAcceptableOrUnknown(
          data['preferred_cycle_length']!,
          _preferredCycleLengthMeta,
        ),
      );
    }
    if (data.containsKey('preferred_bleeding_duration')) {
      context.handle(
        _preferredBleedingDurationMeta,
        preferredBleedingDuration.isAcceptableOrUnknown(
          data['preferred_bleeding_duration']!,
          _preferredBleedingDurationMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('theme_preference')) {
      context.handle(
        _themePreferenceMeta,
        themePreference.isAcceptableOrUnknown(
          data['theme_preference']!,
          _themePreferenceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      preferredCycleLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preferred_cycle_length'],
      ),
      preferredBleedingDuration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preferred_bleeding_duration'],
      ),
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      themePreference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_preference'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final String id;
  final String? displayName;
  final String? email;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? preferredCycleLength;
  final int? preferredBleedingDuration;
  final bool onboardingCompleted;
  final String themePreference;
  const UserProfile({
    required this.id,
    this.displayName,
    this.email,
    required this.createdAt,
    required this.updatedAt,
    this.preferredCycleLength,
    this.preferredBleedingDuration,
    required this.onboardingCompleted,
    required this.themePreference,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || preferredCycleLength != null) {
      map['preferred_cycle_length'] = Variable<int>(preferredCycleLength);
    }
    if (!nullToAbsent || preferredBleedingDuration != null) {
      map['preferred_bleeding_duration'] = Variable<int>(
        preferredBleedingDuration,
      );
    }
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['theme_preference'] = Variable<String>(themePreference);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      preferredCycleLength: preferredCycleLength == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredCycleLength),
      preferredBleedingDuration:
          preferredBleedingDuration == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredBleedingDuration),
      onboardingCompleted: Value(onboardingCompleted),
      themePreference: Value(themePreference),
    );
  }

  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      email: serializer.fromJson<String?>(json['email']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      preferredCycleLength: serializer.fromJson<int?>(
        json['preferredCycleLength'],
      ),
      preferredBleedingDuration: serializer.fromJson<int?>(
        json['preferredBleedingDuration'],
      ),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      themePreference: serializer.fromJson<String>(json['themePreference']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String?>(displayName),
      'email': serializer.toJson<String?>(email),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'preferredCycleLength': serializer.toJson<int?>(preferredCycleLength),
      'preferredBleedingDuration': serializer.toJson<int?>(
        preferredBleedingDuration,
      ),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'themePreference': serializer.toJson<String>(themePreference),
    };
  }

  UserProfile copyWith({
    String? id,
    Value<String?> displayName = const Value.absent(),
    Value<String?> email = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<int?> preferredCycleLength = const Value.absent(),
    Value<int?> preferredBleedingDuration = const Value.absent(),
    bool? onboardingCompleted,
    String? themePreference,
  }) => UserProfile(
    id: id ?? this.id,
    displayName: displayName.present ? displayName.value : this.displayName,
    email: email.present ? email.value : this.email,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    preferredCycleLength: preferredCycleLength.present
        ? preferredCycleLength.value
        : this.preferredCycleLength,
    preferredBleedingDuration: preferredBleedingDuration.present
        ? preferredBleedingDuration.value
        : this.preferredBleedingDuration,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    themePreference: themePreference ?? this.themePreference,
  );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      email: data.email.present ? data.email.value : this.email,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      preferredCycleLength: data.preferredCycleLength.present
          ? data.preferredCycleLength.value
          : this.preferredCycleLength,
      preferredBleedingDuration: data.preferredBleedingDuration.present
          ? data.preferredBleedingDuration.value
          : this.preferredBleedingDuration,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      themePreference: data.themePreference.present
          ? data.themePreference.value
          : this.themePreference,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('email: $email, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('preferredCycleLength: $preferredCycleLength, ')
          ..write('preferredBleedingDuration: $preferredBleedingDuration, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('themePreference: $themePreference')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    email,
    createdAt,
    updatedAt,
    preferredCycleLength,
    preferredBleedingDuration,
    onboardingCompleted,
    themePreference,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.email == this.email &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.preferredCycleLength == this.preferredCycleLength &&
          other.preferredBleedingDuration == this.preferredBleedingDuration &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.themePreference == this.themePreference);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<String> id;
  final Value<String?> displayName;
  final Value<String?> email;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int?> preferredCycleLength;
  final Value<int?> preferredBleedingDuration;
  final Value<bool> onboardingCompleted;
  final Value<String> themePreference;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.email = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.preferredCycleLength = const Value.absent(),
    this.preferredBleedingDuration = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    required String id,
    this.displayName = const Value.absent(),
    this.email = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.preferredCycleLength = const Value.absent(),
    this.preferredBleedingDuration = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserProfile> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? email,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? preferredCycleLength,
    Expression<int>? preferredBleedingDuration,
    Expression<bool>? onboardingCompleted,
    Expression<String>? themePreference,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (email != null) 'email': email,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (preferredCycleLength != null)
        'preferred_cycle_length': preferredCycleLength,
      if (preferredBleedingDuration != null)
        'preferred_bleeding_duration': preferredBleedingDuration,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (themePreference != null) 'theme_preference': themePreference,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith({
    Value<String>? id,
    Value<String?>? displayName,
    Value<String?>? email,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int?>? preferredCycleLength,
    Value<int?>? preferredBleedingDuration,
    Value<bool>? onboardingCompleted,
    Value<String>? themePreference,
    Value<int>? rowid,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      preferredCycleLength: preferredCycleLength ?? this.preferredCycleLength,
      preferredBleedingDuration:
          preferredBleedingDuration ?? this.preferredBleedingDuration,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      themePreference: themePreference ?? this.themePreference,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (preferredCycleLength.present) {
      map['preferred_cycle_length'] = Variable<int>(preferredCycleLength.value);
    }
    if (preferredBleedingDuration.present) {
      map['preferred_bleeding_duration'] = Variable<int>(
        preferredBleedingDuration.value,
      );
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (themePreference.present) {
      map['theme_preference'] = Variable<String>(themePreference.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('email: $email, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('preferredCycleLength: $preferredCycleLength, ')
          ..write('preferredBleedingDuration: $preferredBleedingDuration, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('themePreference: $themePreference, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MenstrualPeriodsTable extends MenstrualPeriods
    with TableInfo<$MenstrualPeriodsTable, MenstrualPeriod> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MenstrualPeriodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _flowIntensityMeta = const VerificationMeta(
    'flowIntensity',
  );
  @override
  late final GeneratedColumn<String> flowIntensity = GeneratedColumn<String>(
    'flow_intensity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _entryMethodMeta = const VerificationMeta(
    'entryMethod',
  );
  @override
  late final GeneratedColumn<String> entryMethod = GeneratedColumn<String>(
    'entry_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isOngoingMeta = const VerificationMeta(
    'isOngoing',
  );
  @override
  late final GeneratedColumn<bool> isOngoing = GeneratedColumn<bool>(
    'is_ongoing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_ongoing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startDate,
    endDate,
    flowIntensity,
    notes,
    entryMethod,
    isOngoing,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'menstrual_periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<MenstrualPeriod> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('flow_intensity')) {
      context.handle(
        _flowIntensityMeta,
        flowIntensity.isAcceptableOrUnknown(
          data['flow_intensity']!,
          _flowIntensityMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('entry_method')) {
      context.handle(
        _entryMethodMeta,
        entryMethod.isAcceptableOrUnknown(
          data['entry_method']!,
          _entryMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_entryMethodMeta);
    }
    if (data.containsKey('is_ongoing')) {
      context.handle(
        _isOngoingMeta,
        isOngoing.isAcceptableOrUnknown(data['is_ongoing']!, _isOngoingMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MenstrualPeriod map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MenstrualPeriod(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      flowIntensity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow_intensity'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      entryMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_method'],
      )!,
      isOngoing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_ongoing'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $MenstrualPeriodsTable createAlias(String alias) {
    return $MenstrualPeriodsTable(attachedDatabase, alias);
  }
}

class MenstrualPeriod extends DataClass implements Insertable<MenstrualPeriod> {
  final String id;
  final String startDate;
  final String? endDate;
  final String? flowIntensity;
  final String? notes;
  final String entryMethod;
  final bool isOngoing;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const MenstrualPeriod({
    required this.id,
    required this.startDate,
    this.endDate,
    this.flowIntensity,
    this.notes,
    required this.entryMethod,
    required this.isOngoing,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    if (!nullToAbsent || flowIntensity != null) {
      map['flow_intensity'] = Variable<String>(flowIntensity);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['entry_method'] = Variable<String>(entryMethod);
    map['is_ongoing'] = Variable<bool>(isOngoing);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  MenstrualPeriodsCompanion toCompanion(bool nullToAbsent) {
    return MenstrualPeriodsCompanion(
      id: Value(id),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      flowIntensity: flowIntensity == null && nullToAbsent
          ? const Value.absent()
          : Value(flowIntensity),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      entryMethod: Value(entryMethod),
      isOngoing: Value(isOngoing),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory MenstrualPeriod.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MenstrualPeriod(
      id: serializer.fromJson<String>(json['id']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      flowIntensity: serializer.fromJson<String?>(json['flowIntensity']),
      notes: serializer.fromJson<String?>(json['notes']),
      entryMethod: serializer.fromJson<String>(json['entryMethod']),
      isOngoing: serializer.fromJson<bool>(json['isOngoing']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'flowIntensity': serializer.toJson<String?>(flowIntensity),
      'notes': serializer.toJson<String?>(notes),
      'entryMethod': serializer.toJson<String>(entryMethod),
      'isOngoing': serializer.toJson<bool>(isOngoing),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  MenstrualPeriod copyWith({
    String? id,
    String? startDate,
    Value<String?> endDate = const Value.absent(),
    Value<String?> flowIntensity = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? entryMethod,
    bool? isOngoing,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => MenstrualPeriod(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    flowIntensity: flowIntensity.present
        ? flowIntensity.value
        : this.flowIntensity,
    notes: notes.present ? notes.value : this.notes,
    entryMethod: entryMethod ?? this.entryMethod,
    isOngoing: isOngoing ?? this.isOngoing,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  MenstrualPeriod copyWithCompanion(MenstrualPeriodsCompanion data) {
    return MenstrualPeriod(
      id: data.id.present ? data.id.value : this.id,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      flowIntensity: data.flowIntensity.present
          ? data.flowIntensity.value
          : this.flowIntensity,
      notes: data.notes.present ? data.notes.value : this.notes,
      entryMethod: data.entryMethod.present
          ? data.entryMethod.value
          : this.entryMethod,
      isOngoing: data.isOngoing.present ? data.isOngoing.value : this.isOngoing,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MenstrualPeriod(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('flowIntensity: $flowIntensity, ')
          ..write('notes: $notes, ')
          ..write('entryMethod: $entryMethod, ')
          ..write('isOngoing: $isOngoing, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startDate,
    endDate,
    flowIntensity,
    notes,
    entryMethod,
    isOngoing,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MenstrualPeriod &&
          other.id == this.id &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.flowIntensity == this.flowIntensity &&
          other.notes == this.notes &&
          other.entryMethod == this.entryMethod &&
          other.isOngoing == this.isOngoing &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class MenstrualPeriodsCompanion extends UpdateCompanion<MenstrualPeriod> {
  final Value<String> id;
  final Value<String> startDate;
  final Value<String?> endDate;
  final Value<String?> flowIntensity;
  final Value<String?> notes;
  final Value<String> entryMethod;
  final Value<bool> isOngoing;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const MenstrualPeriodsCompanion({
    this.id = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.flowIntensity = const Value.absent(),
    this.notes = const Value.absent(),
    this.entryMethod = const Value.absent(),
    this.isOngoing = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MenstrualPeriodsCompanion.insert({
    required String id,
    required String startDate,
    this.endDate = const Value.absent(),
    this.flowIntensity = const Value.absent(),
    this.notes = const Value.absent(),
    required String entryMethod,
    this.isOngoing = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       startDate = Value(startDate),
       entryMethod = Value(entryMethod),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MenstrualPeriod> custom({
    Expression<String>? id,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? flowIntensity,
    Expression<String>? notes,
    Expression<String>? entryMethod,
    Expression<bool>? isOngoing,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (flowIntensity != null) 'flow_intensity': flowIntensity,
      if (notes != null) 'notes': notes,
      if (entryMethod != null) 'entry_method': entryMethod,
      if (isOngoing != null) 'is_ongoing': isOngoing,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MenstrualPeriodsCompanion copyWith({
    Value<String>? id,
    Value<String>? startDate,
    Value<String?>? endDate,
    Value<String?>? flowIntensity,
    Value<String?>? notes,
    Value<String>? entryMethod,
    Value<bool>? isOngoing,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return MenstrualPeriodsCompanion(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      flowIntensity: flowIntensity ?? this.flowIntensity,
      notes: notes ?? this.notes,
      entryMethod: entryMethod ?? this.entryMethod,
      isOngoing: isOngoing ?? this.isOngoing,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (flowIntensity.present) {
      map['flow_intensity'] = Variable<String>(flowIntensity.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (entryMethod.present) {
      map['entry_method'] = Variable<String>(entryMethod.value);
    }
    if (isOngoing.present) {
      map['is_ongoing'] = Variable<bool>(isOngoing.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MenstrualPeriodsCompanion(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('flowIntensity: $flowIntensity, ')
          ..write('notes: $notes, ')
          ..write('entryMethod: $entryMethod, ')
          ..write('isOngoing: $isOngoing, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyBleedingRecordsTable extends DailyBleedingRecords
    with TableInfo<$DailyBleedingRecordsTable, DailyBleedingRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyBleedingRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodIdMeta = const VerificationMeta(
    'periodId',
  );
  @override
  late final GeneratedColumn<String> periodId = GeneratedColumn<String>(
    'period_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flowIntensityMeta = const VerificationMeta(
    'flowIntensity',
  );
  @override
  late final GeneratedColumn<String> flowIntensity = GeneratedColumn<String>(
    'flow_intensity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bleedingStatusMeta = const VerificationMeta(
    'bleedingStatus',
  );
  @override
  late final GeneratedColumn<String> bleedingStatus = GeneratedColumn<String>(
    'bleeding_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bloodColorMeta = const VerificationMeta(
    'bloodColor',
  );
  @override
  late final GeneratedColumn<String> bloodColor = GeneratedColumn<String>(
    'blood_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    periodId,
    date,
    flowIntensity,
    bleedingStatus,
    bloodColor,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_bleeding_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyBleedingRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('period_id')) {
      context.handle(
        _periodIdMeta,
        periodId.isAcceptableOrUnknown(data['period_id']!, _periodIdMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('flow_intensity')) {
      context.handle(
        _flowIntensityMeta,
        flowIntensity.isAcceptableOrUnknown(
          data['flow_intensity']!,
          _flowIntensityMeta,
        ),
      );
    }
    if (data.containsKey('bleeding_status')) {
      context.handle(
        _bleedingStatusMeta,
        bleedingStatus.isAcceptableOrUnknown(
          data['bleeding_status']!,
          _bleedingStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bleedingStatusMeta);
    }
    if (data.containsKey('blood_color')) {
      context.handle(
        _bloodColorMeta,
        bloodColor.isAcceptableOrUnknown(data['blood_color']!, _bloodColorMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyBleedingRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyBleedingRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      periodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_id'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      flowIntensity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flow_intensity'],
      ),
      bleedingStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bleeding_status'],
      )!,
      bloodColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blood_color'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $DailyBleedingRecordsTable createAlias(String alias) {
    return $DailyBleedingRecordsTable(attachedDatabase, alias);
  }
}

class DailyBleedingRecord extends DataClass
    implements Insertable<DailyBleedingRecord> {
  final String id;
  final String? periodId;
  final String date;
  final String? flowIntensity;
  final String bleedingStatus;
  final String? bloodColor;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const DailyBleedingRecord({
    required this.id,
    this.periodId,
    required this.date,
    this.flowIntensity,
    required this.bleedingStatus,
    this.bloodColor,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || periodId != null) {
      map['period_id'] = Variable<String>(periodId);
    }
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || flowIntensity != null) {
      map['flow_intensity'] = Variable<String>(flowIntensity);
    }
    map['bleeding_status'] = Variable<String>(bleedingStatus);
    if (!nullToAbsent || bloodColor != null) {
      map['blood_color'] = Variable<String>(bloodColor);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  DailyBleedingRecordsCompanion toCompanion(bool nullToAbsent) {
    return DailyBleedingRecordsCompanion(
      id: Value(id),
      periodId: periodId == null && nullToAbsent
          ? const Value.absent()
          : Value(periodId),
      date: Value(date),
      flowIntensity: flowIntensity == null && nullToAbsent
          ? const Value.absent()
          : Value(flowIntensity),
      bleedingStatus: Value(bleedingStatus),
      bloodColor: bloodColor == null && nullToAbsent
          ? const Value.absent()
          : Value(bloodColor),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory DailyBleedingRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyBleedingRecord(
      id: serializer.fromJson<String>(json['id']),
      periodId: serializer.fromJson<String?>(json['periodId']),
      date: serializer.fromJson<String>(json['date']),
      flowIntensity: serializer.fromJson<String?>(json['flowIntensity']),
      bleedingStatus: serializer.fromJson<String>(json['bleedingStatus']),
      bloodColor: serializer.fromJson<String?>(json['bloodColor']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'periodId': serializer.toJson<String?>(periodId),
      'date': serializer.toJson<String>(date),
      'flowIntensity': serializer.toJson<String?>(flowIntensity),
      'bleedingStatus': serializer.toJson<String>(bleedingStatus),
      'bloodColor': serializer.toJson<String?>(bloodColor),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  DailyBleedingRecord copyWith({
    String? id,
    Value<String?> periodId = const Value.absent(),
    String? date,
    Value<String?> flowIntensity = const Value.absent(),
    String? bleedingStatus,
    Value<String?> bloodColor = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => DailyBleedingRecord(
    id: id ?? this.id,
    periodId: periodId.present ? periodId.value : this.periodId,
    date: date ?? this.date,
    flowIntensity: flowIntensity.present
        ? flowIntensity.value
        : this.flowIntensity,
    bleedingStatus: bleedingStatus ?? this.bleedingStatus,
    bloodColor: bloodColor.present ? bloodColor.value : this.bloodColor,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  DailyBleedingRecord copyWithCompanion(DailyBleedingRecordsCompanion data) {
    return DailyBleedingRecord(
      id: data.id.present ? data.id.value : this.id,
      periodId: data.periodId.present ? data.periodId.value : this.periodId,
      date: data.date.present ? data.date.value : this.date,
      flowIntensity: data.flowIntensity.present
          ? data.flowIntensity.value
          : this.flowIntensity,
      bleedingStatus: data.bleedingStatus.present
          ? data.bleedingStatus.value
          : this.bleedingStatus,
      bloodColor: data.bloodColor.present
          ? data.bloodColor.value
          : this.bloodColor,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyBleedingRecord(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('date: $date, ')
          ..write('flowIntensity: $flowIntensity, ')
          ..write('bleedingStatus: $bleedingStatus, ')
          ..write('bloodColor: $bloodColor, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    periodId,
    date,
    flowIntensity,
    bleedingStatus,
    bloodColor,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyBleedingRecord &&
          other.id == this.id &&
          other.periodId == this.periodId &&
          other.date == this.date &&
          other.flowIntensity == this.flowIntensity &&
          other.bleedingStatus == this.bleedingStatus &&
          other.bloodColor == this.bloodColor &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class DailyBleedingRecordsCompanion
    extends UpdateCompanion<DailyBleedingRecord> {
  final Value<String> id;
  final Value<String?> periodId;
  final Value<String> date;
  final Value<String?> flowIntensity;
  final Value<String> bleedingStatus;
  final Value<String?> bloodColor;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const DailyBleedingRecordsCompanion({
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    this.date = const Value.absent(),
    this.flowIntensity = const Value.absent(),
    this.bleedingStatus = const Value.absent(),
    this.bloodColor = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyBleedingRecordsCompanion.insert({
    required String id,
    this.periodId = const Value.absent(),
    required String date,
    this.flowIntensity = const Value.absent(),
    required String bleedingStatus,
    this.bloodColor = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       bleedingStatus = Value(bleedingStatus),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DailyBleedingRecord> custom({
    Expression<String>? id,
    Expression<String>? periodId,
    Expression<String>? date,
    Expression<String>? flowIntensity,
    Expression<String>? bleedingStatus,
    Expression<String>? bloodColor,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (periodId != null) 'period_id': periodId,
      if (date != null) 'date': date,
      if (flowIntensity != null) 'flow_intensity': flowIntensity,
      if (bleedingStatus != null) 'bleeding_status': bleedingStatus,
      if (bloodColor != null) 'blood_color': bloodColor,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyBleedingRecordsCompanion copyWith({
    Value<String>? id,
    Value<String?>? periodId,
    Value<String>? date,
    Value<String?>? flowIntensity,
    Value<String>? bleedingStatus,
    Value<String?>? bloodColor,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return DailyBleedingRecordsCompanion(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      date: date ?? this.date,
      flowIntensity: flowIntensity ?? this.flowIntensity,
      bleedingStatus: bleedingStatus ?? this.bleedingStatus,
      bloodColor: bloodColor ?? this.bloodColor,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (periodId.present) {
      map['period_id'] = Variable<String>(periodId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (flowIntensity.present) {
      map['flow_intensity'] = Variable<String>(flowIntensity.value);
    }
    if (bleedingStatus.present) {
      map['bleeding_status'] = Variable<String>(bleedingStatus.value);
    }
    if (bloodColor.present) {
      map['blood_color'] = Variable<String>(bloodColor.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyBleedingRecordsCompanion(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('date: $date, ')
          ..write('flowIntensity: $flowIntensity, ')
          ..write('bleedingStatus: $bleedingStatus, ')
          ..write('bloodColor: $bloodColor, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailySymptomsTable extends DailySymptoms
    with TableInfo<$DailySymptomsTable, DailySymptom> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailySymptomsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _symptomTypeMeta = const VerificationMeta(
    'symptomType',
  );
  @override
  late final GeneratedColumn<String> symptomType = GeneratedColumn<String>(
    'symptom_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityMeta = const VerificationMeta(
    'severity',
  );
  @override
  late final GeneratedColumn<int> severity = GeneratedColumn<int>(
    'severity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    symptomType,
    severity,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_symptoms';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailySymptom> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('symptom_type')) {
      context.handle(
        _symptomTypeMeta,
        symptomType.isAcceptableOrUnknown(
          data['symptom_type']!,
          _symptomTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_symptomTypeMeta);
    }
    if (data.containsKey('severity')) {
      context.handle(
        _severityMeta,
        severity.isAcceptableOrUnknown(data['severity']!, _severityMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailySymptom map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailySymptom(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      symptomType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symptom_type'],
      )!,
      severity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}severity'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $DailySymptomsTable createAlias(String alias) {
    return $DailySymptomsTable(attachedDatabase, alias);
  }
}

class DailySymptom extends DataClass implements Insertable<DailySymptom> {
  final String id;
  final String date;
  final String symptomType;
  final int severity;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const DailySymptom({
    required this.id,
    required this.date,
    required this.symptomType,
    required this.severity,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['symptom_type'] = Variable<String>(symptomType);
    map['severity'] = Variable<int>(severity);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  DailySymptomsCompanion toCompanion(bool nullToAbsent) {
    return DailySymptomsCompanion(
      id: Value(id),
      date: Value(date),
      symptomType: Value(symptomType),
      severity: Value(severity),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory DailySymptom.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailySymptom(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      symptomType: serializer.fromJson<String>(json['symptomType']),
      severity: serializer.fromJson<int>(json['severity']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'symptomType': serializer.toJson<String>(symptomType),
      'severity': serializer.toJson<int>(severity),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  DailySymptom copyWith({
    String? id,
    String? date,
    String? symptomType,
    int? severity,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => DailySymptom(
    id: id ?? this.id,
    date: date ?? this.date,
    symptomType: symptomType ?? this.symptomType,
    severity: severity ?? this.severity,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  DailySymptom copyWithCompanion(DailySymptomsCompanion data) {
    return DailySymptom(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      symptomType: data.symptomType.present
          ? data.symptomType.value
          : this.symptomType,
      severity: data.severity.present ? data.severity.value : this.severity,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailySymptom(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('symptomType: $symptomType, ')
          ..write('severity: $severity, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    symptomType,
    severity,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailySymptom &&
          other.id == this.id &&
          other.date == this.date &&
          other.symptomType == this.symptomType &&
          other.severity == this.severity &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class DailySymptomsCompanion extends UpdateCompanion<DailySymptom> {
  final Value<String> id;
  final Value<String> date;
  final Value<String> symptomType;
  final Value<int> severity;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const DailySymptomsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.symptomType = const Value.absent(),
    this.severity = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailySymptomsCompanion.insert({
    required String id,
    required String date,
    required String symptomType,
    this.severity = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       symptomType = Value(symptomType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DailySymptom> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? symptomType,
    Expression<int>? severity,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (symptomType != null) 'symptom_type': symptomType,
      if (severity != null) 'severity': severity,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailySymptomsCompanion copyWith({
    Value<String>? id,
    Value<String>? date,
    Value<String>? symptomType,
    Value<int>? severity,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return DailySymptomsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      symptomType: symptomType ?? this.symptomType,
      severity: severity ?? this.severity,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (symptomType.present) {
      map['symptom_type'] = Variable<String>(symptomType.value);
    }
    if (severity.present) {
      map['severity'] = Variable<int>(severity.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailySymptomsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('symptomType: $symptomType, ')
          ..write('severity: $severity, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MoodRecordsTable extends MoodRecords
    with TableInfo<$MoodRecordsTable, MoodRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoodRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moodMeta = const VerificationMeta('mood');
  @override
  late final GeneratedColumn<String> mood = GeneratedColumn<String>(
    'mood',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intensityMeta = const VerificationMeta(
    'intensity',
  );
  @override
  late final GeneratedColumn<int> intensity = GeneratedColumn<int>(
    'intensity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    mood,
    intensity,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mood_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoodRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('mood')) {
      context.handle(
        _moodMeta,
        mood.isAcceptableOrUnknown(data['mood']!, _moodMeta),
      );
    } else if (isInserting) {
      context.missing(_moodMeta);
    }
    if (data.containsKey('intensity')) {
      context.handle(
        _intensityMeta,
        intensity.isAcceptableOrUnknown(data['intensity']!, _intensityMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoodRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoodRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      mood: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mood'],
      )!,
      intensity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intensity'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $MoodRecordsTable createAlias(String alias) {
    return $MoodRecordsTable(attachedDatabase, alias);
  }
}

class MoodRecord extends DataClass implements Insertable<MoodRecord> {
  final String id;
  final String date;
  final String mood;
  final int intensity;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const MoodRecord({
    required this.id,
    required this.date,
    required this.mood,
    required this.intensity,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['mood'] = Variable<String>(mood);
    map['intensity'] = Variable<int>(intensity);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  MoodRecordsCompanion toCompanion(bool nullToAbsent) {
    return MoodRecordsCompanion(
      id: Value(id),
      date: Value(date),
      mood: Value(mood),
      intensity: Value(intensity),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory MoodRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoodRecord(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      mood: serializer.fromJson<String>(json['mood']),
      intensity: serializer.fromJson<int>(json['intensity']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'mood': serializer.toJson<String>(mood),
      'intensity': serializer.toJson<int>(intensity),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  MoodRecord copyWith({
    String? id,
    String? date,
    String? mood,
    int? intensity,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => MoodRecord(
    id: id ?? this.id,
    date: date ?? this.date,
    mood: mood ?? this.mood,
    intensity: intensity ?? this.intensity,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  MoodRecord copyWithCompanion(MoodRecordsCompanion data) {
    return MoodRecord(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      mood: data.mood.present ? data.mood.value : this.mood,
      intensity: data.intensity.present ? data.intensity.value : this.intensity,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoodRecord(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('mood: $mood, ')
          ..write('intensity: $intensity, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    mood,
    intensity,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoodRecord &&
          other.id == this.id &&
          other.date == this.date &&
          other.mood == this.mood &&
          other.intensity == this.intensity &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class MoodRecordsCompanion extends UpdateCompanion<MoodRecord> {
  final Value<String> id;
  final Value<String> date;
  final Value<String> mood;
  final Value<int> intensity;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const MoodRecordsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.mood = const Value.absent(),
    this.intensity = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MoodRecordsCompanion.insert({
    required String id,
    required String date,
    required String mood,
    this.intensity = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       mood = Value(mood),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MoodRecord> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? mood,
    Expression<int>? intensity,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (mood != null) 'mood': mood,
      if (intensity != null) 'intensity': intensity,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MoodRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? date,
    Value<String>? mood,
    Value<int>? intensity,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return MoodRecordsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      intensity: intensity ?? this.intensity,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (mood.present) {
      map['mood'] = Variable<String>(mood.value);
    }
    if (intensity.present) {
      map['intensity'] = Variable<int>(intensity.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoodRecordsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('mood: $mood, ')
          ..write('intensity: $intensity, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyNotesTable extends DailyNotes
    with TableInfo<$DailyNotesTable, DailyNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    content,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyNote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $DailyNotesTable createAlias(String alias) {
    return $DailyNotesTable(attachedDatabase, alias);
  }
}

class DailyNote extends DataClass implements Insertable<DailyNote> {
  final String id;
  final String date;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const DailyNote({
    required this.id,
    required this.date,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  DailyNotesCompanion toCompanion(bool nullToAbsent) {
    return DailyNotesCompanion(
      id: Value(id),
      date: Value(date),
      content: Value(content),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory DailyNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyNote(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  DailyNote copyWith({
    String? id,
    String? date,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => DailyNote(
    id: id ?? this.id,
    date: date ?? this.date,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  DailyNote copyWithCompanion(DailyNotesCompanion data) {
    return DailyNote(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyNote(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, content, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyNote &&
          other.id == this.id &&
          other.date == this.date &&
          other.content == this.content &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class DailyNotesCompanion extends UpdateCompanion<DailyNote> {
  final Value<String> id;
  final Value<String> date;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const DailyNotesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyNotesCompanion.insert({
    required String id,
    required String date,
    required String content,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       content = Value(content),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DailyNote> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyNotesCompanion copyWith({
    Value<String>? id,
    Value<String>? date,
    Value<String>? content,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return DailyNotesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyNotesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PredictionHistoriesTable extends PredictionHistories
    with TableInfo<$PredictionHistoriesTable, PredictionHistory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PredictionHistoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generatedAtMeta = const VerificationMeta(
    'generatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> generatedAt = GeneratedColumn<DateTime>(
    'generated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _predictedNextPeriodDateMeta =
      const VerificationMeta('predictedNextPeriodDate');
  @override
  late final GeneratedColumn<String> predictedNextPeriodDate =
      GeneratedColumn<String>(
        'predicted_next_period_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _predictedCycleLengthMeta =
      const VerificationMeta('predictedCycleLength');
  @override
  late final GeneratedColumn<int> predictedCycleLength = GeneratedColumn<int>(
    'predicted_cycle_length',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _predictedBleedingDurationMeta =
      const VerificationMeta('predictedBleedingDuration');
  @override
  late final GeneratedColumn<int> predictedBleedingDuration =
      GeneratedColumn<int>(
        'predicted_bleeding_duration',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _earliestEstimatedDateMeta =
      const VerificationMeta('earliestEstimatedDate');
  @override
  late final GeneratedColumn<String> earliestEstimatedDate =
      GeneratedColumn<String>(
        'earliest_estimated_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _latestEstimatedDateMeta =
      const VerificationMeta('latestEstimatedDate');
  @override
  late final GeneratedColumn<String> latestEstimatedDate =
      GeneratedColumn<String>(
        'latest_estimated_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _variabilityMeta = const VerificationMeta(
    'variability',
  );
  @override
  late final GeneratedColumn<String> variability = GeneratedColumn<String>(
    'variability',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceLevelMeta = const VerificationMeta(
    'confidenceLevel',
  );
  @override
  late final GeneratedColumn<String> confidenceLevel = GeneratedColumn<String>(
    'confidence_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _algorithmVersionMeta = const VerificationMeta(
    'algorithmVersion',
  );
  @override
  late final GeneratedColumn<String> algorithmVersion = GeneratedColumn<String>(
    'algorithm_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _validCycleCountMeta = const VerificationMeta(
    'validCycleCount',
  );
  @override
  late final GeneratedColumn<int> validCycleCount = GeneratedColumn<int>(
    'valid_cycle_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    generatedAt,
    predictedNextPeriodDate,
    predictedCycleLength,
    predictedBleedingDuration,
    earliestEstimatedDate,
    latestEstimatedDate,
    variability,
    confidenceLevel,
    algorithmVersion,
    validCycleCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prediction_histories';
  @override
  VerificationContext validateIntegrity(
    Insertable<PredictionHistory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('generated_at')) {
      context.handle(
        _generatedAtMeta,
        generatedAt.isAcceptableOrUnknown(
          data['generated_at']!,
          _generatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_generatedAtMeta);
    }
    if (data.containsKey('predicted_next_period_date')) {
      context.handle(
        _predictedNextPeriodDateMeta,
        predictedNextPeriodDate.isAcceptableOrUnknown(
          data['predicted_next_period_date']!,
          _predictedNextPeriodDateMeta,
        ),
      );
    }
    if (data.containsKey('predicted_cycle_length')) {
      context.handle(
        _predictedCycleLengthMeta,
        predictedCycleLength.isAcceptableOrUnknown(
          data['predicted_cycle_length']!,
          _predictedCycleLengthMeta,
        ),
      );
    }
    if (data.containsKey('predicted_bleeding_duration')) {
      context.handle(
        _predictedBleedingDurationMeta,
        predictedBleedingDuration.isAcceptableOrUnknown(
          data['predicted_bleeding_duration']!,
          _predictedBleedingDurationMeta,
        ),
      );
    }
    if (data.containsKey('earliest_estimated_date')) {
      context.handle(
        _earliestEstimatedDateMeta,
        earliestEstimatedDate.isAcceptableOrUnknown(
          data['earliest_estimated_date']!,
          _earliestEstimatedDateMeta,
        ),
      );
    }
    if (data.containsKey('latest_estimated_date')) {
      context.handle(
        _latestEstimatedDateMeta,
        latestEstimatedDate.isAcceptableOrUnknown(
          data['latest_estimated_date']!,
          _latestEstimatedDateMeta,
        ),
      );
    }
    if (data.containsKey('variability')) {
      context.handle(
        _variabilityMeta,
        variability.isAcceptableOrUnknown(
          data['variability']!,
          _variabilityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_variabilityMeta);
    }
    if (data.containsKey('confidence_level')) {
      context.handle(
        _confidenceLevelMeta,
        confidenceLevel.isAcceptableOrUnknown(
          data['confidence_level']!,
          _confidenceLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_confidenceLevelMeta);
    }
    if (data.containsKey('algorithm_version')) {
      context.handle(
        _algorithmVersionMeta,
        algorithmVersion.isAcceptableOrUnknown(
          data['algorithm_version']!,
          _algorithmVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_algorithmVersionMeta);
    }
    if (data.containsKey('valid_cycle_count')) {
      context.handle(
        _validCycleCountMeta,
        validCycleCount.isAcceptableOrUnknown(
          data['valid_cycle_count']!,
          _validCycleCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PredictionHistory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PredictionHistory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      generatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}generated_at'],
      )!,
      predictedNextPeriodDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}predicted_next_period_date'],
      ),
      predictedCycleLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}predicted_cycle_length'],
      ),
      predictedBleedingDuration: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}predicted_bleeding_duration'],
      ),
      earliestEstimatedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}earliest_estimated_date'],
      ),
      latestEstimatedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_estimated_date'],
      ),
      variability: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variability'],
      )!,
      confidenceLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence_level'],
      )!,
      algorithmVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}algorithm_version'],
      )!,
      validCycleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valid_cycle_count'],
      )!,
    );
  }

  @override
  $PredictionHistoriesTable createAlias(String alias) {
    return $PredictionHistoriesTable(attachedDatabase, alias);
  }
}

class PredictionHistory extends DataClass
    implements Insertable<PredictionHistory> {
  final String id;
  final DateTime generatedAt;
  final String? predictedNextPeriodDate;
  final int? predictedCycleLength;
  final int? predictedBleedingDuration;
  final String? earliestEstimatedDate;
  final String? latestEstimatedDate;
  final String variability;
  final String confidenceLevel;
  final String algorithmVersion;
  final int validCycleCount;
  const PredictionHistory({
    required this.id,
    required this.generatedAt,
    this.predictedNextPeriodDate,
    this.predictedCycleLength,
    this.predictedBleedingDuration,
    this.earliestEstimatedDate,
    this.latestEstimatedDate,
    required this.variability,
    required this.confidenceLevel,
    required this.algorithmVersion,
    required this.validCycleCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['generated_at'] = Variable<DateTime>(generatedAt);
    if (!nullToAbsent || predictedNextPeriodDate != null) {
      map['predicted_next_period_date'] = Variable<String>(
        predictedNextPeriodDate,
      );
    }
    if (!nullToAbsent || predictedCycleLength != null) {
      map['predicted_cycle_length'] = Variable<int>(predictedCycleLength);
    }
    if (!nullToAbsent || predictedBleedingDuration != null) {
      map['predicted_bleeding_duration'] = Variable<int>(
        predictedBleedingDuration,
      );
    }
    if (!nullToAbsent || earliestEstimatedDate != null) {
      map['earliest_estimated_date'] = Variable<String>(earliestEstimatedDate);
    }
    if (!nullToAbsent || latestEstimatedDate != null) {
      map['latest_estimated_date'] = Variable<String>(latestEstimatedDate);
    }
    map['variability'] = Variable<String>(variability);
    map['confidence_level'] = Variable<String>(confidenceLevel);
    map['algorithm_version'] = Variable<String>(algorithmVersion);
    map['valid_cycle_count'] = Variable<int>(validCycleCount);
    return map;
  }

  PredictionHistoriesCompanion toCompanion(bool nullToAbsent) {
    return PredictionHistoriesCompanion(
      id: Value(id),
      generatedAt: Value(generatedAt),
      predictedNextPeriodDate: predictedNextPeriodDate == null && nullToAbsent
          ? const Value.absent()
          : Value(predictedNextPeriodDate),
      predictedCycleLength: predictedCycleLength == null && nullToAbsent
          ? const Value.absent()
          : Value(predictedCycleLength),
      predictedBleedingDuration:
          predictedBleedingDuration == null && nullToAbsent
          ? const Value.absent()
          : Value(predictedBleedingDuration),
      earliestEstimatedDate: earliestEstimatedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(earliestEstimatedDate),
      latestEstimatedDate: latestEstimatedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(latestEstimatedDate),
      variability: Value(variability),
      confidenceLevel: Value(confidenceLevel),
      algorithmVersion: Value(algorithmVersion),
      validCycleCount: Value(validCycleCount),
    );
  }

  factory PredictionHistory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PredictionHistory(
      id: serializer.fromJson<String>(json['id']),
      generatedAt: serializer.fromJson<DateTime>(json['generatedAt']),
      predictedNextPeriodDate: serializer.fromJson<String?>(
        json['predictedNextPeriodDate'],
      ),
      predictedCycleLength: serializer.fromJson<int?>(
        json['predictedCycleLength'],
      ),
      predictedBleedingDuration: serializer.fromJson<int?>(
        json['predictedBleedingDuration'],
      ),
      earliestEstimatedDate: serializer.fromJson<String?>(
        json['earliestEstimatedDate'],
      ),
      latestEstimatedDate: serializer.fromJson<String?>(
        json['latestEstimatedDate'],
      ),
      variability: serializer.fromJson<String>(json['variability']),
      confidenceLevel: serializer.fromJson<String>(json['confidenceLevel']),
      algorithmVersion: serializer.fromJson<String>(json['algorithmVersion']),
      validCycleCount: serializer.fromJson<int>(json['validCycleCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'generatedAt': serializer.toJson<DateTime>(generatedAt),
      'predictedNextPeriodDate': serializer.toJson<String?>(
        predictedNextPeriodDate,
      ),
      'predictedCycleLength': serializer.toJson<int?>(predictedCycleLength),
      'predictedBleedingDuration': serializer.toJson<int?>(
        predictedBleedingDuration,
      ),
      'earliestEstimatedDate': serializer.toJson<String?>(
        earliestEstimatedDate,
      ),
      'latestEstimatedDate': serializer.toJson<String?>(latestEstimatedDate),
      'variability': serializer.toJson<String>(variability),
      'confidenceLevel': serializer.toJson<String>(confidenceLevel),
      'algorithmVersion': serializer.toJson<String>(algorithmVersion),
      'validCycleCount': serializer.toJson<int>(validCycleCount),
    };
  }

  PredictionHistory copyWith({
    String? id,
    DateTime? generatedAt,
    Value<String?> predictedNextPeriodDate = const Value.absent(),
    Value<int?> predictedCycleLength = const Value.absent(),
    Value<int?> predictedBleedingDuration = const Value.absent(),
    Value<String?> earliestEstimatedDate = const Value.absent(),
    Value<String?> latestEstimatedDate = const Value.absent(),
    String? variability,
    String? confidenceLevel,
    String? algorithmVersion,
    int? validCycleCount,
  }) => PredictionHistory(
    id: id ?? this.id,
    generatedAt: generatedAt ?? this.generatedAt,
    predictedNextPeriodDate: predictedNextPeriodDate.present
        ? predictedNextPeriodDate.value
        : this.predictedNextPeriodDate,
    predictedCycleLength: predictedCycleLength.present
        ? predictedCycleLength.value
        : this.predictedCycleLength,
    predictedBleedingDuration: predictedBleedingDuration.present
        ? predictedBleedingDuration.value
        : this.predictedBleedingDuration,
    earliestEstimatedDate: earliestEstimatedDate.present
        ? earliestEstimatedDate.value
        : this.earliestEstimatedDate,
    latestEstimatedDate: latestEstimatedDate.present
        ? latestEstimatedDate.value
        : this.latestEstimatedDate,
    variability: variability ?? this.variability,
    confidenceLevel: confidenceLevel ?? this.confidenceLevel,
    algorithmVersion: algorithmVersion ?? this.algorithmVersion,
    validCycleCount: validCycleCount ?? this.validCycleCount,
  );
  PredictionHistory copyWithCompanion(PredictionHistoriesCompanion data) {
    return PredictionHistory(
      id: data.id.present ? data.id.value : this.id,
      generatedAt: data.generatedAt.present
          ? data.generatedAt.value
          : this.generatedAt,
      predictedNextPeriodDate: data.predictedNextPeriodDate.present
          ? data.predictedNextPeriodDate.value
          : this.predictedNextPeriodDate,
      predictedCycleLength: data.predictedCycleLength.present
          ? data.predictedCycleLength.value
          : this.predictedCycleLength,
      predictedBleedingDuration: data.predictedBleedingDuration.present
          ? data.predictedBleedingDuration.value
          : this.predictedBleedingDuration,
      earliestEstimatedDate: data.earliestEstimatedDate.present
          ? data.earliestEstimatedDate.value
          : this.earliestEstimatedDate,
      latestEstimatedDate: data.latestEstimatedDate.present
          ? data.latestEstimatedDate.value
          : this.latestEstimatedDate,
      variability: data.variability.present
          ? data.variability.value
          : this.variability,
      confidenceLevel: data.confidenceLevel.present
          ? data.confidenceLevel.value
          : this.confidenceLevel,
      algorithmVersion: data.algorithmVersion.present
          ? data.algorithmVersion.value
          : this.algorithmVersion,
      validCycleCount: data.validCycleCount.present
          ? data.validCycleCount.value
          : this.validCycleCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PredictionHistory(')
          ..write('id: $id, ')
          ..write('generatedAt: $generatedAt, ')
          ..write('predictedNextPeriodDate: $predictedNextPeriodDate, ')
          ..write('predictedCycleLength: $predictedCycleLength, ')
          ..write('predictedBleedingDuration: $predictedBleedingDuration, ')
          ..write('earliestEstimatedDate: $earliestEstimatedDate, ')
          ..write('latestEstimatedDate: $latestEstimatedDate, ')
          ..write('variability: $variability, ')
          ..write('confidenceLevel: $confidenceLevel, ')
          ..write('algorithmVersion: $algorithmVersion, ')
          ..write('validCycleCount: $validCycleCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    generatedAt,
    predictedNextPeriodDate,
    predictedCycleLength,
    predictedBleedingDuration,
    earliestEstimatedDate,
    latestEstimatedDate,
    variability,
    confidenceLevel,
    algorithmVersion,
    validCycleCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PredictionHistory &&
          other.id == this.id &&
          other.generatedAt == this.generatedAt &&
          other.predictedNextPeriodDate == this.predictedNextPeriodDate &&
          other.predictedCycleLength == this.predictedCycleLength &&
          other.predictedBleedingDuration == this.predictedBleedingDuration &&
          other.earliestEstimatedDate == this.earliestEstimatedDate &&
          other.latestEstimatedDate == this.latestEstimatedDate &&
          other.variability == this.variability &&
          other.confidenceLevel == this.confidenceLevel &&
          other.algorithmVersion == this.algorithmVersion &&
          other.validCycleCount == this.validCycleCount);
}

class PredictionHistoriesCompanion extends UpdateCompanion<PredictionHistory> {
  final Value<String> id;
  final Value<DateTime> generatedAt;
  final Value<String?> predictedNextPeriodDate;
  final Value<int?> predictedCycleLength;
  final Value<int?> predictedBleedingDuration;
  final Value<String?> earliestEstimatedDate;
  final Value<String?> latestEstimatedDate;
  final Value<String> variability;
  final Value<String> confidenceLevel;
  final Value<String> algorithmVersion;
  final Value<int> validCycleCount;
  final Value<int> rowid;
  const PredictionHistoriesCompanion({
    this.id = const Value.absent(),
    this.generatedAt = const Value.absent(),
    this.predictedNextPeriodDate = const Value.absent(),
    this.predictedCycleLength = const Value.absent(),
    this.predictedBleedingDuration = const Value.absent(),
    this.earliestEstimatedDate = const Value.absent(),
    this.latestEstimatedDate = const Value.absent(),
    this.variability = const Value.absent(),
    this.confidenceLevel = const Value.absent(),
    this.algorithmVersion = const Value.absent(),
    this.validCycleCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PredictionHistoriesCompanion.insert({
    required String id,
    required DateTime generatedAt,
    this.predictedNextPeriodDate = const Value.absent(),
    this.predictedCycleLength = const Value.absent(),
    this.predictedBleedingDuration = const Value.absent(),
    this.earliestEstimatedDate = const Value.absent(),
    this.latestEstimatedDate = const Value.absent(),
    required String variability,
    required String confidenceLevel,
    required String algorithmVersion,
    this.validCycleCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       generatedAt = Value(generatedAt),
       variability = Value(variability),
       confidenceLevel = Value(confidenceLevel),
       algorithmVersion = Value(algorithmVersion);
  static Insertable<PredictionHistory> custom({
    Expression<String>? id,
    Expression<DateTime>? generatedAt,
    Expression<String>? predictedNextPeriodDate,
    Expression<int>? predictedCycleLength,
    Expression<int>? predictedBleedingDuration,
    Expression<String>? earliestEstimatedDate,
    Expression<String>? latestEstimatedDate,
    Expression<String>? variability,
    Expression<String>? confidenceLevel,
    Expression<String>? algorithmVersion,
    Expression<int>? validCycleCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (generatedAt != null) 'generated_at': generatedAt,
      if (predictedNextPeriodDate != null)
        'predicted_next_period_date': predictedNextPeriodDate,
      if (predictedCycleLength != null)
        'predicted_cycle_length': predictedCycleLength,
      if (predictedBleedingDuration != null)
        'predicted_bleeding_duration': predictedBleedingDuration,
      if (earliestEstimatedDate != null)
        'earliest_estimated_date': earliestEstimatedDate,
      if (latestEstimatedDate != null)
        'latest_estimated_date': latestEstimatedDate,
      if (variability != null) 'variability': variability,
      if (confidenceLevel != null) 'confidence_level': confidenceLevel,
      if (algorithmVersion != null) 'algorithm_version': algorithmVersion,
      if (validCycleCount != null) 'valid_cycle_count': validCycleCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PredictionHistoriesCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? generatedAt,
    Value<String?>? predictedNextPeriodDate,
    Value<int?>? predictedCycleLength,
    Value<int?>? predictedBleedingDuration,
    Value<String?>? earliestEstimatedDate,
    Value<String?>? latestEstimatedDate,
    Value<String>? variability,
    Value<String>? confidenceLevel,
    Value<String>? algorithmVersion,
    Value<int>? validCycleCount,
    Value<int>? rowid,
  }) {
    return PredictionHistoriesCompanion(
      id: id ?? this.id,
      generatedAt: generatedAt ?? this.generatedAt,
      predictedNextPeriodDate:
          predictedNextPeriodDate ?? this.predictedNextPeriodDate,
      predictedCycleLength: predictedCycleLength ?? this.predictedCycleLength,
      predictedBleedingDuration:
          predictedBleedingDuration ?? this.predictedBleedingDuration,
      earliestEstimatedDate:
          earliestEstimatedDate ?? this.earliestEstimatedDate,
      latestEstimatedDate: latestEstimatedDate ?? this.latestEstimatedDate,
      variability: variability ?? this.variability,
      confidenceLevel: confidenceLevel ?? this.confidenceLevel,
      algorithmVersion: algorithmVersion ?? this.algorithmVersion,
      validCycleCount: validCycleCount ?? this.validCycleCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (generatedAt.present) {
      map['generated_at'] = Variable<DateTime>(generatedAt.value);
    }
    if (predictedNextPeriodDate.present) {
      map['predicted_next_period_date'] = Variable<String>(
        predictedNextPeriodDate.value,
      );
    }
    if (predictedCycleLength.present) {
      map['predicted_cycle_length'] = Variable<int>(predictedCycleLength.value);
    }
    if (predictedBleedingDuration.present) {
      map['predicted_bleeding_duration'] = Variable<int>(
        predictedBleedingDuration.value,
      );
    }
    if (earliestEstimatedDate.present) {
      map['earliest_estimated_date'] = Variable<String>(
        earliestEstimatedDate.value,
      );
    }
    if (latestEstimatedDate.present) {
      map['latest_estimated_date'] = Variable<String>(
        latestEstimatedDate.value,
      );
    }
    if (variability.present) {
      map['variability'] = Variable<String>(variability.value);
    }
    if (confidenceLevel.present) {
      map['confidence_level'] = Variable<String>(confidenceLevel.value);
    }
    if (algorithmVersion.present) {
      map['algorithm_version'] = Variable<String>(algorithmVersion.value);
    }
    if (validCycleCount.present) {
      map['valid_cycle_count'] = Variable<int>(validCycleCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PredictionHistoriesCompanion(')
          ..write('id: $id, ')
          ..write('generatedAt: $generatedAt, ')
          ..write('predictedNextPeriodDate: $predictedNextPeriodDate, ')
          ..write('predictedCycleLength: $predictedCycleLength, ')
          ..write('predictedBleedingDuration: $predictedBleedingDuration, ')
          ..write('earliestEstimatedDate: $earliestEstimatedDate, ')
          ..write('latestEstimatedDate: $latestEstimatedDate, ')
          ..write('variability: $variability, ')
          ..write('confidenceLevel: $confidenceLevel, ')
          ..write('algorithmVersion: $algorithmVersion, ')
          ..write('validCycleCount: $validCycleCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTableTable extends SyncMetadataTable
    with TableInfo<$SyncMetadataTableTable, SyncMetadataTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSuccessfulSyncMeta =
      const VerificationMeta('lastSuccessfulSync');
  @override
  late final GeneratedColumn<DateTime> lastSuccessfulSync =
      GeneratedColumn<DateTime>(
        'last_successful_sync',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _remoteFileIdMeta = const VerificationMeta(
    'remoteFileId',
  );
  @override
  late final GeneratedColumn<String> remoteFileId = GeneratedColumn<String>(
    'remote_file_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteRevisionMeta = const VerificationMeta(
    'remoteRevision',
  );
  @override
  late final GeneratedColumn<String> remoteRevision = GeneratedColumn<String>(
    'remote_revision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localRevisionMeta = const VerificationMeta(
    'localRevision',
  );
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
    'local_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deviceId,
    lastSuccessfulSync,
    remoteFileId,
    remoteRevision,
    localRevision,
    syncStatus,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetadataTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('last_successful_sync')) {
      context.handle(
        _lastSuccessfulSyncMeta,
        lastSuccessfulSync.isAcceptableOrUnknown(
          data['last_successful_sync']!,
          _lastSuccessfulSyncMeta,
        ),
      );
    }
    if (data.containsKey('remote_file_id')) {
      context.handle(
        _remoteFileIdMeta,
        remoteFileId.isAcceptableOrUnknown(
          data['remote_file_id']!,
          _remoteFileIdMeta,
        ),
      );
    }
    if (data.containsKey('remote_revision')) {
      context.handle(
        _remoteRevisionMeta,
        remoteRevision.isAcceptableOrUnknown(
          data['remote_revision']!,
          _remoteRevisionMeta,
        ),
      );
    }
    if (data.containsKey('local_revision')) {
      context.handle(
        _localRevisionMeta,
        localRevision.isAcceptableOrUnknown(
          data['local_revision']!,
          _localRevisionMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_syncStatusMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncMetadataTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      lastSuccessfulSync: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_successful_sync'],
      ),
      remoteFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_file_id'],
      ),
      remoteRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_revision'],
      ),
      localRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_revision'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SyncMetadataTableTable createAlias(String alias) {
    return $SyncMetadataTableTable(attachedDatabase, alias);
  }
}

class SyncMetadataTableData extends DataClass
    implements Insertable<SyncMetadataTableData> {
  final String id;
  final String deviceId;
  final DateTime? lastSuccessfulSync;
  final String? remoteFileId;
  final String? remoteRevision;
  final int localRevision;
  final String syncStatus;
  final DateTime updatedAt;
  const SyncMetadataTableData({
    required this.id,
    required this.deviceId,
    this.lastSuccessfulSync,
    this.remoteFileId,
    this.remoteRevision,
    required this.localRevision,
    required this.syncStatus,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['device_id'] = Variable<String>(deviceId);
    if (!nullToAbsent || lastSuccessfulSync != null) {
      map['last_successful_sync'] = Variable<DateTime>(lastSuccessfulSync);
    }
    if (!nullToAbsent || remoteFileId != null) {
      map['remote_file_id'] = Variable<String>(remoteFileId);
    }
    if (!nullToAbsent || remoteRevision != null) {
      map['remote_revision'] = Variable<String>(remoteRevision);
    }
    map['local_revision'] = Variable<int>(localRevision);
    map['sync_status'] = Variable<String>(syncStatus);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SyncMetadataTableCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataTableCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      lastSuccessfulSync: lastSuccessfulSync == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessfulSync),
      remoteFileId: remoteFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteFileId),
      remoteRevision: remoteRevision == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteRevision),
      localRevision: Value(localRevision),
      syncStatus: Value(syncStatus),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncMetadataTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataTableData(
      id: serializer.fromJson<String>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      lastSuccessfulSync: serializer.fromJson<DateTime?>(
        json['lastSuccessfulSync'],
      ),
      remoteFileId: serializer.fromJson<String?>(json['remoteFileId']),
      remoteRevision: serializer.fromJson<String?>(json['remoteRevision']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'lastSuccessfulSync': serializer.toJson<DateTime?>(lastSuccessfulSync),
      'remoteFileId': serializer.toJson<String?>(remoteFileId),
      'remoteRevision': serializer.toJson<String?>(remoteRevision),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SyncMetadataTableData copyWith({
    String? id,
    String? deviceId,
    Value<DateTime?> lastSuccessfulSync = const Value.absent(),
    Value<String?> remoteFileId = const Value.absent(),
    Value<String?> remoteRevision = const Value.absent(),
    int? localRevision,
    String? syncStatus,
    DateTime? updatedAt,
  }) => SyncMetadataTableData(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    lastSuccessfulSync: lastSuccessfulSync.present
        ? lastSuccessfulSync.value
        : this.lastSuccessfulSync,
    remoteFileId: remoteFileId.present ? remoteFileId.value : this.remoteFileId,
    remoteRevision: remoteRevision.present
        ? remoteRevision.value
        : this.remoteRevision,
    localRevision: localRevision ?? this.localRevision,
    syncStatus: syncStatus ?? this.syncStatus,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SyncMetadataTableData copyWithCompanion(SyncMetadataTableCompanion data) {
    return SyncMetadataTableData(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      lastSuccessfulSync: data.lastSuccessfulSync.present
          ? data.lastSuccessfulSync.value
          : this.lastSuccessfulSync,
      remoteFileId: data.remoteFileId.present
          ? data.remoteFileId.value
          : this.remoteFileId,
      remoteRevision: data.remoteRevision.present
          ? data.remoteRevision.value
          : this.remoteRevision,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataTableData(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('lastSuccessfulSync: $lastSuccessfulSync, ')
          ..write('remoteFileId: $remoteFileId, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deviceId,
    lastSuccessfulSync,
    remoteFileId,
    remoteRevision,
    localRevision,
    syncStatus,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataTableData &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.lastSuccessfulSync == this.lastSuccessfulSync &&
          other.remoteFileId == this.remoteFileId &&
          other.remoteRevision == this.remoteRevision &&
          other.localRevision == this.localRevision &&
          other.syncStatus == this.syncStatus &&
          other.updatedAt == this.updatedAt);
}

class SyncMetadataTableCompanion
    extends UpdateCompanion<SyncMetadataTableData> {
  final Value<String> id;
  final Value<String> deviceId;
  final Value<DateTime?> lastSuccessfulSync;
  final Value<String?> remoteFileId;
  final Value<String?> remoteRevision;
  final Value<int> localRevision;
  final Value<String> syncStatus;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SyncMetadataTableCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.lastSuccessfulSync = const Value.absent(),
    this.remoteFileId = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataTableCompanion.insert({
    required String id,
    required String deviceId,
    this.lastSuccessfulSync = const Value.absent(),
    this.remoteFileId = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.localRevision = const Value.absent(),
    required String syncStatus,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deviceId = Value(deviceId),
       syncStatus = Value(syncStatus),
       updatedAt = Value(updatedAt);
  static Insertable<SyncMetadataTableData> custom({
    Expression<String>? id,
    Expression<String>? deviceId,
    Expression<DateTime>? lastSuccessfulSync,
    Expression<String>? remoteFileId,
    Expression<String>? remoteRevision,
    Expression<int>? localRevision,
    Expression<String>? syncStatus,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (lastSuccessfulSync != null)
        'last_successful_sync': lastSuccessfulSync,
      if (remoteFileId != null) 'remote_file_id': remoteFileId,
      if (remoteRevision != null) 'remote_revision': remoteRevision,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataTableCompanion copyWith({
    Value<String>? id,
    Value<String>? deviceId,
    Value<DateTime?>? lastSuccessfulSync,
    Value<String?>? remoteFileId,
    Value<String?>? remoteRevision,
    Value<int>? localRevision,
    Value<String>? syncStatus,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SyncMetadataTableCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      lastSuccessfulSync: lastSuccessfulSync ?? this.lastSuccessfulSync,
      remoteFileId: remoteFileId ?? this.remoteFileId,
      remoteRevision: remoteRevision ?? this.remoteRevision,
      localRevision: localRevision ?? this.localRevision,
      syncStatus: syncStatus ?? this.syncStatus,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (lastSuccessfulSync.present) {
      map['last_successful_sync'] = Variable<DateTime>(
        lastSuccessfulSync.value,
      );
    }
    if (remoteFileId.present) {
      map['remote_file_id'] = Variable<String>(remoteFileId.value);
    }
    if (remoteRevision.present) {
      map['remote_revision'] = Variable<String>(remoteRevision.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataTableCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('lastSuccessfulSync: $lastSuccessfulSync, ')
          ..write('remoteFileId: $remoteFileId, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PmosScreeningsTable extends PmosScreenings
    with TableInfo<$PmosScreeningsTable, PmosScreening> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PmosScreeningsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answersJsonMeta = const VerificationMeta(
    'answersJson',
  );
  @override
  late final GeneratedColumn<String> answersJson = GeneratedColumn<String>(
    'answers_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultCategoryMeta = const VerificationMeta(
    'resultCategory',
  );
  @override
  late final GeneratedColumn<String> resultCategory = GeneratedColumn<String>(
    'result_category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resultSummaryJsonMeta = const VerificationMeta(
    'resultSummaryJson',
  );
  @override
  late final GeneratedColumn<String> resultSummaryJson =
      GeneratedColumn<String>(
        'result_summary_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    status,
    answersJson,
    resultCategory,
    resultSummaryJson,
    startedAt,
    completedAt,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pmos_screenings';
  @override
  VerificationContext validateIntegrity(
    Insertable<PmosScreening> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('answers_json')) {
      context.handle(
        _answersJsonMeta,
        answersJson.isAcceptableOrUnknown(
          data['answers_json']!,
          _answersJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_answersJsonMeta);
    }
    if (data.containsKey('result_category')) {
      context.handle(
        _resultCategoryMeta,
        resultCategory.isAcceptableOrUnknown(
          data['result_category']!,
          _resultCategoryMeta,
        ),
      );
    }
    if (data.containsKey('result_summary_json')) {
      context.handle(
        _resultSummaryJsonMeta,
        resultSummaryJson.isAcceptableOrUnknown(
          data['result_summary_json']!,
          _resultSummaryJsonMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PmosScreening map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PmosScreening(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      answersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers_json'],
      )!,
      resultCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_category'],
      ),
      resultSummaryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_summary_json'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PmosScreeningsTable createAlias(String alias) {
    return $PmosScreeningsTable(attachedDatabase, alias);
  }
}

class PmosScreening extends DataClass implements Insertable<PmosScreening> {
  final String id;
  final String status;
  final String answersJson;
  final String? resultCategory;
  final String? resultSummaryJson;
  final DateTime startedAt;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PmosScreening({
    required this.id,
    required this.status,
    required this.answersJson,
    this.resultCategory,
    this.resultSummaryJson,
    required this.startedAt,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['status'] = Variable<String>(status);
    map['answers_json'] = Variable<String>(answersJson);
    if (!nullToAbsent || resultCategory != null) {
      map['result_category'] = Variable<String>(resultCategory);
    }
    if (!nullToAbsent || resultSummaryJson != null) {
      map['result_summary_json'] = Variable<String>(resultSummaryJson);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PmosScreeningsCompanion toCompanion(bool nullToAbsent) {
    return PmosScreeningsCompanion(
      id: Value(id),
      status: Value(status),
      answersJson: Value(answersJson),
      resultCategory: resultCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(resultCategory),
      resultSummaryJson: resultSummaryJson == null && nullToAbsent
          ? const Value.absent()
          : Value(resultSummaryJson),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PmosScreening.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PmosScreening(
      id: serializer.fromJson<String>(json['id']),
      status: serializer.fromJson<String>(json['status']),
      answersJson: serializer.fromJson<String>(json['answersJson']),
      resultCategory: serializer.fromJson<String?>(json['resultCategory']),
      resultSummaryJson: serializer.fromJson<String?>(
        json['resultSummaryJson'],
      ),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'status': serializer.toJson<String>(status),
      'answersJson': serializer.toJson<String>(answersJson),
      'resultCategory': serializer.toJson<String?>(resultCategory),
      'resultSummaryJson': serializer.toJson<String?>(resultSummaryJson),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PmosScreening copyWith({
    String? id,
    String? status,
    String? answersJson,
    Value<String?> resultCategory = const Value.absent(),
    Value<String?> resultSummaryJson = const Value.absent(),
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PmosScreening(
    id: id ?? this.id,
    status: status ?? this.status,
    answersJson: answersJson ?? this.answersJson,
    resultCategory: resultCategory.present
        ? resultCategory.value
        : this.resultCategory,
    resultSummaryJson: resultSummaryJson.present
        ? resultSummaryJson.value
        : this.resultSummaryJson,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PmosScreening copyWithCompanion(PmosScreeningsCompanion data) {
    return PmosScreening(
      id: data.id.present ? data.id.value : this.id,
      status: data.status.present ? data.status.value : this.status,
      answersJson: data.answersJson.present
          ? data.answersJson.value
          : this.answersJson,
      resultCategory: data.resultCategory.present
          ? data.resultCategory.value
          : this.resultCategory,
      resultSummaryJson: data.resultSummaryJson.present
          ? data.resultSummaryJson.value
          : this.resultSummaryJson,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PmosScreening(')
          ..write('id: $id, ')
          ..write('status: $status, ')
          ..write('answersJson: $answersJson, ')
          ..write('resultCategory: $resultCategory, ')
          ..write('resultSummaryJson: $resultSummaryJson, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    status,
    answersJson,
    resultCategory,
    resultSummaryJson,
    startedAt,
    completedAt,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PmosScreening &&
          other.id == this.id &&
          other.status == this.status &&
          other.answersJson == this.answersJson &&
          other.resultCategory == this.resultCategory &&
          other.resultSummaryJson == this.resultSummaryJson &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PmosScreeningsCompanion extends UpdateCompanion<PmosScreening> {
  final Value<String> id;
  final Value<String> status;
  final Value<String> answersJson;
  final Value<String?> resultCategory;
  final Value<String?> resultSummaryJson;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PmosScreeningsCompanion({
    this.id = const Value.absent(),
    this.status = const Value.absent(),
    this.answersJson = const Value.absent(),
    this.resultCategory = const Value.absent(),
    this.resultSummaryJson = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PmosScreeningsCompanion.insert({
    required String id,
    required String status,
    required String answersJson,
    this.resultCategory = const Value.absent(),
    this.resultSummaryJson = const Value.absent(),
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       status = Value(status),
       answersJson = Value(answersJson),
       startedAt = Value(startedAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PmosScreening> custom({
    Expression<String>? id,
    Expression<String>? status,
    Expression<String>? answersJson,
    Expression<String>? resultCategory,
    Expression<String>? resultSummaryJson,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (status != null) 'status': status,
      if (answersJson != null) 'answers_json': answersJson,
      if (resultCategory != null) 'result_category': resultCategory,
      if (resultSummaryJson != null) 'result_summary_json': resultSummaryJson,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PmosScreeningsCompanion copyWith({
    Value<String>? id,
    Value<String>? status,
    Value<String>? answersJson,
    Value<String?>? resultCategory,
    Value<String?>? resultSummaryJson,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PmosScreeningsCompanion(
      id: id ?? this.id,
      status: status ?? this.status,
      answersJson: answersJson ?? this.answersJson,
      resultCategory: resultCategory ?? this.resultCategory,
      resultSummaryJson: resultSummaryJson ?? this.resultSummaryJson,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (answersJson.present) {
      map['answers_json'] = Variable<String>(answersJson.value);
    }
    if (resultCategory.present) {
      map['result_category'] = Variable<String>(resultCategory.value);
    }
    if (resultSummaryJson.present) {
      map['result_summary_json'] = Variable<String>(resultSummaryJson.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PmosScreeningsCompanion(')
          ..write('id: $id, ')
          ..write('status: $status, ')
          ..write('answersJson: $answersJson, ')
          ..write('resultCategory: $resultCategory, ')
          ..write('resultSummaryJson: $resultSummaryJson, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ClinicalRecordsTable extends ClinicalRecords
    with TableInfo<$ClinicalRecordsTable, ClinicalRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClinicalRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorPmosDiagnosisMeta =
      const VerificationMeta('priorPmosDiagnosis');
  @override
  late final GeneratedColumn<String> priorPmosDiagnosis =
      GeneratedColumn<String>(
        'prior_pmos_diagnosis',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _diagnosisTerminologyMeta =
      const VerificationMeta('diagnosisTerminology');
  @override
  late final GeneratedColumn<String> diagnosisTerminology =
      GeneratedColumn<String>(
        'diagnosis_terminology',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _diagnosisDateMeta = const VerificationMeta(
    'diagnosisDate',
  );
  @override
  late final GeneratedColumn<String> diagnosisDate = GeneratedColumn<String>(
    'diagnosis_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doctorAssessmentMeta = const VerificationMeta(
    'doctorAssessment',
  );
  @override
  late final GeneratedColumn<String> doctorAssessment = GeneratedColumn<String>(
    'doctor_assessment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ultrasoundFindingsMeta =
      const VerificationMeta('ultrasoundFindings');
  @override
  late final GeneratedColumn<String> ultrasoundFindings =
      GeneratedColumn<String>(
        'ultrasound_findings',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _hormonalTestResultsMeta =
      const VerificationMeta('hormonalTestResults');
  @override
  late final GeneratedColumn<String> hormonalTestResults =
      GeneratedColumn<String>(
        'hormonal_test_results',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _metabolicTestResultsMeta =
      const VerificationMeta('metabolicTestResults');
  @override
  late final GeneratedColumn<String> metabolicTestResults =
      GeneratedColumn<String>(
        'metabolic_test_results',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _medicationHistoryMeta = const VerificationMeta(
    'medicationHistory',
  );
  @override
  late final GeneratedColumn<String> medicationHistory =
      GeneratedColumn<String>(
        'medication_history',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _otherMedicalHistoryMeta =
      const VerificationMeta('otherMedicalHistory');
  @override
  late final GeneratedColumn<String> otherMedicalHistory =
      GeneratedColumn<String>(
        'other_medical_history',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('userEntered'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    priorPmosDiagnosis,
    diagnosisTerminology,
    diagnosisDate,
    doctorAssessment,
    ultrasoundFindings,
    hormonalTestResults,
    metabolicTestResults,
    medicationHistory,
    otherMedicalHistory,
    sourceType,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clinical_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClinicalRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('prior_pmos_diagnosis')) {
      context.handle(
        _priorPmosDiagnosisMeta,
        priorPmosDiagnosis.isAcceptableOrUnknown(
          data['prior_pmos_diagnosis']!,
          _priorPmosDiagnosisMeta,
        ),
      );
    }
    if (data.containsKey('diagnosis_terminology')) {
      context.handle(
        _diagnosisTerminologyMeta,
        diagnosisTerminology.isAcceptableOrUnknown(
          data['diagnosis_terminology']!,
          _diagnosisTerminologyMeta,
        ),
      );
    }
    if (data.containsKey('diagnosis_date')) {
      context.handle(
        _diagnosisDateMeta,
        diagnosisDate.isAcceptableOrUnknown(
          data['diagnosis_date']!,
          _diagnosisDateMeta,
        ),
      );
    }
    if (data.containsKey('doctor_assessment')) {
      context.handle(
        _doctorAssessmentMeta,
        doctorAssessment.isAcceptableOrUnknown(
          data['doctor_assessment']!,
          _doctorAssessmentMeta,
        ),
      );
    }
    if (data.containsKey('ultrasound_findings')) {
      context.handle(
        _ultrasoundFindingsMeta,
        ultrasoundFindings.isAcceptableOrUnknown(
          data['ultrasound_findings']!,
          _ultrasoundFindingsMeta,
        ),
      );
    }
    if (data.containsKey('hormonal_test_results')) {
      context.handle(
        _hormonalTestResultsMeta,
        hormonalTestResults.isAcceptableOrUnknown(
          data['hormonal_test_results']!,
          _hormonalTestResultsMeta,
        ),
      );
    }
    if (data.containsKey('metabolic_test_results')) {
      context.handle(
        _metabolicTestResultsMeta,
        metabolicTestResults.isAcceptableOrUnknown(
          data['metabolic_test_results']!,
          _metabolicTestResultsMeta,
        ),
      );
    }
    if (data.containsKey('medication_history')) {
      context.handle(
        _medicationHistoryMeta,
        medicationHistory.isAcceptableOrUnknown(
          data['medication_history']!,
          _medicationHistoryMeta,
        ),
      );
    }
    if (data.containsKey('other_medical_history')) {
      context.handle(
        _otherMedicalHistoryMeta,
        otherMedicalHistory.isAcceptableOrUnknown(
          data['other_medical_history']!,
          _otherMedicalHistoryMeta,
        ),
      );
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClinicalRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClinicalRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      priorPmosDiagnosis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prior_pmos_diagnosis'],
      ),
      diagnosisTerminology: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagnosis_terminology'],
      ),
      diagnosisDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diagnosis_date'],
      ),
      doctorAssessment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doctor_assessment'],
      ),
      ultrasoundFindings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultrasound_findings'],
      ),
      hormonalTestResults: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hormonal_test_results'],
      ),
      metabolicTestResults: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metabolic_test_results'],
      ),
      medicationHistory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medication_history'],
      ),
      otherMedicalHistory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}other_medical_history'],
      ),
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ClinicalRecordsTable createAlias(String alias) {
    return $ClinicalRecordsTable(attachedDatabase, alias);
  }
}

class ClinicalRecord extends DataClass implements Insertable<ClinicalRecord> {
  final String id;
  final String? priorPmosDiagnosis;
  final String? diagnosisTerminology;
  final String? diagnosisDate;
  final String? doctorAssessment;
  final String? ultrasoundFindings;
  final String? hormonalTestResults;
  final String? metabolicTestResults;
  final String? medicationHistory;
  final String? otherMedicalHistory;
  final String sourceType;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const ClinicalRecord({
    required this.id,
    this.priorPmosDiagnosis,
    this.diagnosisTerminology,
    this.diagnosisDate,
    this.doctorAssessment,
    this.ultrasoundFindings,
    this.hormonalTestResults,
    this.metabolicTestResults,
    this.medicationHistory,
    this.otherMedicalHistory,
    required this.sourceType,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || priorPmosDiagnosis != null) {
      map['prior_pmos_diagnosis'] = Variable<String>(priorPmosDiagnosis);
    }
    if (!nullToAbsent || diagnosisTerminology != null) {
      map['diagnosis_terminology'] = Variable<String>(diagnosisTerminology);
    }
    if (!nullToAbsent || diagnosisDate != null) {
      map['diagnosis_date'] = Variable<String>(diagnosisDate);
    }
    if (!nullToAbsent || doctorAssessment != null) {
      map['doctor_assessment'] = Variable<String>(doctorAssessment);
    }
    if (!nullToAbsent || ultrasoundFindings != null) {
      map['ultrasound_findings'] = Variable<String>(ultrasoundFindings);
    }
    if (!nullToAbsent || hormonalTestResults != null) {
      map['hormonal_test_results'] = Variable<String>(hormonalTestResults);
    }
    if (!nullToAbsent || metabolicTestResults != null) {
      map['metabolic_test_results'] = Variable<String>(metabolicTestResults);
    }
    if (!nullToAbsent || medicationHistory != null) {
      map['medication_history'] = Variable<String>(medicationHistory);
    }
    if (!nullToAbsent || otherMedicalHistory != null) {
      map['other_medical_history'] = Variable<String>(otherMedicalHistory);
    }
    map['source_type'] = Variable<String>(sourceType);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ClinicalRecordsCompanion toCompanion(bool nullToAbsent) {
    return ClinicalRecordsCompanion(
      id: Value(id),
      priorPmosDiagnosis: priorPmosDiagnosis == null && nullToAbsent
          ? const Value.absent()
          : Value(priorPmosDiagnosis),
      diagnosisTerminology: diagnosisTerminology == null && nullToAbsent
          ? const Value.absent()
          : Value(diagnosisTerminology),
      diagnosisDate: diagnosisDate == null && nullToAbsent
          ? const Value.absent()
          : Value(diagnosisDate),
      doctorAssessment: doctorAssessment == null && nullToAbsent
          ? const Value.absent()
          : Value(doctorAssessment),
      ultrasoundFindings: ultrasoundFindings == null && nullToAbsent
          ? const Value.absent()
          : Value(ultrasoundFindings),
      hormonalTestResults: hormonalTestResults == null && nullToAbsent
          ? const Value.absent()
          : Value(hormonalTestResults),
      metabolicTestResults: metabolicTestResults == null && nullToAbsent
          ? const Value.absent()
          : Value(metabolicTestResults),
      medicationHistory: medicationHistory == null && nullToAbsent
          ? const Value.absent()
          : Value(medicationHistory),
      otherMedicalHistory: otherMedicalHistory == null && nullToAbsent
          ? const Value.absent()
          : Value(otherMedicalHistory),
      sourceType: Value(sourceType),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ClinicalRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClinicalRecord(
      id: serializer.fromJson<String>(json['id']),
      priorPmosDiagnosis: serializer.fromJson<String?>(
        json['priorPmosDiagnosis'],
      ),
      diagnosisTerminology: serializer.fromJson<String?>(
        json['diagnosisTerminology'],
      ),
      diagnosisDate: serializer.fromJson<String?>(json['diagnosisDate']),
      doctorAssessment: serializer.fromJson<String?>(json['doctorAssessment']),
      ultrasoundFindings: serializer.fromJson<String?>(
        json['ultrasoundFindings'],
      ),
      hormonalTestResults: serializer.fromJson<String?>(
        json['hormonalTestResults'],
      ),
      metabolicTestResults: serializer.fromJson<String?>(
        json['metabolicTestResults'],
      ),
      medicationHistory: serializer.fromJson<String?>(
        json['medicationHistory'],
      ),
      otherMedicalHistory: serializer.fromJson<String?>(
        json['otherMedicalHistory'],
      ),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'priorPmosDiagnosis': serializer.toJson<String?>(priorPmosDiagnosis),
      'diagnosisTerminology': serializer.toJson<String?>(diagnosisTerminology),
      'diagnosisDate': serializer.toJson<String?>(diagnosisDate),
      'doctorAssessment': serializer.toJson<String?>(doctorAssessment),
      'ultrasoundFindings': serializer.toJson<String?>(ultrasoundFindings),
      'hormonalTestResults': serializer.toJson<String?>(hormonalTestResults),
      'metabolicTestResults': serializer.toJson<String?>(metabolicTestResults),
      'medicationHistory': serializer.toJson<String?>(medicationHistory),
      'otherMedicalHistory': serializer.toJson<String?>(otherMedicalHistory),
      'sourceType': serializer.toJson<String>(sourceType),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  ClinicalRecord copyWith({
    String? id,
    Value<String?> priorPmosDiagnosis = const Value.absent(),
    Value<String?> diagnosisTerminology = const Value.absent(),
    Value<String?> diagnosisDate = const Value.absent(),
    Value<String?> doctorAssessment = const Value.absent(),
    Value<String?> ultrasoundFindings = const Value.absent(),
    Value<String?> hormonalTestResults = const Value.absent(),
    Value<String?> metabolicTestResults = const Value.absent(),
    Value<String?> medicationHistory = const Value.absent(),
    Value<String?> otherMedicalHistory = const Value.absent(),
    String? sourceType,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => ClinicalRecord(
    id: id ?? this.id,
    priorPmosDiagnosis: priorPmosDiagnosis.present
        ? priorPmosDiagnosis.value
        : this.priorPmosDiagnosis,
    diagnosisTerminology: diagnosisTerminology.present
        ? diagnosisTerminology.value
        : this.diagnosisTerminology,
    diagnosisDate: diagnosisDate.present
        ? diagnosisDate.value
        : this.diagnosisDate,
    doctorAssessment: doctorAssessment.present
        ? doctorAssessment.value
        : this.doctorAssessment,
    ultrasoundFindings: ultrasoundFindings.present
        ? ultrasoundFindings.value
        : this.ultrasoundFindings,
    hormonalTestResults: hormonalTestResults.present
        ? hormonalTestResults.value
        : this.hormonalTestResults,
    metabolicTestResults: metabolicTestResults.present
        ? metabolicTestResults.value
        : this.metabolicTestResults,
    medicationHistory: medicationHistory.present
        ? medicationHistory.value
        : this.medicationHistory,
    otherMedicalHistory: otherMedicalHistory.present
        ? otherMedicalHistory.value
        : this.otherMedicalHistory,
    sourceType: sourceType ?? this.sourceType,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ClinicalRecord copyWithCompanion(ClinicalRecordsCompanion data) {
    return ClinicalRecord(
      id: data.id.present ? data.id.value : this.id,
      priorPmosDiagnosis: data.priorPmosDiagnosis.present
          ? data.priorPmosDiagnosis.value
          : this.priorPmosDiagnosis,
      diagnosisTerminology: data.diagnosisTerminology.present
          ? data.diagnosisTerminology.value
          : this.diagnosisTerminology,
      diagnosisDate: data.diagnosisDate.present
          ? data.diagnosisDate.value
          : this.diagnosisDate,
      doctorAssessment: data.doctorAssessment.present
          ? data.doctorAssessment.value
          : this.doctorAssessment,
      ultrasoundFindings: data.ultrasoundFindings.present
          ? data.ultrasoundFindings.value
          : this.ultrasoundFindings,
      hormonalTestResults: data.hormonalTestResults.present
          ? data.hormonalTestResults.value
          : this.hormonalTestResults,
      metabolicTestResults: data.metabolicTestResults.present
          ? data.metabolicTestResults.value
          : this.metabolicTestResults,
      medicationHistory: data.medicationHistory.present
          ? data.medicationHistory.value
          : this.medicationHistory,
      otherMedicalHistory: data.otherMedicalHistory.present
          ? data.otherMedicalHistory.value
          : this.otherMedicalHistory,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClinicalRecord(')
          ..write('id: $id, ')
          ..write('priorPmosDiagnosis: $priorPmosDiagnosis, ')
          ..write('diagnosisTerminology: $diagnosisTerminology, ')
          ..write('diagnosisDate: $diagnosisDate, ')
          ..write('doctorAssessment: $doctorAssessment, ')
          ..write('ultrasoundFindings: $ultrasoundFindings, ')
          ..write('hormonalTestResults: $hormonalTestResults, ')
          ..write('metabolicTestResults: $metabolicTestResults, ')
          ..write('medicationHistory: $medicationHistory, ')
          ..write('otherMedicalHistory: $otherMedicalHistory, ')
          ..write('sourceType: $sourceType, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    priorPmosDiagnosis,
    diagnosisTerminology,
    diagnosisDate,
    doctorAssessment,
    ultrasoundFindings,
    hormonalTestResults,
    metabolicTestResults,
    medicationHistory,
    otherMedicalHistory,
    sourceType,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClinicalRecord &&
          other.id == this.id &&
          other.priorPmosDiagnosis == this.priorPmosDiagnosis &&
          other.diagnosisTerminology == this.diagnosisTerminology &&
          other.diagnosisDate == this.diagnosisDate &&
          other.doctorAssessment == this.doctorAssessment &&
          other.ultrasoundFindings == this.ultrasoundFindings &&
          other.hormonalTestResults == this.hormonalTestResults &&
          other.metabolicTestResults == this.metabolicTestResults &&
          other.medicationHistory == this.medicationHistory &&
          other.otherMedicalHistory == this.otherMedicalHistory &&
          other.sourceType == this.sourceType &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ClinicalRecordsCompanion extends UpdateCompanion<ClinicalRecord> {
  final Value<String> id;
  final Value<String?> priorPmosDiagnosis;
  final Value<String?> diagnosisTerminology;
  final Value<String?> diagnosisDate;
  final Value<String?> doctorAssessment;
  final Value<String?> ultrasoundFindings;
  final Value<String?> hormonalTestResults;
  final Value<String?> metabolicTestResults;
  final Value<String?> medicationHistory;
  final Value<String?> otherMedicalHistory;
  final Value<String> sourceType;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ClinicalRecordsCompanion({
    this.id = const Value.absent(),
    this.priorPmosDiagnosis = const Value.absent(),
    this.diagnosisTerminology = const Value.absent(),
    this.diagnosisDate = const Value.absent(),
    this.doctorAssessment = const Value.absent(),
    this.ultrasoundFindings = const Value.absent(),
    this.hormonalTestResults = const Value.absent(),
    this.metabolicTestResults = const Value.absent(),
    this.medicationHistory = const Value.absent(),
    this.otherMedicalHistory = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClinicalRecordsCompanion.insert({
    required String id,
    this.priorPmosDiagnosis = const Value.absent(),
    this.diagnosisTerminology = const Value.absent(),
    this.diagnosisDate = const Value.absent(),
    this.doctorAssessment = const Value.absent(),
    this.ultrasoundFindings = const Value.absent(),
    this.hormonalTestResults = const Value.absent(),
    this.metabolicTestResults = const Value.absent(),
    this.medicationHistory = const Value.absent(),
    this.otherMedicalHistory = const Value.absent(),
    this.sourceType = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ClinicalRecord> custom({
    Expression<String>? id,
    Expression<String>? priorPmosDiagnosis,
    Expression<String>? diagnosisTerminology,
    Expression<String>? diagnosisDate,
    Expression<String>? doctorAssessment,
    Expression<String>? ultrasoundFindings,
    Expression<String>? hormonalTestResults,
    Expression<String>? metabolicTestResults,
    Expression<String>? medicationHistory,
    Expression<String>? otherMedicalHistory,
    Expression<String>? sourceType,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (priorPmosDiagnosis != null)
        'prior_pmos_diagnosis': priorPmosDiagnosis,
      if (diagnosisTerminology != null)
        'diagnosis_terminology': diagnosisTerminology,
      if (diagnosisDate != null) 'diagnosis_date': diagnosisDate,
      if (doctorAssessment != null) 'doctor_assessment': doctorAssessment,
      if (ultrasoundFindings != null) 'ultrasound_findings': ultrasoundFindings,
      if (hormonalTestResults != null)
        'hormonal_test_results': hormonalTestResults,
      if (metabolicTestResults != null)
        'metabolic_test_results': metabolicTestResults,
      if (medicationHistory != null) 'medication_history': medicationHistory,
      if (otherMedicalHistory != null)
        'other_medical_history': otherMedicalHistory,
      if (sourceType != null) 'source_type': sourceType,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClinicalRecordsCompanion copyWith({
    Value<String>? id,
    Value<String?>? priorPmosDiagnosis,
    Value<String?>? diagnosisTerminology,
    Value<String?>? diagnosisDate,
    Value<String?>? doctorAssessment,
    Value<String?>? ultrasoundFindings,
    Value<String?>? hormonalTestResults,
    Value<String?>? metabolicTestResults,
    Value<String?>? medicationHistory,
    Value<String?>? otherMedicalHistory,
    Value<String>? sourceType,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ClinicalRecordsCompanion(
      id: id ?? this.id,
      priorPmosDiagnosis: priorPmosDiagnosis ?? this.priorPmosDiagnosis,
      diagnosisTerminology: diagnosisTerminology ?? this.diagnosisTerminology,
      diagnosisDate: diagnosisDate ?? this.diagnosisDate,
      doctorAssessment: doctorAssessment ?? this.doctorAssessment,
      ultrasoundFindings: ultrasoundFindings ?? this.ultrasoundFindings,
      hormonalTestResults: hormonalTestResults ?? this.hormonalTestResults,
      metabolicTestResults: metabolicTestResults ?? this.metabolicTestResults,
      medicationHistory: medicationHistory ?? this.medicationHistory,
      otherMedicalHistory: otherMedicalHistory ?? this.otherMedicalHistory,
      sourceType: sourceType ?? this.sourceType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (priorPmosDiagnosis.present) {
      map['prior_pmos_diagnosis'] = Variable<String>(priorPmosDiagnosis.value);
    }
    if (diagnosisTerminology.present) {
      map['diagnosis_terminology'] = Variable<String>(
        diagnosisTerminology.value,
      );
    }
    if (diagnosisDate.present) {
      map['diagnosis_date'] = Variable<String>(diagnosisDate.value);
    }
    if (doctorAssessment.present) {
      map['doctor_assessment'] = Variable<String>(doctorAssessment.value);
    }
    if (ultrasoundFindings.present) {
      map['ultrasound_findings'] = Variable<String>(ultrasoundFindings.value);
    }
    if (hormonalTestResults.present) {
      map['hormonal_test_results'] = Variable<String>(
        hormonalTestResults.value,
      );
    }
    if (metabolicTestResults.present) {
      map['metabolic_test_results'] = Variable<String>(
        metabolicTestResults.value,
      );
    }
    if (medicationHistory.present) {
      map['medication_history'] = Variable<String>(medicationHistory.value);
    }
    if (otherMedicalHistory.present) {
      map['other_medical_history'] = Variable<String>(
        otherMedicalHistory.value,
      );
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClinicalRecordsCompanion(')
          ..write('id: $id, ')
          ..write('priorPmosDiagnosis: $priorPmosDiagnosis, ')
          ..write('diagnosisTerminology: $diagnosisTerminology, ')
          ..write('diagnosisDate: $diagnosisDate, ')
          ..write('doctorAssessment: $doctorAssessment, ')
          ..write('ultrasoundFindings: $ultrasoundFindings, ')
          ..write('hormonalTestResults: $hormonalTestResults, ')
          ..write('metabolicTestResults: $metabolicTestResults, ')
          ..write('medicationHistory: $medicationHistory, ')
          ..write('otherMedicalHistory: $otherMedicalHistory, ')
          ..write('sourceType: $sourceType, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PmosClinicalAssessmentsTable extends PmosClinicalAssessments
    with TableInfo<$PmosClinicalAssessmentsTable, PmosClinicalAssessment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PmosClinicalAssessmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _physicalAssessmentsJsonMeta =
      const VerificationMeta('physicalAssessmentsJson');
  @override
  late final GeneratedColumn<String> physicalAssessmentsJson =
      GeneratedColumn<String>(
        'physical_assessments_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _labTestsJsonMeta = const VerificationMeta(
    'labTestsJson',
  );
  @override
  late final GeneratedColumn<String> labTestsJson = GeneratedColumn<String>(
    'lab_tests_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _ultrasoundExamDateMeta =
      const VerificationMeta('ultrasoundExamDate');
  @override
  late final GeneratedColumn<String> ultrasoundExamDate =
      GeneratedColumn<String>(
        'ultrasound_exam_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ultrasoundMorphologyAssessedMeta =
      const VerificationMeta('ultrasoundMorphologyAssessed');
  @override
  late final GeneratedColumn<bool> ultrasoundMorphologyAssessed =
      GeneratedColumn<bool>(
        'ultrasound_morphology_assessed',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("ultrasound_morphology_assessed" IN (0, 1))',
        ),
      );
  static const VerificationMeta _ultrasoundFindingsMeta =
      const VerificationMeta('ultrasoundFindings');
  @override
  late final GeneratedColumn<String> ultrasoundFindings =
      GeneratedColumn<String>(
        'ultrasound_findings',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ultrasoundMeasurementsMeta =
      const VerificationMeta('ultrasoundMeasurements');
  @override
  late final GeneratedColumn<String> ultrasoundMeasurements =
      GeneratedColumn<String>(
        'ultrasound_measurements',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _amhTestDateMeta = const VerificationMeta(
    'amhTestDate',
  );
  @override
  late final GeneratedColumn<String> amhTestDate = GeneratedColumn<String>(
    'amh_test_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amhResultValueMeta = const VerificationMeta(
    'amhResultValue',
  );
  @override
  late final GeneratedColumn<String> amhResultValue = GeneratedColumn<String>(
    'amh_result_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amhUnitMeta = const VerificationMeta(
    'amhUnit',
  );
  @override
  late final GeneratedColumn<String> amhUnit = GeneratedColumn<String>(
    'amh_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amhReferenceInfoMeta = const VerificationMeta(
    'amhReferenceInfo',
  );
  @override
  late final GeneratedColumn<String> amhReferenceInfo = GeneratedColumn<String>(
    'amh_reference_info',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    physicalAssessmentsJson,
    labTestsJson,
    ultrasoundExamDate,
    ultrasoundMorphologyAssessed,
    ultrasoundFindings,
    ultrasoundMeasurements,
    amhTestDate,
    amhResultValue,
    amhUnit,
    amhReferenceInfo,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pmos_clinical_assessments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PmosClinicalAssessment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('physical_assessments_json')) {
      context.handle(
        _physicalAssessmentsJsonMeta,
        physicalAssessmentsJson.isAcceptableOrUnknown(
          data['physical_assessments_json']!,
          _physicalAssessmentsJsonMeta,
        ),
      );
    }
    if (data.containsKey('lab_tests_json')) {
      context.handle(
        _labTestsJsonMeta,
        labTestsJson.isAcceptableOrUnknown(
          data['lab_tests_json']!,
          _labTestsJsonMeta,
        ),
      );
    }
    if (data.containsKey('ultrasound_exam_date')) {
      context.handle(
        _ultrasoundExamDateMeta,
        ultrasoundExamDate.isAcceptableOrUnknown(
          data['ultrasound_exam_date']!,
          _ultrasoundExamDateMeta,
        ),
      );
    }
    if (data.containsKey('ultrasound_morphology_assessed')) {
      context.handle(
        _ultrasoundMorphologyAssessedMeta,
        ultrasoundMorphologyAssessed.isAcceptableOrUnknown(
          data['ultrasound_morphology_assessed']!,
          _ultrasoundMorphologyAssessedMeta,
        ),
      );
    }
    if (data.containsKey('ultrasound_findings')) {
      context.handle(
        _ultrasoundFindingsMeta,
        ultrasoundFindings.isAcceptableOrUnknown(
          data['ultrasound_findings']!,
          _ultrasoundFindingsMeta,
        ),
      );
    }
    if (data.containsKey('ultrasound_measurements')) {
      context.handle(
        _ultrasoundMeasurementsMeta,
        ultrasoundMeasurements.isAcceptableOrUnknown(
          data['ultrasound_measurements']!,
          _ultrasoundMeasurementsMeta,
        ),
      );
    }
    if (data.containsKey('amh_test_date')) {
      context.handle(
        _amhTestDateMeta,
        amhTestDate.isAcceptableOrUnknown(
          data['amh_test_date']!,
          _amhTestDateMeta,
        ),
      );
    }
    if (data.containsKey('amh_result_value')) {
      context.handle(
        _amhResultValueMeta,
        amhResultValue.isAcceptableOrUnknown(
          data['amh_result_value']!,
          _amhResultValueMeta,
        ),
      );
    }
    if (data.containsKey('amh_unit')) {
      context.handle(
        _amhUnitMeta,
        amhUnit.isAcceptableOrUnknown(data['amh_unit']!, _amhUnitMeta),
      );
    }
    if (data.containsKey('amh_reference_info')) {
      context.handle(
        _amhReferenceInfoMeta,
        amhReferenceInfo.isAcceptableOrUnknown(
          data['amh_reference_info']!,
          _amhReferenceInfoMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PmosClinicalAssessment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PmosClinicalAssessment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      physicalAssessmentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}physical_assessments_json'],
      )!,
      labTestsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lab_tests_json'],
      )!,
      ultrasoundExamDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultrasound_exam_date'],
      ),
      ultrasoundMorphologyAssessed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ultrasound_morphology_assessed'],
      ),
      ultrasoundFindings: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultrasound_findings'],
      ),
      ultrasoundMeasurements: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultrasound_measurements'],
      ),
      amhTestDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amh_test_date'],
      ),
      amhResultValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amh_result_value'],
      ),
      amhUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amh_unit'],
      ),
      amhReferenceInfo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amh_reference_info'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PmosClinicalAssessmentsTable createAlias(String alias) {
    return $PmosClinicalAssessmentsTable(attachedDatabase, alias);
  }
}

class PmosClinicalAssessment extends DataClass
    implements Insertable<PmosClinicalAssessment> {
  final String id;
  final String physicalAssessmentsJson;
  final String labTestsJson;
  final String? ultrasoundExamDate;
  final bool? ultrasoundMorphologyAssessed;
  final String? ultrasoundFindings;
  final String? ultrasoundMeasurements;
  final String? amhTestDate;
  final String? amhResultValue;
  final String? amhUnit;
  final String? amhReferenceInfo;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PmosClinicalAssessment({
    required this.id,
    required this.physicalAssessmentsJson,
    required this.labTestsJson,
    this.ultrasoundExamDate,
    this.ultrasoundMorphologyAssessed,
    this.ultrasoundFindings,
    this.ultrasoundMeasurements,
    this.amhTestDate,
    this.amhResultValue,
    this.amhUnit,
    this.amhReferenceInfo,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['physical_assessments_json'] = Variable<String>(
      physicalAssessmentsJson,
    );
    map['lab_tests_json'] = Variable<String>(labTestsJson);
    if (!nullToAbsent || ultrasoundExamDate != null) {
      map['ultrasound_exam_date'] = Variable<String>(ultrasoundExamDate);
    }
    if (!nullToAbsent || ultrasoundMorphologyAssessed != null) {
      map['ultrasound_morphology_assessed'] = Variable<bool>(
        ultrasoundMorphologyAssessed,
      );
    }
    if (!nullToAbsent || ultrasoundFindings != null) {
      map['ultrasound_findings'] = Variable<String>(ultrasoundFindings);
    }
    if (!nullToAbsent || ultrasoundMeasurements != null) {
      map['ultrasound_measurements'] = Variable<String>(ultrasoundMeasurements);
    }
    if (!nullToAbsent || amhTestDate != null) {
      map['amh_test_date'] = Variable<String>(amhTestDate);
    }
    if (!nullToAbsent || amhResultValue != null) {
      map['amh_result_value'] = Variable<String>(amhResultValue);
    }
    if (!nullToAbsent || amhUnit != null) {
      map['amh_unit'] = Variable<String>(amhUnit);
    }
    if (!nullToAbsent || amhReferenceInfo != null) {
      map['amh_reference_info'] = Variable<String>(amhReferenceInfo);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PmosClinicalAssessmentsCompanion toCompanion(bool nullToAbsent) {
    return PmosClinicalAssessmentsCompanion(
      id: Value(id),
      physicalAssessmentsJson: Value(physicalAssessmentsJson),
      labTestsJson: Value(labTestsJson),
      ultrasoundExamDate: ultrasoundExamDate == null && nullToAbsent
          ? const Value.absent()
          : Value(ultrasoundExamDate),
      ultrasoundMorphologyAssessed:
          ultrasoundMorphologyAssessed == null && nullToAbsent
          ? const Value.absent()
          : Value(ultrasoundMorphologyAssessed),
      ultrasoundFindings: ultrasoundFindings == null && nullToAbsent
          ? const Value.absent()
          : Value(ultrasoundFindings),
      ultrasoundMeasurements: ultrasoundMeasurements == null && nullToAbsent
          ? const Value.absent()
          : Value(ultrasoundMeasurements),
      amhTestDate: amhTestDate == null && nullToAbsent
          ? const Value.absent()
          : Value(amhTestDate),
      amhResultValue: amhResultValue == null && nullToAbsent
          ? const Value.absent()
          : Value(amhResultValue),
      amhUnit: amhUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(amhUnit),
      amhReferenceInfo: amhReferenceInfo == null && nullToAbsent
          ? const Value.absent()
          : Value(amhReferenceInfo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PmosClinicalAssessment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PmosClinicalAssessment(
      id: serializer.fromJson<String>(json['id']),
      physicalAssessmentsJson: serializer.fromJson<String>(
        json['physicalAssessmentsJson'],
      ),
      labTestsJson: serializer.fromJson<String>(json['labTestsJson']),
      ultrasoundExamDate: serializer.fromJson<String?>(
        json['ultrasoundExamDate'],
      ),
      ultrasoundMorphologyAssessed: serializer.fromJson<bool?>(
        json['ultrasoundMorphologyAssessed'],
      ),
      ultrasoundFindings: serializer.fromJson<String?>(
        json['ultrasoundFindings'],
      ),
      ultrasoundMeasurements: serializer.fromJson<String?>(
        json['ultrasoundMeasurements'],
      ),
      amhTestDate: serializer.fromJson<String?>(json['amhTestDate']),
      amhResultValue: serializer.fromJson<String?>(json['amhResultValue']),
      amhUnit: serializer.fromJson<String?>(json['amhUnit']),
      amhReferenceInfo: serializer.fromJson<String?>(json['amhReferenceInfo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'physicalAssessmentsJson': serializer.toJson<String>(
        physicalAssessmentsJson,
      ),
      'labTestsJson': serializer.toJson<String>(labTestsJson),
      'ultrasoundExamDate': serializer.toJson<String?>(ultrasoundExamDate),
      'ultrasoundMorphologyAssessed': serializer.toJson<bool?>(
        ultrasoundMorphologyAssessed,
      ),
      'ultrasoundFindings': serializer.toJson<String?>(ultrasoundFindings),
      'ultrasoundMeasurements': serializer.toJson<String?>(
        ultrasoundMeasurements,
      ),
      'amhTestDate': serializer.toJson<String?>(amhTestDate),
      'amhResultValue': serializer.toJson<String?>(amhResultValue),
      'amhUnit': serializer.toJson<String?>(amhUnit),
      'amhReferenceInfo': serializer.toJson<String?>(amhReferenceInfo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PmosClinicalAssessment copyWith({
    String? id,
    String? physicalAssessmentsJson,
    String? labTestsJson,
    Value<String?> ultrasoundExamDate = const Value.absent(),
    Value<bool?> ultrasoundMorphologyAssessed = const Value.absent(),
    Value<String?> ultrasoundFindings = const Value.absent(),
    Value<String?> ultrasoundMeasurements = const Value.absent(),
    Value<String?> amhTestDate = const Value.absent(),
    Value<String?> amhResultValue = const Value.absent(),
    Value<String?> amhUnit = const Value.absent(),
    Value<String?> amhReferenceInfo = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PmosClinicalAssessment(
    id: id ?? this.id,
    physicalAssessmentsJson:
        physicalAssessmentsJson ?? this.physicalAssessmentsJson,
    labTestsJson: labTestsJson ?? this.labTestsJson,
    ultrasoundExamDate: ultrasoundExamDate.present
        ? ultrasoundExamDate.value
        : this.ultrasoundExamDate,
    ultrasoundMorphologyAssessed: ultrasoundMorphologyAssessed.present
        ? ultrasoundMorphologyAssessed.value
        : this.ultrasoundMorphologyAssessed,
    ultrasoundFindings: ultrasoundFindings.present
        ? ultrasoundFindings.value
        : this.ultrasoundFindings,
    ultrasoundMeasurements: ultrasoundMeasurements.present
        ? ultrasoundMeasurements.value
        : this.ultrasoundMeasurements,
    amhTestDate: amhTestDate.present ? amhTestDate.value : this.amhTestDate,
    amhResultValue: amhResultValue.present
        ? amhResultValue.value
        : this.amhResultValue,
    amhUnit: amhUnit.present ? amhUnit.value : this.amhUnit,
    amhReferenceInfo: amhReferenceInfo.present
        ? amhReferenceInfo.value
        : this.amhReferenceInfo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PmosClinicalAssessment copyWithCompanion(
    PmosClinicalAssessmentsCompanion data,
  ) {
    return PmosClinicalAssessment(
      id: data.id.present ? data.id.value : this.id,
      physicalAssessmentsJson: data.physicalAssessmentsJson.present
          ? data.physicalAssessmentsJson.value
          : this.physicalAssessmentsJson,
      labTestsJson: data.labTestsJson.present
          ? data.labTestsJson.value
          : this.labTestsJson,
      ultrasoundExamDate: data.ultrasoundExamDate.present
          ? data.ultrasoundExamDate.value
          : this.ultrasoundExamDate,
      ultrasoundMorphologyAssessed: data.ultrasoundMorphologyAssessed.present
          ? data.ultrasoundMorphologyAssessed.value
          : this.ultrasoundMorphologyAssessed,
      ultrasoundFindings: data.ultrasoundFindings.present
          ? data.ultrasoundFindings.value
          : this.ultrasoundFindings,
      ultrasoundMeasurements: data.ultrasoundMeasurements.present
          ? data.ultrasoundMeasurements.value
          : this.ultrasoundMeasurements,
      amhTestDate: data.amhTestDate.present
          ? data.amhTestDate.value
          : this.amhTestDate,
      amhResultValue: data.amhResultValue.present
          ? data.amhResultValue.value
          : this.amhResultValue,
      amhUnit: data.amhUnit.present ? data.amhUnit.value : this.amhUnit,
      amhReferenceInfo: data.amhReferenceInfo.present
          ? data.amhReferenceInfo.value
          : this.amhReferenceInfo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PmosClinicalAssessment(')
          ..write('id: $id, ')
          ..write('physicalAssessmentsJson: $physicalAssessmentsJson, ')
          ..write('labTestsJson: $labTestsJson, ')
          ..write('ultrasoundExamDate: $ultrasoundExamDate, ')
          ..write(
            'ultrasoundMorphologyAssessed: $ultrasoundMorphologyAssessed, ',
          )
          ..write('ultrasoundFindings: $ultrasoundFindings, ')
          ..write('ultrasoundMeasurements: $ultrasoundMeasurements, ')
          ..write('amhTestDate: $amhTestDate, ')
          ..write('amhResultValue: $amhResultValue, ')
          ..write('amhUnit: $amhUnit, ')
          ..write('amhReferenceInfo: $amhReferenceInfo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    physicalAssessmentsJson,
    labTestsJson,
    ultrasoundExamDate,
    ultrasoundMorphologyAssessed,
    ultrasoundFindings,
    ultrasoundMeasurements,
    amhTestDate,
    amhResultValue,
    amhUnit,
    amhReferenceInfo,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PmosClinicalAssessment &&
          other.id == this.id &&
          other.physicalAssessmentsJson == this.physicalAssessmentsJson &&
          other.labTestsJson == this.labTestsJson &&
          other.ultrasoundExamDate == this.ultrasoundExamDate &&
          other.ultrasoundMorphologyAssessed ==
              this.ultrasoundMorphologyAssessed &&
          other.ultrasoundFindings == this.ultrasoundFindings &&
          other.ultrasoundMeasurements == this.ultrasoundMeasurements &&
          other.amhTestDate == this.amhTestDate &&
          other.amhResultValue == this.amhResultValue &&
          other.amhUnit == this.amhUnit &&
          other.amhReferenceInfo == this.amhReferenceInfo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PmosClinicalAssessmentsCompanion
    extends UpdateCompanion<PmosClinicalAssessment> {
  final Value<String> id;
  final Value<String> physicalAssessmentsJson;
  final Value<String> labTestsJson;
  final Value<String?> ultrasoundExamDate;
  final Value<bool?> ultrasoundMorphologyAssessed;
  final Value<String?> ultrasoundFindings;
  final Value<String?> ultrasoundMeasurements;
  final Value<String?> amhTestDate;
  final Value<String?> amhResultValue;
  final Value<String?> amhUnit;
  final Value<String?> amhReferenceInfo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PmosClinicalAssessmentsCompanion({
    this.id = const Value.absent(),
    this.physicalAssessmentsJson = const Value.absent(),
    this.labTestsJson = const Value.absent(),
    this.ultrasoundExamDate = const Value.absent(),
    this.ultrasoundMorphologyAssessed = const Value.absent(),
    this.ultrasoundFindings = const Value.absent(),
    this.ultrasoundMeasurements = const Value.absent(),
    this.amhTestDate = const Value.absent(),
    this.amhResultValue = const Value.absent(),
    this.amhUnit = const Value.absent(),
    this.amhReferenceInfo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PmosClinicalAssessmentsCompanion.insert({
    required String id,
    this.physicalAssessmentsJson = const Value.absent(),
    this.labTestsJson = const Value.absent(),
    this.ultrasoundExamDate = const Value.absent(),
    this.ultrasoundMorphologyAssessed = const Value.absent(),
    this.ultrasoundFindings = const Value.absent(),
    this.ultrasoundMeasurements = const Value.absent(),
    this.amhTestDate = const Value.absent(),
    this.amhResultValue = const Value.absent(),
    this.amhUnit = const Value.absent(),
    this.amhReferenceInfo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PmosClinicalAssessment> custom({
    Expression<String>? id,
    Expression<String>? physicalAssessmentsJson,
    Expression<String>? labTestsJson,
    Expression<String>? ultrasoundExamDate,
    Expression<bool>? ultrasoundMorphologyAssessed,
    Expression<String>? ultrasoundFindings,
    Expression<String>? ultrasoundMeasurements,
    Expression<String>? amhTestDate,
    Expression<String>? amhResultValue,
    Expression<String>? amhUnit,
    Expression<String>? amhReferenceInfo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (physicalAssessmentsJson != null)
        'physical_assessments_json': physicalAssessmentsJson,
      if (labTestsJson != null) 'lab_tests_json': labTestsJson,
      if (ultrasoundExamDate != null)
        'ultrasound_exam_date': ultrasoundExamDate,
      if (ultrasoundMorphologyAssessed != null)
        'ultrasound_morphology_assessed': ultrasoundMorphologyAssessed,
      if (ultrasoundFindings != null) 'ultrasound_findings': ultrasoundFindings,
      if (ultrasoundMeasurements != null)
        'ultrasound_measurements': ultrasoundMeasurements,
      if (amhTestDate != null) 'amh_test_date': amhTestDate,
      if (amhResultValue != null) 'amh_result_value': amhResultValue,
      if (amhUnit != null) 'amh_unit': amhUnit,
      if (amhReferenceInfo != null) 'amh_reference_info': amhReferenceInfo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PmosClinicalAssessmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? physicalAssessmentsJson,
    Value<String>? labTestsJson,
    Value<String?>? ultrasoundExamDate,
    Value<bool?>? ultrasoundMorphologyAssessed,
    Value<String?>? ultrasoundFindings,
    Value<String?>? ultrasoundMeasurements,
    Value<String?>? amhTestDate,
    Value<String?>? amhResultValue,
    Value<String?>? amhUnit,
    Value<String?>? amhReferenceInfo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PmosClinicalAssessmentsCompanion(
      id: id ?? this.id,
      physicalAssessmentsJson:
          physicalAssessmentsJson ?? this.physicalAssessmentsJson,
      labTestsJson: labTestsJson ?? this.labTestsJson,
      ultrasoundExamDate: ultrasoundExamDate ?? this.ultrasoundExamDate,
      ultrasoundMorphologyAssessed:
          ultrasoundMorphologyAssessed ?? this.ultrasoundMorphologyAssessed,
      ultrasoundFindings: ultrasoundFindings ?? this.ultrasoundFindings,
      ultrasoundMeasurements:
          ultrasoundMeasurements ?? this.ultrasoundMeasurements,
      amhTestDate: amhTestDate ?? this.amhTestDate,
      amhResultValue: amhResultValue ?? this.amhResultValue,
      amhUnit: amhUnit ?? this.amhUnit,
      amhReferenceInfo: amhReferenceInfo ?? this.amhReferenceInfo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (physicalAssessmentsJson.present) {
      map['physical_assessments_json'] = Variable<String>(
        physicalAssessmentsJson.value,
      );
    }
    if (labTestsJson.present) {
      map['lab_tests_json'] = Variable<String>(labTestsJson.value);
    }
    if (ultrasoundExamDate.present) {
      map['ultrasound_exam_date'] = Variable<String>(ultrasoundExamDate.value);
    }
    if (ultrasoundMorphologyAssessed.present) {
      map['ultrasound_morphology_assessed'] = Variable<bool>(
        ultrasoundMorphologyAssessed.value,
      );
    }
    if (ultrasoundFindings.present) {
      map['ultrasound_findings'] = Variable<String>(ultrasoundFindings.value);
    }
    if (ultrasoundMeasurements.present) {
      map['ultrasound_measurements'] = Variable<String>(
        ultrasoundMeasurements.value,
      );
    }
    if (amhTestDate.present) {
      map['amh_test_date'] = Variable<String>(amhTestDate.value);
    }
    if (amhResultValue.present) {
      map['amh_result_value'] = Variable<String>(amhResultValue.value);
    }
    if (amhUnit.present) {
      map['amh_unit'] = Variable<String>(amhUnit.value);
    }
    if (amhReferenceInfo.present) {
      map['amh_reference_info'] = Variable<String>(amhReferenceInfo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PmosClinicalAssessmentsCompanion(')
          ..write('id: $id, ')
          ..write('physicalAssessmentsJson: $physicalAssessmentsJson, ')
          ..write('labTestsJson: $labTestsJson, ')
          ..write('ultrasoundExamDate: $ultrasoundExamDate, ')
          ..write(
            'ultrasoundMorphologyAssessed: $ultrasoundMorphologyAssessed, ',
          )
          ..write('ultrasoundFindings: $ultrasoundFindings, ')
          ..write('ultrasoundMeasurements: $ultrasoundMeasurements, ')
          ..write('amhTestDate: $amhTestDate, ')
          ..write('amhResultValue: $amhResultValue, ')
          ..write('amhUnit: $amhUnit, ')
          ..write('amhReferenceInfo: $amhReferenceInfo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResearchConsentRecordsTable extends ResearchConsentRecords
    with TableInfo<$ResearchConsentRecordsTable, ResearchConsentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResearchConsentRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isConsentedMeta = const VerificationMeta(
    'isConsented',
  );
  @override
  late final GeneratedColumn<bool> isConsented = GeneratedColumn<bool>(
    'is_consented',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_consented" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('futureOnly'),
  );
  static const VerificationMeta _consentVersionMeta = const VerificationMeta(
    'consentVersion',
  );
  @override
  late final GeneratedColumn<String> consentVersion = GeneratedColumn<String>(
    'consent_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pmos-consent-v1.0'),
  );
  static const VerificationMeta _grantedAtMeta = const VerificationMeta(
    'grantedAt',
  );
  @override
  late final GeneratedColumn<DateTime> grantedAt = GeneratedColumn<DateTime>(
    'granted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _withdrawnAtMeta = const VerificationMeta(
    'withdrawnAt',
  );
  @override
  late final GeneratedColumn<DateTime> withdrawnAt = GeneratedColumn<DateTime>(
    'withdrawn_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    isConsented,
    scope,
    consentVersion,
    grantedAt,
    withdrawnAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'research_consent_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResearchConsentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('is_consented')) {
      context.handle(
        _isConsentedMeta,
        isConsented.isAcceptableOrUnknown(
          data['is_consented']!,
          _isConsentedMeta,
        ),
      );
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    }
    if (data.containsKey('consent_version')) {
      context.handle(
        _consentVersionMeta,
        consentVersion.isAcceptableOrUnknown(
          data['consent_version']!,
          _consentVersionMeta,
        ),
      );
    }
    if (data.containsKey('granted_at')) {
      context.handle(
        _grantedAtMeta,
        grantedAt.isAcceptableOrUnknown(data['granted_at']!, _grantedAtMeta),
      );
    }
    if (data.containsKey('withdrawn_at')) {
      context.handle(
        _withdrawnAtMeta,
        withdrawnAt.isAcceptableOrUnknown(
          data['withdrawn_at']!,
          _withdrawnAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResearchConsentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResearchConsentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      isConsented: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_consented'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      consentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_version'],
      )!,
      grantedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}granted_at'],
      ),
      withdrawnAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}withdrawn_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ResearchConsentRecordsTable createAlias(String alias) {
    return $ResearchConsentRecordsTable(attachedDatabase, alias);
  }
}

class ResearchConsentRecord extends DataClass
    implements Insertable<ResearchConsentRecord> {
  final String id;
  final bool isConsented;
  final String scope;
  final String consentVersion;
  final DateTime? grantedAt;
  final DateTime? withdrawnAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ResearchConsentRecord({
    required this.id,
    required this.isConsented,
    required this.scope,
    required this.consentVersion,
    this.grantedAt,
    this.withdrawnAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['is_consented'] = Variable<bool>(isConsented);
    map['scope'] = Variable<String>(scope);
    map['consent_version'] = Variable<String>(consentVersion);
    if (!nullToAbsent || grantedAt != null) {
      map['granted_at'] = Variable<DateTime>(grantedAt);
    }
    if (!nullToAbsent || withdrawnAt != null) {
      map['withdrawn_at'] = Variable<DateTime>(withdrawnAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ResearchConsentRecordsCompanion toCompanion(bool nullToAbsent) {
    return ResearchConsentRecordsCompanion(
      id: Value(id),
      isConsented: Value(isConsented),
      scope: Value(scope),
      consentVersion: Value(consentVersion),
      grantedAt: grantedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(grantedAt),
      withdrawnAt: withdrawnAt == null && nullToAbsent
          ? const Value.absent()
          : Value(withdrawnAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ResearchConsentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResearchConsentRecord(
      id: serializer.fromJson<String>(json['id']),
      isConsented: serializer.fromJson<bool>(json['isConsented']),
      scope: serializer.fromJson<String>(json['scope']),
      consentVersion: serializer.fromJson<String>(json['consentVersion']),
      grantedAt: serializer.fromJson<DateTime?>(json['grantedAt']),
      withdrawnAt: serializer.fromJson<DateTime?>(json['withdrawnAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'isConsented': serializer.toJson<bool>(isConsented),
      'scope': serializer.toJson<String>(scope),
      'consentVersion': serializer.toJson<String>(consentVersion),
      'grantedAt': serializer.toJson<DateTime?>(grantedAt),
      'withdrawnAt': serializer.toJson<DateTime?>(withdrawnAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ResearchConsentRecord copyWith({
    String? id,
    bool? isConsented,
    String? scope,
    String? consentVersion,
    Value<DateTime?> grantedAt = const Value.absent(),
    Value<DateTime?> withdrawnAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ResearchConsentRecord(
    id: id ?? this.id,
    isConsented: isConsented ?? this.isConsented,
    scope: scope ?? this.scope,
    consentVersion: consentVersion ?? this.consentVersion,
    grantedAt: grantedAt.present ? grantedAt.value : this.grantedAt,
    withdrawnAt: withdrawnAt.present ? withdrawnAt.value : this.withdrawnAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ResearchConsentRecord copyWithCompanion(
    ResearchConsentRecordsCompanion data,
  ) {
    return ResearchConsentRecord(
      id: data.id.present ? data.id.value : this.id,
      isConsented: data.isConsented.present
          ? data.isConsented.value
          : this.isConsented,
      scope: data.scope.present ? data.scope.value : this.scope,
      consentVersion: data.consentVersion.present
          ? data.consentVersion.value
          : this.consentVersion,
      grantedAt: data.grantedAt.present ? data.grantedAt.value : this.grantedAt,
      withdrawnAt: data.withdrawnAt.present
          ? data.withdrawnAt.value
          : this.withdrawnAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResearchConsentRecord(')
          ..write('id: $id, ')
          ..write('isConsented: $isConsented, ')
          ..write('scope: $scope, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('withdrawnAt: $withdrawnAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    isConsented,
    scope,
    consentVersion,
    grantedAt,
    withdrawnAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResearchConsentRecord &&
          other.id == this.id &&
          other.isConsented == this.isConsented &&
          other.scope == this.scope &&
          other.consentVersion == this.consentVersion &&
          other.grantedAt == this.grantedAt &&
          other.withdrawnAt == this.withdrawnAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ResearchConsentRecordsCompanion
    extends UpdateCompanion<ResearchConsentRecord> {
  final Value<String> id;
  final Value<bool> isConsented;
  final Value<String> scope;
  final Value<String> consentVersion;
  final Value<DateTime?> grantedAt;
  final Value<DateTime?> withdrawnAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ResearchConsentRecordsCompanion({
    this.id = const Value.absent(),
    this.isConsented = const Value.absent(),
    this.scope = const Value.absent(),
    this.consentVersion = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.withdrawnAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResearchConsentRecordsCompanion.insert({
    required String id,
    this.isConsented = const Value.absent(),
    this.scope = const Value.absent(),
    this.consentVersion = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.withdrawnAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ResearchConsentRecord> custom({
    Expression<String>? id,
    Expression<bool>? isConsented,
    Expression<String>? scope,
    Expression<String>? consentVersion,
    Expression<DateTime>? grantedAt,
    Expression<DateTime>? withdrawnAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isConsented != null) 'is_consented': isConsented,
      if (scope != null) 'scope': scope,
      if (consentVersion != null) 'consent_version': consentVersion,
      if (grantedAt != null) 'granted_at': grantedAt,
      if (withdrawnAt != null) 'withdrawn_at': withdrawnAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResearchConsentRecordsCompanion copyWith({
    Value<String>? id,
    Value<bool>? isConsented,
    Value<String>? scope,
    Value<String>? consentVersion,
    Value<DateTime?>? grantedAt,
    Value<DateTime?>? withdrawnAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ResearchConsentRecordsCompanion(
      id: id ?? this.id,
      isConsented: isConsented ?? this.isConsented,
      scope: scope ?? this.scope,
      consentVersion: consentVersion ?? this.consentVersion,
      grantedAt: grantedAt ?? this.grantedAt,
      withdrawnAt: withdrawnAt ?? this.withdrawnAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (isConsented.present) {
      map['is_consented'] = Variable<bool>(isConsented.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (consentVersion.present) {
      map['consent_version'] = Variable<String>(consentVersion.value);
    }
    if (grantedAt.present) {
      map['granted_at'] = Variable<DateTime>(grantedAt.value);
    }
    if (withdrawnAt.present) {
      map['withdrawn_at'] = Variable<DateTime>(withdrawnAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResearchConsentRecordsCompanion(')
          ..write('id: $id, ')
          ..write('isConsented: $isConsented, ')
          ..write('scope: $scope, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('withdrawnAt: $withdrawnAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IntercourseEventsTable extends IntercourseEvents
    with TableInfo<$IntercourseEventsTable, IntercourseEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IntercourseEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredDateMeta = const VerificationMeta(
    'occurredDate',
  );
  @override
  late final GeneratedColumn<String> occurredDate = GeneratedColumn<String>(
    'occurred_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _approximateTimeMeta = const VerificationMeta(
    'approximateTime',
  );
  @override
  late final GeneratedColumn<String> approximateTime = GeneratedColumn<String>(
    'approximate_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activityTypeMeta = const VerificationMeta(
    'activityType',
  );
  @override
  late final GeneratedColumn<String> activityType = GeneratedColumn<String>(
    'activity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ejaculationStatusMeta = const VerificationMeta(
    'ejaculationStatus',
  );
  @override
  late final GeneratedColumn<String> ejaculationStatus =
      GeneratedColumn<String>(
        'ejaculation_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _contraceptionUsedMeta = const VerificationMeta(
    'contraceptionUsed',
  );
  @override
  late final GeneratedColumn<bool> contraceptionUsed = GeneratedColumn<bool>(
    'contraception_used',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("contraception_used" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _contraceptiveCategoryMeta =
      const VerificationMeta('contraceptiveCategory');
  @override
  late final GeneratedColumn<String> contraceptiveCategory =
      GeneratedColumn<String>(
        'contraceptive_category',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _contraceptiveMethodMeta =
      const VerificationMeta('contraceptiveMethod');
  @override
  late final GeneratedColumn<String> contraceptiveMethod =
      GeneratedColumn<String>(
        'contraceptive_method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('none'),
      );
  static const VerificationMeta _contraceptiveDetailsJsonMeta =
      const VerificationMeta('contraceptiveDetailsJson');
  @override
  late final GeneratedColumn<String> contraceptiveDetailsJson =
      GeneratedColumn<String>(
        'contraceptive_details_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _usedCorrectlyMeta = const VerificationMeta(
    'usedCorrectly',
  );
  @override
  late final GeneratedColumn<bool> usedCorrectly = GeneratedColumn<bool>(
    'used_correctly',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("used_correctly" IN (0, 1))',
    ),
  );
  static const VerificationMeta _contraceptiveFailureReportedMeta =
      const VerificationMeta('contraceptiveFailureReported');
  @override
  late final GeneratedColumn<bool> contraceptiveFailureReported =
      GeneratedColumn<bool>(
        'contraceptive_failure_reported',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("contraceptive_failure_reported" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurredDate,
    approximateTime,
    activityType,
    ejaculationStatus,
    contraceptionUsed,
    contraceptiveCategory,
    contraceptiveMethod,
    contraceptiveDetailsJson,
    usedCorrectly,
    contraceptiveFailureReported,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'intercourse_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<IntercourseEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_date')) {
      context.handle(
        _occurredDateMeta,
        occurredDate.isAcceptableOrUnknown(
          data['occurred_date']!,
          _occurredDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredDateMeta);
    }
    if (data.containsKey('approximate_time')) {
      context.handle(
        _approximateTimeMeta,
        approximateTime.isAcceptableOrUnknown(
          data['approximate_time']!,
          _approximateTimeMeta,
        ),
      );
    }
    if (data.containsKey('activity_type')) {
      context.handle(
        _activityTypeMeta,
        activityType.isAcceptableOrUnknown(
          data['activity_type']!,
          _activityTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityTypeMeta);
    }
    if (data.containsKey('ejaculation_status')) {
      context.handle(
        _ejaculationStatusMeta,
        ejaculationStatus.isAcceptableOrUnknown(
          data['ejaculation_status']!,
          _ejaculationStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ejaculationStatusMeta);
    }
    if (data.containsKey('contraception_used')) {
      context.handle(
        _contraceptionUsedMeta,
        contraceptionUsed.isAcceptableOrUnknown(
          data['contraception_used']!,
          _contraceptionUsedMeta,
        ),
      );
    }
    if (data.containsKey('contraceptive_category')) {
      context.handle(
        _contraceptiveCategoryMeta,
        contraceptiveCategory.isAcceptableOrUnknown(
          data['contraceptive_category']!,
          _contraceptiveCategoryMeta,
        ),
      );
    }
    if (data.containsKey('contraceptive_method')) {
      context.handle(
        _contraceptiveMethodMeta,
        contraceptiveMethod.isAcceptableOrUnknown(
          data['contraceptive_method']!,
          _contraceptiveMethodMeta,
        ),
      );
    }
    if (data.containsKey('contraceptive_details_json')) {
      context.handle(
        _contraceptiveDetailsJsonMeta,
        contraceptiveDetailsJson.isAcceptableOrUnknown(
          data['contraceptive_details_json']!,
          _contraceptiveDetailsJsonMeta,
        ),
      );
    }
    if (data.containsKey('used_correctly')) {
      context.handle(
        _usedCorrectlyMeta,
        usedCorrectly.isAcceptableOrUnknown(
          data['used_correctly']!,
          _usedCorrectlyMeta,
        ),
      );
    }
    if (data.containsKey('contraceptive_failure_reported')) {
      context.handle(
        _contraceptiveFailureReportedMeta,
        contraceptiveFailureReported.isAcceptableOrUnknown(
          data['contraceptive_failure_reported']!,
          _contraceptiveFailureReportedMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IntercourseEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IntercourseEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurred_date'],
      )!,
      approximateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}approximate_time'],
      ),
      activityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_type'],
      )!,
      ejaculationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ejaculation_status'],
      )!,
      contraceptionUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}contraception_used'],
      )!,
      contraceptiveCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contraceptive_category'],
      ),
      contraceptiveMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contraceptive_method'],
      )!,
      contraceptiveDetailsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contraceptive_details_json'],
      )!,
      usedCorrectly: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}used_correctly'],
      ),
      contraceptiveFailureReported: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}contraceptive_failure_reported'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $IntercourseEventsTable createAlias(String alias) {
    return $IntercourseEventsTable(attachedDatabase, alias);
  }
}

class IntercourseEvent extends DataClass
    implements Insertable<IntercourseEvent> {
  final String id;
  final String occurredDate;
  final String? approximateTime;
  final String activityType;
  final String ejaculationStatus;
  final bool contraceptionUsed;
  final String? contraceptiveCategory;
  final String contraceptiveMethod;
  final String contraceptiveDetailsJson;
  final bool? usedCorrectly;
  final bool contraceptiveFailureReported;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const IntercourseEvent({
    required this.id,
    required this.occurredDate,
    this.approximateTime,
    required this.activityType,
    required this.ejaculationStatus,
    required this.contraceptionUsed,
    this.contraceptiveCategory,
    required this.contraceptiveMethod,
    required this.contraceptiveDetailsJson,
    this.usedCorrectly,
    required this.contraceptiveFailureReported,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_date'] = Variable<String>(occurredDate);
    if (!nullToAbsent || approximateTime != null) {
      map['approximate_time'] = Variable<String>(approximateTime);
    }
    map['activity_type'] = Variable<String>(activityType);
    map['ejaculation_status'] = Variable<String>(ejaculationStatus);
    map['contraception_used'] = Variable<bool>(contraceptionUsed);
    if (!nullToAbsent || contraceptiveCategory != null) {
      map['contraceptive_category'] = Variable<String>(contraceptiveCategory);
    }
    map['contraceptive_method'] = Variable<String>(contraceptiveMethod);
    map['contraceptive_details_json'] = Variable<String>(
      contraceptiveDetailsJson,
    );
    if (!nullToAbsent || usedCorrectly != null) {
      map['used_correctly'] = Variable<bool>(usedCorrectly);
    }
    map['contraceptive_failure_reported'] = Variable<bool>(
      contraceptiveFailureReported,
    );
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  IntercourseEventsCompanion toCompanion(bool nullToAbsent) {
    return IntercourseEventsCompanion(
      id: Value(id),
      occurredDate: Value(occurredDate),
      approximateTime: approximateTime == null && nullToAbsent
          ? const Value.absent()
          : Value(approximateTime),
      activityType: Value(activityType),
      ejaculationStatus: Value(ejaculationStatus),
      contraceptionUsed: Value(contraceptionUsed),
      contraceptiveCategory: contraceptiveCategory == null && nullToAbsent
          ? const Value.absent()
          : Value(contraceptiveCategory),
      contraceptiveMethod: Value(contraceptiveMethod),
      contraceptiveDetailsJson: Value(contraceptiveDetailsJson),
      usedCorrectly: usedCorrectly == null && nullToAbsent
          ? const Value.absent()
          : Value(usedCorrectly),
      contraceptiveFailureReported: Value(contraceptiveFailureReported),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory IntercourseEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IntercourseEvent(
      id: serializer.fromJson<String>(json['id']),
      occurredDate: serializer.fromJson<String>(json['occurredDate']),
      approximateTime: serializer.fromJson<String?>(json['approximateTime']),
      activityType: serializer.fromJson<String>(json['activityType']),
      ejaculationStatus: serializer.fromJson<String>(json['ejaculationStatus']),
      contraceptionUsed: serializer.fromJson<bool>(json['contraceptionUsed']),
      contraceptiveCategory: serializer.fromJson<String?>(
        json['contraceptiveCategory'],
      ),
      contraceptiveMethod: serializer.fromJson<String>(
        json['contraceptiveMethod'],
      ),
      contraceptiveDetailsJson: serializer.fromJson<String>(
        json['contraceptiveDetailsJson'],
      ),
      usedCorrectly: serializer.fromJson<bool?>(json['usedCorrectly']),
      contraceptiveFailureReported: serializer.fromJson<bool>(
        json['contraceptiveFailureReported'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredDate': serializer.toJson<String>(occurredDate),
      'approximateTime': serializer.toJson<String?>(approximateTime),
      'activityType': serializer.toJson<String>(activityType),
      'ejaculationStatus': serializer.toJson<String>(ejaculationStatus),
      'contraceptionUsed': serializer.toJson<bool>(contraceptionUsed),
      'contraceptiveCategory': serializer.toJson<String?>(
        contraceptiveCategory,
      ),
      'contraceptiveMethod': serializer.toJson<String>(contraceptiveMethod),
      'contraceptiveDetailsJson': serializer.toJson<String>(
        contraceptiveDetailsJson,
      ),
      'usedCorrectly': serializer.toJson<bool?>(usedCorrectly),
      'contraceptiveFailureReported': serializer.toJson<bool>(
        contraceptiveFailureReported,
      ),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  IntercourseEvent copyWith({
    String? id,
    String? occurredDate,
    Value<String?> approximateTime = const Value.absent(),
    String? activityType,
    String? ejaculationStatus,
    bool? contraceptionUsed,
    Value<String?> contraceptiveCategory = const Value.absent(),
    String? contraceptiveMethod,
    String? contraceptiveDetailsJson,
    Value<bool?> usedCorrectly = const Value.absent(),
    bool? contraceptiveFailureReported,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => IntercourseEvent(
    id: id ?? this.id,
    occurredDate: occurredDate ?? this.occurredDate,
    approximateTime: approximateTime.present
        ? approximateTime.value
        : this.approximateTime,
    activityType: activityType ?? this.activityType,
    ejaculationStatus: ejaculationStatus ?? this.ejaculationStatus,
    contraceptionUsed: contraceptionUsed ?? this.contraceptionUsed,
    contraceptiveCategory: contraceptiveCategory.present
        ? contraceptiveCategory.value
        : this.contraceptiveCategory,
    contraceptiveMethod: contraceptiveMethod ?? this.contraceptiveMethod,
    contraceptiveDetailsJson:
        contraceptiveDetailsJson ?? this.contraceptiveDetailsJson,
    usedCorrectly: usedCorrectly.present
        ? usedCorrectly.value
        : this.usedCorrectly,
    contraceptiveFailureReported:
        contraceptiveFailureReported ?? this.contraceptiveFailureReported,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  IntercourseEvent copyWithCompanion(IntercourseEventsCompanion data) {
    return IntercourseEvent(
      id: data.id.present ? data.id.value : this.id,
      occurredDate: data.occurredDate.present
          ? data.occurredDate.value
          : this.occurredDate,
      approximateTime: data.approximateTime.present
          ? data.approximateTime.value
          : this.approximateTime,
      activityType: data.activityType.present
          ? data.activityType.value
          : this.activityType,
      ejaculationStatus: data.ejaculationStatus.present
          ? data.ejaculationStatus.value
          : this.ejaculationStatus,
      contraceptionUsed: data.contraceptionUsed.present
          ? data.contraceptionUsed.value
          : this.contraceptionUsed,
      contraceptiveCategory: data.contraceptiveCategory.present
          ? data.contraceptiveCategory.value
          : this.contraceptiveCategory,
      contraceptiveMethod: data.contraceptiveMethod.present
          ? data.contraceptiveMethod.value
          : this.contraceptiveMethod,
      contraceptiveDetailsJson: data.contraceptiveDetailsJson.present
          ? data.contraceptiveDetailsJson.value
          : this.contraceptiveDetailsJson,
      usedCorrectly: data.usedCorrectly.present
          ? data.usedCorrectly.value
          : this.usedCorrectly,
      contraceptiveFailureReported: data.contraceptiveFailureReported.present
          ? data.contraceptiveFailureReported.value
          : this.contraceptiveFailureReported,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IntercourseEvent(')
          ..write('id: $id, ')
          ..write('occurredDate: $occurredDate, ')
          ..write('approximateTime: $approximateTime, ')
          ..write('activityType: $activityType, ')
          ..write('ejaculationStatus: $ejaculationStatus, ')
          ..write('contraceptionUsed: $contraceptionUsed, ')
          ..write('contraceptiveCategory: $contraceptiveCategory, ')
          ..write('contraceptiveMethod: $contraceptiveMethod, ')
          ..write('contraceptiveDetailsJson: $contraceptiveDetailsJson, ')
          ..write('usedCorrectly: $usedCorrectly, ')
          ..write(
            'contraceptiveFailureReported: $contraceptiveFailureReported, ',
          )
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredDate,
    approximateTime,
    activityType,
    ejaculationStatus,
    contraceptionUsed,
    contraceptiveCategory,
    contraceptiveMethod,
    contraceptiveDetailsJson,
    usedCorrectly,
    contraceptiveFailureReported,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IntercourseEvent &&
          other.id == this.id &&
          other.occurredDate == this.occurredDate &&
          other.approximateTime == this.approximateTime &&
          other.activityType == this.activityType &&
          other.ejaculationStatus == this.ejaculationStatus &&
          other.contraceptionUsed == this.contraceptionUsed &&
          other.contraceptiveCategory == this.contraceptiveCategory &&
          other.contraceptiveMethod == this.contraceptiveMethod &&
          other.contraceptiveDetailsJson == this.contraceptiveDetailsJson &&
          other.usedCorrectly == this.usedCorrectly &&
          other.contraceptiveFailureReported ==
              this.contraceptiveFailureReported &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class IntercourseEventsCompanion extends UpdateCompanion<IntercourseEvent> {
  final Value<String> id;
  final Value<String> occurredDate;
  final Value<String?> approximateTime;
  final Value<String> activityType;
  final Value<String> ejaculationStatus;
  final Value<bool> contraceptionUsed;
  final Value<String?> contraceptiveCategory;
  final Value<String> contraceptiveMethod;
  final Value<String> contraceptiveDetailsJson;
  final Value<bool?> usedCorrectly;
  final Value<bool> contraceptiveFailureReported;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const IntercourseEventsCompanion({
    this.id = const Value.absent(),
    this.occurredDate = const Value.absent(),
    this.approximateTime = const Value.absent(),
    this.activityType = const Value.absent(),
    this.ejaculationStatus = const Value.absent(),
    this.contraceptionUsed = const Value.absent(),
    this.contraceptiveCategory = const Value.absent(),
    this.contraceptiveMethod = const Value.absent(),
    this.contraceptiveDetailsJson = const Value.absent(),
    this.usedCorrectly = const Value.absent(),
    this.contraceptiveFailureReported = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IntercourseEventsCompanion.insert({
    required String id,
    required String occurredDate,
    this.approximateTime = const Value.absent(),
    required String activityType,
    required String ejaculationStatus,
    this.contraceptionUsed = const Value.absent(),
    this.contraceptiveCategory = const Value.absent(),
    this.contraceptiveMethod = const Value.absent(),
    this.contraceptiveDetailsJson = const Value.absent(),
    this.usedCorrectly = const Value.absent(),
    this.contraceptiveFailureReported = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredDate = Value(occurredDate),
       activityType = Value(activityType),
       ejaculationStatus = Value(ejaculationStatus),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<IntercourseEvent> custom({
    Expression<String>? id,
    Expression<String>? occurredDate,
    Expression<String>? approximateTime,
    Expression<String>? activityType,
    Expression<String>? ejaculationStatus,
    Expression<bool>? contraceptionUsed,
    Expression<String>? contraceptiveCategory,
    Expression<String>? contraceptiveMethod,
    Expression<String>? contraceptiveDetailsJson,
    Expression<bool>? usedCorrectly,
    Expression<bool>? contraceptiveFailureReported,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredDate != null) 'occurred_date': occurredDate,
      if (approximateTime != null) 'approximate_time': approximateTime,
      if (activityType != null) 'activity_type': activityType,
      if (ejaculationStatus != null) 'ejaculation_status': ejaculationStatus,
      if (contraceptionUsed != null) 'contraception_used': contraceptionUsed,
      if (contraceptiveCategory != null)
        'contraceptive_category': contraceptiveCategory,
      if (contraceptiveMethod != null)
        'contraceptive_method': contraceptiveMethod,
      if (contraceptiveDetailsJson != null)
        'contraceptive_details_json': contraceptiveDetailsJson,
      if (usedCorrectly != null) 'used_correctly': usedCorrectly,
      if (contraceptiveFailureReported != null)
        'contraceptive_failure_reported': contraceptiveFailureReported,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IntercourseEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? occurredDate,
    Value<String?>? approximateTime,
    Value<String>? activityType,
    Value<String>? ejaculationStatus,
    Value<bool>? contraceptionUsed,
    Value<String?>? contraceptiveCategory,
    Value<String>? contraceptiveMethod,
    Value<String>? contraceptiveDetailsJson,
    Value<bool?>? usedCorrectly,
    Value<bool>? contraceptiveFailureReported,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return IntercourseEventsCompanion(
      id: id ?? this.id,
      occurredDate: occurredDate ?? this.occurredDate,
      approximateTime: approximateTime ?? this.approximateTime,
      activityType: activityType ?? this.activityType,
      ejaculationStatus: ejaculationStatus ?? this.ejaculationStatus,
      contraceptionUsed: contraceptionUsed ?? this.contraceptionUsed,
      contraceptiveCategory:
          contraceptiveCategory ?? this.contraceptiveCategory,
      contraceptiveMethod: contraceptiveMethod ?? this.contraceptiveMethod,
      contraceptiveDetailsJson:
          contraceptiveDetailsJson ?? this.contraceptiveDetailsJson,
      usedCorrectly: usedCorrectly ?? this.usedCorrectly,
      contraceptiveFailureReported:
          contraceptiveFailureReported ?? this.contraceptiveFailureReported,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredDate.present) {
      map['occurred_date'] = Variable<String>(occurredDate.value);
    }
    if (approximateTime.present) {
      map['approximate_time'] = Variable<String>(approximateTime.value);
    }
    if (activityType.present) {
      map['activity_type'] = Variable<String>(activityType.value);
    }
    if (ejaculationStatus.present) {
      map['ejaculation_status'] = Variable<String>(ejaculationStatus.value);
    }
    if (contraceptionUsed.present) {
      map['contraception_used'] = Variable<bool>(contraceptionUsed.value);
    }
    if (contraceptiveCategory.present) {
      map['contraceptive_category'] = Variable<String>(
        contraceptiveCategory.value,
      );
    }
    if (contraceptiveMethod.present) {
      map['contraceptive_method'] = Variable<String>(contraceptiveMethod.value);
    }
    if (contraceptiveDetailsJson.present) {
      map['contraceptive_details_json'] = Variable<String>(
        contraceptiveDetailsJson.value,
      );
    }
    if (usedCorrectly.present) {
      map['used_correctly'] = Variable<bool>(usedCorrectly.value);
    }
    if (contraceptiveFailureReported.present) {
      map['contraceptive_failure_reported'] = Variable<bool>(
        contraceptiveFailureReported.value,
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IntercourseEventsCompanion(')
          ..write('id: $id, ')
          ..write('occurredDate: $occurredDate, ')
          ..write('approximateTime: $approximateTime, ')
          ..write('activityType: $activityType, ')
          ..write('ejaculationStatus: $ejaculationStatus, ')
          ..write('contraceptionUsed: $contraceptionUsed, ')
          ..write('contraceptiveCategory: $contraceptiveCategory, ')
          ..write('contraceptiveMethod: $contraceptiveMethod, ')
          ..write('contraceptiveDetailsJson: $contraceptiveDetailsJson, ')
          ..write('usedCorrectly: $usedCorrectly, ')
          ..write(
            'contraceptiveFailureReported: $contraceptiveFailureReported, ',
          )
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmergencyContraceptionRecordsTable extends EmergencyContraceptionRecords
    with
        TableInfo<
          $EmergencyContraceptionRecordsTable,
          EmergencyContraceptionRecord
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmergencyContraceptionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intercourseEventIdMeta =
      const VerificationMeta('intercourseEventId');
  @override
  late final GeneratedColumn<String> intercourseEventId =
      GeneratedColumn<String>(
        'intercourse_event_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenDateMeta = const VerificationMeta(
    'takenDate',
  );
  @override
  late final GeneratedColumn<String> takenDate = GeneratedColumn<String>(
    'taken_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _approximateTimeMeta = const VerificationMeta(
    'approximateTime',
  );
  @override
  late final GeneratedColumn<String> approximateTime = GeneratedColumn<String>(
    'approximate_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hoursElapsedSinceIntercourseMeta =
      const VerificationMeta('hoursElapsedSinceIntercourse');
  @override
  late final GeneratedColumn<int> hoursElapsedSinceIntercourse =
      GeneratedColumn<int>(
        'hours_elapsed_since_intercourse',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _vomitedAfterTakingMeta =
      const VerificationMeta('vomitedAfterTaking');
  @override
  late final GeneratedColumn<bool> vomitedAfterTaking = GeneratedColumn<bool>(
    'vomited_after_taking',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vomited_after_taking" IN (0, 1))',
    ),
  );
  static const VerificationMeta _additionalUnprotectedIntercourseAfterMeta =
      const VerificationMeta('additionalUnprotectedIntercourseAfter');
  @override
  late final GeneratedColumn<bool> additionalUnprotectedIntercourseAfter =
      GeneratedColumn<bool>(
        'additional_unprotected_intercourse_after',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("additional_unprotected_intercourse_after" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    intercourseEventId,
    method,
    takenDate,
    approximateTime,
    hoursElapsedSinceIntercourse,
    vomitedAfterTaking,
    additionalUnprotectedIntercourseAfter,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emergency_contraception_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmergencyContraceptionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('intercourse_event_id')) {
      context.handle(
        _intercourseEventIdMeta,
        intercourseEventId.isAcceptableOrUnknown(
          data['intercourse_event_id']!,
          _intercourseEventIdMeta,
        ),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('taken_date')) {
      context.handle(
        _takenDateMeta,
        takenDate.isAcceptableOrUnknown(data['taken_date']!, _takenDateMeta),
      );
    } else if (isInserting) {
      context.missing(_takenDateMeta);
    }
    if (data.containsKey('approximate_time')) {
      context.handle(
        _approximateTimeMeta,
        approximateTime.isAcceptableOrUnknown(
          data['approximate_time']!,
          _approximateTimeMeta,
        ),
      );
    }
    if (data.containsKey('hours_elapsed_since_intercourse')) {
      context.handle(
        _hoursElapsedSinceIntercourseMeta,
        hoursElapsedSinceIntercourse.isAcceptableOrUnknown(
          data['hours_elapsed_since_intercourse']!,
          _hoursElapsedSinceIntercourseMeta,
        ),
      );
    }
    if (data.containsKey('vomited_after_taking')) {
      context.handle(
        _vomitedAfterTakingMeta,
        vomitedAfterTaking.isAcceptableOrUnknown(
          data['vomited_after_taking']!,
          _vomitedAfterTakingMeta,
        ),
      );
    }
    if (data.containsKey('additional_unprotected_intercourse_after')) {
      context.handle(
        _additionalUnprotectedIntercourseAfterMeta,
        additionalUnprotectedIntercourseAfter.isAcceptableOrUnknown(
          data['additional_unprotected_intercourse_after']!,
          _additionalUnprotectedIntercourseAfterMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmergencyContraceptionRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmergencyContraceptionRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      intercourseEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intercourse_event_id'],
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      takenDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taken_date'],
      )!,
      approximateTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}approximate_time'],
      ),
      hoursElapsedSinceIntercourse: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hours_elapsed_since_intercourse'],
      ),
      vomitedAfterTaking: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vomited_after_taking'],
      ),
      additionalUnprotectedIntercourseAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}additional_unprotected_intercourse_after'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $EmergencyContraceptionRecordsTable createAlias(String alias) {
    return $EmergencyContraceptionRecordsTable(attachedDatabase, alias);
  }
}

class EmergencyContraceptionRecord extends DataClass
    implements Insertable<EmergencyContraceptionRecord> {
  final String id;
  final String? intercourseEventId;
  final String method;
  final String takenDate;
  final String? approximateTime;
  final int? hoursElapsedSinceIntercourse;
  final bool? vomitedAfterTaking;
  final bool additionalUnprotectedIntercourseAfter;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const EmergencyContraceptionRecord({
    required this.id,
    this.intercourseEventId,
    required this.method,
    required this.takenDate,
    this.approximateTime,
    this.hoursElapsedSinceIntercourse,
    this.vomitedAfterTaking,
    required this.additionalUnprotectedIntercourseAfter,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || intercourseEventId != null) {
      map['intercourse_event_id'] = Variable<String>(intercourseEventId);
    }
    map['method'] = Variable<String>(method);
    map['taken_date'] = Variable<String>(takenDate);
    if (!nullToAbsent || approximateTime != null) {
      map['approximate_time'] = Variable<String>(approximateTime);
    }
    if (!nullToAbsent || hoursElapsedSinceIntercourse != null) {
      map['hours_elapsed_since_intercourse'] = Variable<int>(
        hoursElapsedSinceIntercourse,
      );
    }
    if (!nullToAbsent || vomitedAfterTaking != null) {
      map['vomited_after_taking'] = Variable<bool>(vomitedAfterTaking);
    }
    map['additional_unprotected_intercourse_after'] = Variable<bool>(
      additionalUnprotectedIntercourseAfter,
    );
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  EmergencyContraceptionRecordsCompanion toCompanion(bool nullToAbsent) {
    return EmergencyContraceptionRecordsCompanion(
      id: Value(id),
      intercourseEventId: intercourseEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(intercourseEventId),
      method: Value(method),
      takenDate: Value(takenDate),
      approximateTime: approximateTime == null && nullToAbsent
          ? const Value.absent()
          : Value(approximateTime),
      hoursElapsedSinceIntercourse:
          hoursElapsedSinceIntercourse == null && nullToAbsent
          ? const Value.absent()
          : Value(hoursElapsedSinceIntercourse),
      vomitedAfterTaking: vomitedAfterTaking == null && nullToAbsent
          ? const Value.absent()
          : Value(vomitedAfterTaking),
      additionalUnprotectedIntercourseAfter: Value(
        additionalUnprotectedIntercourseAfter,
      ),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory EmergencyContraceptionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmergencyContraceptionRecord(
      id: serializer.fromJson<String>(json['id']),
      intercourseEventId: serializer.fromJson<String?>(
        json['intercourseEventId'],
      ),
      method: serializer.fromJson<String>(json['method']),
      takenDate: serializer.fromJson<String>(json['takenDate']),
      approximateTime: serializer.fromJson<String?>(json['approximateTime']),
      hoursElapsedSinceIntercourse: serializer.fromJson<int?>(
        json['hoursElapsedSinceIntercourse'],
      ),
      vomitedAfterTaking: serializer.fromJson<bool?>(
        json['vomitedAfterTaking'],
      ),
      additionalUnprotectedIntercourseAfter: serializer.fromJson<bool>(
        json['additionalUnprotectedIntercourseAfter'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'intercourseEventId': serializer.toJson<String?>(intercourseEventId),
      'method': serializer.toJson<String>(method),
      'takenDate': serializer.toJson<String>(takenDate),
      'approximateTime': serializer.toJson<String?>(approximateTime),
      'hoursElapsedSinceIntercourse': serializer.toJson<int?>(
        hoursElapsedSinceIntercourse,
      ),
      'vomitedAfterTaking': serializer.toJson<bool?>(vomitedAfterTaking),
      'additionalUnprotectedIntercourseAfter': serializer.toJson<bool>(
        additionalUnprotectedIntercourseAfter,
      ),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  EmergencyContraceptionRecord copyWith({
    String? id,
    Value<String?> intercourseEventId = const Value.absent(),
    String? method,
    String? takenDate,
    Value<String?> approximateTime = const Value.absent(),
    Value<int?> hoursElapsedSinceIntercourse = const Value.absent(),
    Value<bool?> vomitedAfterTaking = const Value.absent(),
    bool? additionalUnprotectedIntercourseAfter,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => EmergencyContraceptionRecord(
    id: id ?? this.id,
    intercourseEventId: intercourseEventId.present
        ? intercourseEventId.value
        : this.intercourseEventId,
    method: method ?? this.method,
    takenDate: takenDate ?? this.takenDate,
    approximateTime: approximateTime.present
        ? approximateTime.value
        : this.approximateTime,
    hoursElapsedSinceIntercourse: hoursElapsedSinceIntercourse.present
        ? hoursElapsedSinceIntercourse.value
        : this.hoursElapsedSinceIntercourse,
    vomitedAfterTaking: vomitedAfterTaking.present
        ? vomitedAfterTaking.value
        : this.vomitedAfterTaking,
    additionalUnprotectedIntercourseAfter:
        additionalUnprotectedIntercourseAfter ??
        this.additionalUnprotectedIntercourseAfter,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  EmergencyContraceptionRecord copyWithCompanion(
    EmergencyContraceptionRecordsCompanion data,
  ) {
    return EmergencyContraceptionRecord(
      id: data.id.present ? data.id.value : this.id,
      intercourseEventId: data.intercourseEventId.present
          ? data.intercourseEventId.value
          : this.intercourseEventId,
      method: data.method.present ? data.method.value : this.method,
      takenDate: data.takenDate.present ? data.takenDate.value : this.takenDate,
      approximateTime: data.approximateTime.present
          ? data.approximateTime.value
          : this.approximateTime,
      hoursElapsedSinceIntercourse: data.hoursElapsedSinceIntercourse.present
          ? data.hoursElapsedSinceIntercourse.value
          : this.hoursElapsedSinceIntercourse,
      vomitedAfterTaking: data.vomitedAfterTaking.present
          ? data.vomitedAfterTaking.value
          : this.vomitedAfterTaking,
      additionalUnprotectedIntercourseAfter:
          data.additionalUnprotectedIntercourseAfter.present
          ? data.additionalUnprotectedIntercourseAfter.value
          : this.additionalUnprotectedIntercourseAfter,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmergencyContraceptionRecord(')
          ..write('id: $id, ')
          ..write('intercourseEventId: $intercourseEventId, ')
          ..write('method: $method, ')
          ..write('takenDate: $takenDate, ')
          ..write('approximateTime: $approximateTime, ')
          ..write(
            'hoursElapsedSinceIntercourse: $hoursElapsedSinceIntercourse, ',
          )
          ..write('vomitedAfterTaking: $vomitedAfterTaking, ')
          ..write(
            'additionalUnprotectedIntercourseAfter: $additionalUnprotectedIntercourseAfter, ',
          )
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    intercourseEventId,
    method,
    takenDate,
    approximateTime,
    hoursElapsedSinceIntercourse,
    vomitedAfterTaking,
    additionalUnprotectedIntercourseAfter,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmergencyContraceptionRecord &&
          other.id == this.id &&
          other.intercourseEventId == this.intercourseEventId &&
          other.method == this.method &&
          other.takenDate == this.takenDate &&
          other.approximateTime == this.approximateTime &&
          other.hoursElapsedSinceIntercourse ==
              this.hoursElapsedSinceIntercourse &&
          other.vomitedAfterTaking == this.vomitedAfterTaking &&
          other.additionalUnprotectedIntercourseAfter ==
              this.additionalUnprotectedIntercourseAfter &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class EmergencyContraceptionRecordsCompanion
    extends UpdateCompanion<EmergencyContraceptionRecord> {
  final Value<String> id;
  final Value<String?> intercourseEventId;
  final Value<String> method;
  final Value<String> takenDate;
  final Value<String?> approximateTime;
  final Value<int?> hoursElapsedSinceIntercourse;
  final Value<bool?> vomitedAfterTaking;
  final Value<bool> additionalUnprotectedIntercourseAfter;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const EmergencyContraceptionRecordsCompanion({
    this.id = const Value.absent(),
    this.intercourseEventId = const Value.absent(),
    this.method = const Value.absent(),
    this.takenDate = const Value.absent(),
    this.approximateTime = const Value.absent(),
    this.hoursElapsedSinceIntercourse = const Value.absent(),
    this.vomitedAfterTaking = const Value.absent(),
    this.additionalUnprotectedIntercourseAfter = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmergencyContraceptionRecordsCompanion.insert({
    required String id,
    this.intercourseEventId = const Value.absent(),
    required String method,
    required String takenDate,
    this.approximateTime = const Value.absent(),
    this.hoursElapsedSinceIntercourse = const Value.absent(),
    this.vomitedAfterTaking = const Value.absent(),
    this.additionalUnprotectedIntercourseAfter = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       method = Value(method),
       takenDate = Value(takenDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<EmergencyContraceptionRecord> custom({
    Expression<String>? id,
    Expression<String>? intercourseEventId,
    Expression<String>? method,
    Expression<String>? takenDate,
    Expression<String>? approximateTime,
    Expression<int>? hoursElapsedSinceIntercourse,
    Expression<bool>? vomitedAfterTaking,
    Expression<bool>? additionalUnprotectedIntercourseAfter,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (intercourseEventId != null)
        'intercourse_event_id': intercourseEventId,
      if (method != null) 'method': method,
      if (takenDate != null) 'taken_date': takenDate,
      if (approximateTime != null) 'approximate_time': approximateTime,
      if (hoursElapsedSinceIntercourse != null)
        'hours_elapsed_since_intercourse': hoursElapsedSinceIntercourse,
      if (vomitedAfterTaking != null)
        'vomited_after_taking': vomitedAfterTaking,
      if (additionalUnprotectedIntercourseAfter != null)
        'additional_unprotected_intercourse_after':
            additionalUnprotectedIntercourseAfter,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmergencyContraceptionRecordsCompanion copyWith({
    Value<String>? id,
    Value<String?>? intercourseEventId,
    Value<String>? method,
    Value<String>? takenDate,
    Value<String?>? approximateTime,
    Value<int?>? hoursElapsedSinceIntercourse,
    Value<bool?>? vomitedAfterTaking,
    Value<bool>? additionalUnprotectedIntercourseAfter,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return EmergencyContraceptionRecordsCompanion(
      id: id ?? this.id,
      intercourseEventId: intercourseEventId ?? this.intercourseEventId,
      method: method ?? this.method,
      takenDate: takenDate ?? this.takenDate,
      approximateTime: approximateTime ?? this.approximateTime,
      hoursElapsedSinceIntercourse:
          hoursElapsedSinceIntercourse ?? this.hoursElapsedSinceIntercourse,
      vomitedAfterTaking: vomitedAfterTaking ?? this.vomitedAfterTaking,
      additionalUnprotectedIntercourseAfter:
          additionalUnprotectedIntercourseAfter ??
          this.additionalUnprotectedIntercourseAfter,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (intercourseEventId.present) {
      map['intercourse_event_id'] = Variable<String>(intercourseEventId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (takenDate.present) {
      map['taken_date'] = Variable<String>(takenDate.value);
    }
    if (approximateTime.present) {
      map['approximate_time'] = Variable<String>(approximateTime.value);
    }
    if (hoursElapsedSinceIntercourse.present) {
      map['hours_elapsed_since_intercourse'] = Variable<int>(
        hoursElapsedSinceIntercourse.value,
      );
    }
    if (vomitedAfterTaking.present) {
      map['vomited_after_taking'] = Variable<bool>(vomitedAfterTaking.value);
    }
    if (additionalUnprotectedIntercourseAfter.present) {
      map['additional_unprotected_intercourse_after'] = Variable<bool>(
        additionalUnprotectedIntercourseAfter.value,
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmergencyContraceptionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('intercourseEventId: $intercourseEventId, ')
          ..write('method: $method, ')
          ..write('takenDate: $takenDate, ')
          ..write('approximateTime: $approximateTime, ')
          ..write(
            'hoursElapsedSinceIntercourse: $hoursElapsedSinceIntercourse, ',
          )
          ..write('vomitedAfterTaking: $vomitedAfterTaking, ')
          ..write(
            'additionalUnprotectedIntercourseAfter: $additionalUnprotectedIntercourseAfter, ',
          )
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PregnancyTestRecordsTable extends PregnancyTestRecords
    with TableInfo<$PregnancyTestRecordsTable, PregnancyTestRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PregnancyTestRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _testDateMeta = const VerificationMeta(
    'testDate',
  );
  @override
  late final GeneratedColumn<String> testDate = GeneratedColumn<String>(
    'test_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _testTypeMeta = const VerificationMeta(
    'testType',
  );
  @override
  late final GeneratedColumn<String> testType = GeneratedColumn<String>(
    'test_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _performedAccordingToInstructionsMeta =
      const VerificationMeta('performedAccordingToInstructions');
  @override
  late final GeneratedColumn<bool> performedAccordingToInstructions =
      GeneratedColumn<bool>(
        'performed_according_to_instructions',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("performed_according_to_instructions" IN (0, 1))',
        ),
      );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    testDate,
    testType,
    result,
    performedAccordingToInstructions,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pregnancy_test_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<PregnancyTestRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('test_date')) {
      context.handle(
        _testDateMeta,
        testDate.isAcceptableOrUnknown(data['test_date']!, _testDateMeta),
      );
    } else if (isInserting) {
      context.missing(_testDateMeta);
    }
    if (data.containsKey('test_type')) {
      context.handle(
        _testTypeMeta,
        testType.isAcceptableOrUnknown(data['test_type']!, _testTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_testTypeMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('performed_according_to_instructions')) {
      context.handle(
        _performedAccordingToInstructionsMeta,
        performedAccordingToInstructions.isAcceptableOrUnknown(
          data['performed_according_to_instructions']!,
          _performedAccordingToInstructionsMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PregnancyTestRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PregnancyTestRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      testDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}test_date'],
      )!,
      testType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}test_type'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      performedAccordingToInstructions: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}performed_according_to_instructions'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PregnancyTestRecordsTable createAlias(String alias) {
    return $PregnancyTestRecordsTable(attachedDatabase, alias);
  }
}

class PregnancyTestRecord extends DataClass
    implements Insertable<PregnancyTestRecord> {
  final String id;
  final String testDate;
  final String testType;
  final String result;
  final bool? performedAccordingToInstructions;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PregnancyTestRecord({
    required this.id,
    required this.testDate,
    required this.testType,
    required this.result,
    this.performedAccordingToInstructions,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['test_date'] = Variable<String>(testDate);
    map['test_type'] = Variable<String>(testType);
    map['result'] = Variable<String>(result);
    if (!nullToAbsent || performedAccordingToInstructions != null) {
      map['performed_according_to_instructions'] = Variable<bool>(
        performedAccordingToInstructions,
      );
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PregnancyTestRecordsCompanion toCompanion(bool nullToAbsent) {
    return PregnancyTestRecordsCompanion(
      id: Value(id),
      testDate: Value(testDate),
      testType: Value(testType),
      result: Value(result),
      performedAccordingToInstructions:
          performedAccordingToInstructions == null && nullToAbsent
          ? const Value.absent()
          : Value(performedAccordingToInstructions),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PregnancyTestRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PregnancyTestRecord(
      id: serializer.fromJson<String>(json['id']),
      testDate: serializer.fromJson<String>(json['testDate']),
      testType: serializer.fromJson<String>(json['testType']),
      result: serializer.fromJson<String>(json['result']),
      performedAccordingToInstructions: serializer.fromJson<bool?>(
        json['performedAccordingToInstructions'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'testDate': serializer.toJson<String>(testDate),
      'testType': serializer.toJson<String>(testType),
      'result': serializer.toJson<String>(result),
      'performedAccordingToInstructions': serializer.toJson<bool?>(
        performedAccordingToInstructions,
      ),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PregnancyTestRecord copyWith({
    String? id,
    String? testDate,
    String? testType,
    String? result,
    Value<bool?> performedAccordingToInstructions = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PregnancyTestRecord(
    id: id ?? this.id,
    testDate: testDate ?? this.testDate,
    testType: testType ?? this.testType,
    result: result ?? this.result,
    performedAccordingToInstructions: performedAccordingToInstructions.present
        ? performedAccordingToInstructions.value
        : this.performedAccordingToInstructions,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PregnancyTestRecord copyWithCompanion(PregnancyTestRecordsCompanion data) {
    return PregnancyTestRecord(
      id: data.id.present ? data.id.value : this.id,
      testDate: data.testDate.present ? data.testDate.value : this.testDate,
      testType: data.testType.present ? data.testType.value : this.testType,
      result: data.result.present ? data.result.value : this.result,
      performedAccordingToInstructions:
          data.performedAccordingToInstructions.present
          ? data.performedAccordingToInstructions.value
          : this.performedAccordingToInstructions,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PregnancyTestRecord(')
          ..write('id: $id, ')
          ..write('testDate: $testDate, ')
          ..write('testType: $testType, ')
          ..write('result: $result, ')
          ..write(
            'performedAccordingToInstructions: $performedAccordingToInstructions, ',
          )
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    testDate,
    testType,
    result,
    performedAccordingToInstructions,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PregnancyTestRecord &&
          other.id == this.id &&
          other.testDate == this.testDate &&
          other.testType == this.testType &&
          other.result == this.result &&
          other.performedAccordingToInstructions ==
              this.performedAccordingToInstructions &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PregnancyTestRecordsCompanion
    extends UpdateCompanion<PregnancyTestRecord> {
  final Value<String> id;
  final Value<String> testDate;
  final Value<String> testType;
  final Value<String> result;
  final Value<bool?> performedAccordingToInstructions;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PregnancyTestRecordsCompanion({
    this.id = const Value.absent(),
    this.testDate = const Value.absent(),
    this.testType = const Value.absent(),
    this.result = const Value.absent(),
    this.performedAccordingToInstructions = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PregnancyTestRecordsCompanion.insert({
    required String id,
    required String testDate,
    required String testType,
    required String result,
    this.performedAccordingToInstructions = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       testDate = Value(testDate),
       testType = Value(testType),
       result = Value(result),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PregnancyTestRecord> custom({
    Expression<String>? id,
    Expression<String>? testDate,
    Expression<String>? testType,
    Expression<String>? result,
    Expression<bool>? performedAccordingToInstructions,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (testDate != null) 'test_date': testDate,
      if (testType != null) 'test_type': testType,
      if (result != null) 'result': result,
      if (performedAccordingToInstructions != null)
        'performed_according_to_instructions': performedAccordingToInstructions,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PregnancyTestRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? testDate,
    Value<String>? testType,
    Value<String>? result,
    Value<bool?>? performedAccordingToInstructions,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PregnancyTestRecordsCompanion(
      id: id ?? this.id,
      testDate: testDate ?? this.testDate,
      testType: testType ?? this.testType,
      result: result ?? this.result,
      performedAccordingToInstructions:
          performedAccordingToInstructions ??
          this.performedAccordingToInstructions,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (testDate.present) {
      map['test_date'] = Variable<String>(testDate.value);
    }
    if (testType.present) {
      map['test_type'] = Variable<String>(testType.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (performedAccordingToInstructions.present) {
      map['performed_according_to_instructions'] = Variable<bool>(
        performedAccordingToInstructions.value,
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PregnancyTestRecordsCompanion(')
          ..write('id: $id, ')
          ..write('testDate: $testDate, ')
          ..write('testType: $testType, ')
          ..write('result: $result, ')
          ..write(
            'performedAccordingToInstructions: $performedAccordingToInstructions, ',
          )
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PregnancyAssessmentSnapshotsTable extends PregnancyAssessmentSnapshots
    with
        TableInfo<
          $PregnancyAssessmentSnapshotsTable,
          PregnancyAssessmentSnapshot
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PregnancyAssessmentSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assessedAtMeta = const VerificationMeta(
    'assessedAt',
  );
  @override
  late final GeneratedColumn<DateTime> assessedAt = GeneratedColumn<DateTime>(
    'assessed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latestRelevantExposureDateMeta =
      const VerificationMeta('latestRelevantExposureDate');
  @override
  late final GeneratedColumn<String> latestRelevantExposureDate =
      GeneratedColumn<String>(
        'latest_relevant_exposure_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _exposureClassificationMeta =
      const VerificationMeta('exposureClassification');
  @override
  late final GeneratedColumn<String> exposureClassification =
      GeneratedColumn<String>(
        'exposure_classification',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _contraceptiveReliabilityMeta =
      const VerificationMeta('contraceptiveReliability');
  @override
  late final GeneratedColumn<String> contraceptiveReliability =
      GeneratedColumn<String>(
        'contraceptive_reliability',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _cycleTimingConfidenceMeta =
      const VerificationMeta('cycleTimingConfidence');
  @override
  late final GeneratedColumn<String> cycleTimingConfidence =
      GeneratedColumn<String>(
        'cycle_timing_confidence',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _ecTimeSensitiveMeta = const VerificationMeta(
    'ecTimeSensitive',
  );
  @override
  late final GeneratedColumn<bool> ecTimeSensitive = GeneratedColumn<bool>(
    'ec_time_sensitive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ec_time_sensitive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _recommendedTestingDateMeta =
      const VerificationMeta('recommendedTestingDate');
  @override
  late final GeneratedColumn<String> recommendedTestingDate =
      GeneratedColumn<String>(
        'recommended_testing_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _earliestTestingDateMeta =
      const VerificationMeta('earliestTestingDate');
  @override
  late final GeneratedColumn<String> earliestTestingDate =
      GeneratedColumn<String>(
        'earliest_testing_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _testingStatusMeta = const VerificationMeta(
    'testingStatus',
  );
  @override
  late final GeneratedColumn<String> testingStatus = GeneratedColumn<String>(
    'testing_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryJsonMeta = const VerificationMeta(
    'summaryJson',
  );
  @override
  late final GeneratedColumn<String> summaryJson = GeneratedColumn<String>(
    'summary_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assessedAt,
    latestRelevantExposureDate,
    exposureClassification,
    contraceptiveReliability,
    cycleTimingConfidence,
    ecTimeSensitive,
    recommendedTestingDate,
    earliestTestingDate,
    testingStatus,
    summaryJson,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pregnancy_assessment_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<PregnancyAssessmentSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('assessed_at')) {
      context.handle(
        _assessedAtMeta,
        assessedAt.isAcceptableOrUnknown(data['assessed_at']!, _assessedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_assessedAtMeta);
    }
    if (data.containsKey('latest_relevant_exposure_date')) {
      context.handle(
        _latestRelevantExposureDateMeta,
        latestRelevantExposureDate.isAcceptableOrUnknown(
          data['latest_relevant_exposure_date']!,
          _latestRelevantExposureDateMeta,
        ),
      );
    }
    if (data.containsKey('exposure_classification')) {
      context.handle(
        _exposureClassificationMeta,
        exposureClassification.isAcceptableOrUnknown(
          data['exposure_classification']!,
          _exposureClassificationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exposureClassificationMeta);
    }
    if (data.containsKey('contraceptive_reliability')) {
      context.handle(
        _contraceptiveReliabilityMeta,
        contraceptiveReliability.isAcceptableOrUnknown(
          data['contraceptive_reliability']!,
          _contraceptiveReliabilityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contraceptiveReliabilityMeta);
    }
    if (data.containsKey('cycle_timing_confidence')) {
      context.handle(
        _cycleTimingConfidenceMeta,
        cycleTimingConfidence.isAcceptableOrUnknown(
          data['cycle_timing_confidence']!,
          _cycleTimingConfidenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cycleTimingConfidenceMeta);
    }
    if (data.containsKey('ec_time_sensitive')) {
      context.handle(
        _ecTimeSensitiveMeta,
        ecTimeSensitive.isAcceptableOrUnknown(
          data['ec_time_sensitive']!,
          _ecTimeSensitiveMeta,
        ),
      );
    }
    if (data.containsKey('recommended_testing_date')) {
      context.handle(
        _recommendedTestingDateMeta,
        recommendedTestingDate.isAcceptableOrUnknown(
          data['recommended_testing_date']!,
          _recommendedTestingDateMeta,
        ),
      );
    }
    if (data.containsKey('earliest_testing_date')) {
      context.handle(
        _earliestTestingDateMeta,
        earliestTestingDate.isAcceptableOrUnknown(
          data['earliest_testing_date']!,
          _earliestTestingDateMeta,
        ),
      );
    }
    if (data.containsKey('testing_status')) {
      context.handle(
        _testingStatusMeta,
        testingStatus.isAcceptableOrUnknown(
          data['testing_status']!,
          _testingStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_testingStatusMeta);
    }
    if (data.containsKey('summary_json')) {
      context.handle(
        _summaryJsonMeta,
        summaryJson.isAcceptableOrUnknown(
          data['summary_json']!,
          _summaryJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_summaryJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PregnancyAssessmentSnapshot map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PregnancyAssessmentSnapshot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      assessedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}assessed_at'],
      )!,
      latestRelevantExposureDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latest_relevant_exposure_date'],
      ),
      exposureClassification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exposure_classification'],
      )!,
      contraceptiveReliability: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contraceptive_reliability'],
      )!,
      cycleTimingConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cycle_timing_confidence'],
      )!,
      ecTimeSensitive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ec_time_sensitive'],
      )!,
      recommendedTestingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recommended_testing_date'],
      ),
      earliestTestingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}earliest_testing_date'],
      ),
      testingStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}testing_status'],
      )!,
      summaryJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $PregnancyAssessmentSnapshotsTable createAlias(String alias) {
    return $PregnancyAssessmentSnapshotsTable(attachedDatabase, alias);
  }
}

class PregnancyAssessmentSnapshot extends DataClass
    implements Insertable<PregnancyAssessmentSnapshot> {
  final String id;
  final DateTime assessedAt;
  final String? latestRelevantExposureDate;
  final String exposureClassification;
  final String contraceptiveReliability;
  final String cycleTimingConfidence;
  final bool ecTimeSensitive;
  final String? recommendedTestingDate;
  final String? earliestTestingDate;
  final String testingStatus;
  final String summaryJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PregnancyAssessmentSnapshot({
    required this.id,
    required this.assessedAt,
    this.latestRelevantExposureDate,
    required this.exposureClassification,
    required this.contraceptiveReliability,
    required this.cycleTimingConfidence,
    required this.ecTimeSensitive,
    this.recommendedTestingDate,
    this.earliestTestingDate,
    required this.testingStatus,
    required this.summaryJson,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['assessed_at'] = Variable<DateTime>(assessedAt);
    if (!nullToAbsent || latestRelevantExposureDate != null) {
      map['latest_relevant_exposure_date'] = Variable<String>(
        latestRelevantExposureDate,
      );
    }
    map['exposure_classification'] = Variable<String>(exposureClassification);
    map['contraceptive_reliability'] = Variable<String>(
      contraceptiveReliability,
    );
    map['cycle_timing_confidence'] = Variable<String>(cycleTimingConfidence);
    map['ec_time_sensitive'] = Variable<bool>(ecTimeSensitive);
    if (!nullToAbsent || recommendedTestingDate != null) {
      map['recommended_testing_date'] = Variable<String>(
        recommendedTestingDate,
      );
    }
    if (!nullToAbsent || earliestTestingDate != null) {
      map['earliest_testing_date'] = Variable<String>(earliestTestingDate);
    }
    map['testing_status'] = Variable<String>(testingStatus);
    map['summary_json'] = Variable<String>(summaryJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PregnancyAssessmentSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return PregnancyAssessmentSnapshotsCompanion(
      id: Value(id),
      assessedAt: Value(assessedAt),
      latestRelevantExposureDate:
          latestRelevantExposureDate == null && nullToAbsent
          ? const Value.absent()
          : Value(latestRelevantExposureDate),
      exposureClassification: Value(exposureClassification),
      contraceptiveReliability: Value(contraceptiveReliability),
      cycleTimingConfidence: Value(cycleTimingConfidence),
      ecTimeSensitive: Value(ecTimeSensitive),
      recommendedTestingDate: recommendedTestingDate == null && nullToAbsent
          ? const Value.absent()
          : Value(recommendedTestingDate),
      earliestTestingDate: earliestTestingDate == null && nullToAbsent
          ? const Value.absent()
          : Value(earliestTestingDate),
      testingStatus: Value(testingStatus),
      summaryJson: Value(summaryJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PregnancyAssessmentSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PregnancyAssessmentSnapshot(
      id: serializer.fromJson<String>(json['id']),
      assessedAt: serializer.fromJson<DateTime>(json['assessedAt']),
      latestRelevantExposureDate: serializer.fromJson<String?>(
        json['latestRelevantExposureDate'],
      ),
      exposureClassification: serializer.fromJson<String>(
        json['exposureClassification'],
      ),
      contraceptiveReliability: serializer.fromJson<String>(
        json['contraceptiveReliability'],
      ),
      cycleTimingConfidence: serializer.fromJson<String>(
        json['cycleTimingConfidence'],
      ),
      ecTimeSensitive: serializer.fromJson<bool>(json['ecTimeSensitive']),
      recommendedTestingDate: serializer.fromJson<String?>(
        json['recommendedTestingDate'],
      ),
      earliestTestingDate: serializer.fromJson<String?>(
        json['earliestTestingDate'],
      ),
      testingStatus: serializer.fromJson<String>(json['testingStatus']),
      summaryJson: serializer.fromJson<String>(json['summaryJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assessedAt': serializer.toJson<DateTime>(assessedAt),
      'latestRelevantExposureDate': serializer.toJson<String?>(
        latestRelevantExposureDate,
      ),
      'exposureClassification': serializer.toJson<String>(
        exposureClassification,
      ),
      'contraceptiveReliability': serializer.toJson<String>(
        contraceptiveReliability,
      ),
      'cycleTimingConfidence': serializer.toJson<String>(cycleTimingConfidence),
      'ecTimeSensitive': serializer.toJson<bool>(ecTimeSensitive),
      'recommendedTestingDate': serializer.toJson<String?>(
        recommendedTestingDate,
      ),
      'earliestTestingDate': serializer.toJson<String?>(earliestTestingDate),
      'testingStatus': serializer.toJson<String>(testingStatus),
      'summaryJson': serializer.toJson<String>(summaryJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PregnancyAssessmentSnapshot copyWith({
    String? id,
    DateTime? assessedAt,
    Value<String?> latestRelevantExposureDate = const Value.absent(),
    String? exposureClassification,
    String? contraceptiveReliability,
    String? cycleTimingConfidence,
    bool? ecTimeSensitive,
    Value<String?> recommendedTestingDate = const Value.absent(),
    Value<String?> earliestTestingDate = const Value.absent(),
    String? testingStatus,
    String? summaryJson,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => PregnancyAssessmentSnapshot(
    id: id ?? this.id,
    assessedAt: assessedAt ?? this.assessedAt,
    latestRelevantExposureDate: latestRelevantExposureDate.present
        ? latestRelevantExposureDate.value
        : this.latestRelevantExposureDate,
    exposureClassification:
        exposureClassification ?? this.exposureClassification,
    contraceptiveReliability:
        contraceptiveReliability ?? this.contraceptiveReliability,
    cycleTimingConfidence: cycleTimingConfidence ?? this.cycleTimingConfidence,
    ecTimeSensitive: ecTimeSensitive ?? this.ecTimeSensitive,
    recommendedTestingDate: recommendedTestingDate.present
        ? recommendedTestingDate.value
        : this.recommendedTestingDate,
    earliestTestingDate: earliestTestingDate.present
        ? earliestTestingDate.value
        : this.earliestTestingDate,
    testingStatus: testingStatus ?? this.testingStatus,
    summaryJson: summaryJson ?? this.summaryJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  PregnancyAssessmentSnapshot copyWithCompanion(
    PregnancyAssessmentSnapshotsCompanion data,
  ) {
    return PregnancyAssessmentSnapshot(
      id: data.id.present ? data.id.value : this.id,
      assessedAt: data.assessedAt.present
          ? data.assessedAt.value
          : this.assessedAt,
      latestRelevantExposureDate: data.latestRelevantExposureDate.present
          ? data.latestRelevantExposureDate.value
          : this.latestRelevantExposureDate,
      exposureClassification: data.exposureClassification.present
          ? data.exposureClassification.value
          : this.exposureClassification,
      contraceptiveReliability: data.contraceptiveReliability.present
          ? data.contraceptiveReliability.value
          : this.contraceptiveReliability,
      cycleTimingConfidence: data.cycleTimingConfidence.present
          ? data.cycleTimingConfidence.value
          : this.cycleTimingConfidence,
      ecTimeSensitive: data.ecTimeSensitive.present
          ? data.ecTimeSensitive.value
          : this.ecTimeSensitive,
      recommendedTestingDate: data.recommendedTestingDate.present
          ? data.recommendedTestingDate.value
          : this.recommendedTestingDate,
      earliestTestingDate: data.earliestTestingDate.present
          ? data.earliestTestingDate.value
          : this.earliestTestingDate,
      testingStatus: data.testingStatus.present
          ? data.testingStatus.value
          : this.testingStatus,
      summaryJson: data.summaryJson.present
          ? data.summaryJson.value
          : this.summaryJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PregnancyAssessmentSnapshot(')
          ..write('id: $id, ')
          ..write('assessedAt: $assessedAt, ')
          ..write('latestRelevantExposureDate: $latestRelevantExposureDate, ')
          ..write('exposureClassification: $exposureClassification, ')
          ..write('contraceptiveReliability: $contraceptiveReliability, ')
          ..write('cycleTimingConfidence: $cycleTimingConfidence, ')
          ..write('ecTimeSensitive: $ecTimeSensitive, ')
          ..write('recommendedTestingDate: $recommendedTestingDate, ')
          ..write('earliestTestingDate: $earliestTestingDate, ')
          ..write('testingStatus: $testingStatus, ')
          ..write('summaryJson: $summaryJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    assessedAt,
    latestRelevantExposureDate,
    exposureClassification,
    contraceptiveReliability,
    cycleTimingConfidence,
    ecTimeSensitive,
    recommendedTestingDate,
    earliestTestingDate,
    testingStatus,
    summaryJson,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PregnancyAssessmentSnapshot &&
          other.id == this.id &&
          other.assessedAt == this.assessedAt &&
          other.latestRelevantExposureDate == this.latestRelevantExposureDate &&
          other.exposureClassification == this.exposureClassification &&
          other.contraceptiveReliability == this.contraceptiveReliability &&
          other.cycleTimingConfidence == this.cycleTimingConfidence &&
          other.ecTimeSensitive == this.ecTimeSensitive &&
          other.recommendedTestingDate == this.recommendedTestingDate &&
          other.earliestTestingDate == this.earliestTestingDate &&
          other.testingStatus == this.testingStatus &&
          other.summaryJson == this.summaryJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PregnancyAssessmentSnapshotsCompanion
    extends UpdateCompanion<PregnancyAssessmentSnapshot> {
  final Value<String> id;
  final Value<DateTime> assessedAt;
  final Value<String?> latestRelevantExposureDate;
  final Value<String> exposureClassification;
  final Value<String> contraceptiveReliability;
  final Value<String> cycleTimingConfidence;
  final Value<bool> ecTimeSensitive;
  final Value<String?> recommendedTestingDate;
  final Value<String?> earliestTestingDate;
  final Value<String> testingStatus;
  final Value<String> summaryJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PregnancyAssessmentSnapshotsCompanion({
    this.id = const Value.absent(),
    this.assessedAt = const Value.absent(),
    this.latestRelevantExposureDate = const Value.absent(),
    this.exposureClassification = const Value.absent(),
    this.contraceptiveReliability = const Value.absent(),
    this.cycleTimingConfidence = const Value.absent(),
    this.ecTimeSensitive = const Value.absent(),
    this.recommendedTestingDate = const Value.absent(),
    this.earliestTestingDate = const Value.absent(),
    this.testingStatus = const Value.absent(),
    this.summaryJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PregnancyAssessmentSnapshotsCompanion.insert({
    required String id,
    required DateTime assessedAt,
    this.latestRelevantExposureDate = const Value.absent(),
    required String exposureClassification,
    required String contraceptiveReliability,
    required String cycleTimingConfidence,
    this.ecTimeSensitive = const Value.absent(),
    this.recommendedTestingDate = const Value.absent(),
    this.earliestTestingDate = const Value.absent(),
    required String testingStatus,
    required String summaryJson,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       assessedAt = Value(assessedAt),
       exposureClassification = Value(exposureClassification),
       contraceptiveReliability = Value(contraceptiveReliability),
       cycleTimingConfidence = Value(cycleTimingConfidence),
       testingStatus = Value(testingStatus),
       summaryJson = Value(summaryJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PregnancyAssessmentSnapshot> custom({
    Expression<String>? id,
    Expression<DateTime>? assessedAt,
    Expression<String>? latestRelevantExposureDate,
    Expression<String>? exposureClassification,
    Expression<String>? contraceptiveReliability,
    Expression<String>? cycleTimingConfidence,
    Expression<bool>? ecTimeSensitive,
    Expression<String>? recommendedTestingDate,
    Expression<String>? earliestTestingDate,
    Expression<String>? testingStatus,
    Expression<String>? summaryJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assessedAt != null) 'assessed_at': assessedAt,
      if (latestRelevantExposureDate != null)
        'latest_relevant_exposure_date': latestRelevantExposureDate,
      if (exposureClassification != null)
        'exposure_classification': exposureClassification,
      if (contraceptiveReliability != null)
        'contraceptive_reliability': contraceptiveReliability,
      if (cycleTimingConfidence != null)
        'cycle_timing_confidence': cycleTimingConfidence,
      if (ecTimeSensitive != null) 'ec_time_sensitive': ecTimeSensitive,
      if (recommendedTestingDate != null)
        'recommended_testing_date': recommendedTestingDate,
      if (earliestTestingDate != null)
        'earliest_testing_date': earliestTestingDate,
      if (testingStatus != null) 'testing_status': testingStatus,
      if (summaryJson != null) 'summary_json': summaryJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PregnancyAssessmentSnapshotsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? assessedAt,
    Value<String?>? latestRelevantExposureDate,
    Value<String>? exposureClassification,
    Value<String>? contraceptiveReliability,
    Value<String>? cycleTimingConfidence,
    Value<bool>? ecTimeSensitive,
    Value<String?>? recommendedTestingDate,
    Value<String?>? earliestTestingDate,
    Value<String>? testingStatus,
    Value<String>? summaryJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return PregnancyAssessmentSnapshotsCompanion(
      id: id ?? this.id,
      assessedAt: assessedAt ?? this.assessedAt,
      latestRelevantExposureDate:
          latestRelevantExposureDate ?? this.latestRelevantExposureDate,
      exposureClassification:
          exposureClassification ?? this.exposureClassification,
      contraceptiveReliability:
          contraceptiveReliability ?? this.contraceptiveReliability,
      cycleTimingConfidence:
          cycleTimingConfidence ?? this.cycleTimingConfidence,
      ecTimeSensitive: ecTimeSensitive ?? this.ecTimeSensitive,
      recommendedTestingDate:
          recommendedTestingDate ?? this.recommendedTestingDate,
      earliestTestingDate: earliestTestingDate ?? this.earliestTestingDate,
      testingStatus: testingStatus ?? this.testingStatus,
      summaryJson: summaryJson ?? this.summaryJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assessedAt.present) {
      map['assessed_at'] = Variable<DateTime>(assessedAt.value);
    }
    if (latestRelevantExposureDate.present) {
      map['latest_relevant_exposure_date'] = Variable<String>(
        latestRelevantExposureDate.value,
      );
    }
    if (exposureClassification.present) {
      map['exposure_classification'] = Variable<String>(
        exposureClassification.value,
      );
    }
    if (contraceptiveReliability.present) {
      map['contraceptive_reliability'] = Variable<String>(
        contraceptiveReliability.value,
      );
    }
    if (cycleTimingConfidence.present) {
      map['cycle_timing_confidence'] = Variable<String>(
        cycleTimingConfidence.value,
      );
    }
    if (ecTimeSensitive.present) {
      map['ec_time_sensitive'] = Variable<bool>(ecTimeSensitive.value);
    }
    if (recommendedTestingDate.present) {
      map['recommended_testing_date'] = Variable<String>(
        recommendedTestingDate.value,
      );
    }
    if (earliestTestingDate.present) {
      map['earliest_testing_date'] = Variable<String>(
        earliestTestingDate.value,
      );
    }
    if (testingStatus.present) {
      map['testing_status'] = Variable<String>(testingStatus.value);
    }
    if (summaryJson.present) {
      map['summary_json'] = Variable<String>(summaryJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PregnancyAssessmentSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('assessedAt: $assessedAt, ')
          ..write('latestRelevantExposureDate: $latestRelevantExposureDate, ')
          ..write('exposureClassification: $exposureClassification, ')
          ..write('contraceptiveReliability: $contraceptiveReliability, ')
          ..write('cycleTimingConfidence: $cycleTimingConfidence, ')
          ..write('ecTimeSensitive: $ecTimeSensitive, ')
          ..write('recommendedTestingDate: $recommendedTestingDate, ')
          ..write('earliestTestingDate: $earliestTestingDate, ')
          ..write('testingStatus: $testingStatus, ')
          ..write('summaryJson: $summaryJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PregnancyConsentRecordsTable extends PregnancyConsentRecords
    with TableInfo<$PregnancyConsentRecordsTable, PregnancyConsentRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PregnancyConsentRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isConsentedMeta = const VerificationMeta(
    'isConsented',
  );
  @override
  late final GeneratedColumn<bool> isConsented = GeneratedColumn<bool>(
    'is_consented',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_consented" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('futureOnly'),
  );
  static const VerificationMeta _consentVersionMeta = const VerificationMeta(
    'consentVersion',
  );
  @override
  late final GeneratedColumn<String> consentVersion = GeneratedColumn<String>(
    'consent_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pregnancy-consent-v1.0'),
  );
  static const VerificationMeta _grantedAtMeta = const VerificationMeta(
    'grantedAt',
  );
  @override
  late final GeneratedColumn<DateTime> grantedAt = GeneratedColumn<DateTime>(
    'granted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _withdrawnAtMeta = const VerificationMeta(
    'withdrawnAt',
  );
  @override
  late final GeneratedColumn<DateTime> withdrawnAt = GeneratedColumn<DateTime>(
    'withdrawn_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    isConsented,
    scope,
    consentVersion,
    grantedAt,
    withdrawnAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pregnancy_consent_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<PregnancyConsentRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('is_consented')) {
      context.handle(
        _isConsentedMeta,
        isConsented.isAcceptableOrUnknown(
          data['is_consented']!,
          _isConsentedMeta,
        ),
      );
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    }
    if (data.containsKey('consent_version')) {
      context.handle(
        _consentVersionMeta,
        consentVersion.isAcceptableOrUnknown(
          data['consent_version']!,
          _consentVersionMeta,
        ),
      );
    }
    if (data.containsKey('granted_at')) {
      context.handle(
        _grantedAtMeta,
        grantedAt.isAcceptableOrUnknown(data['granted_at']!, _grantedAtMeta),
      );
    }
    if (data.containsKey('withdrawn_at')) {
      context.handle(
        _withdrawnAtMeta,
        withdrawnAt.isAcceptableOrUnknown(
          data['withdrawn_at']!,
          _withdrawnAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PregnancyConsentRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PregnancyConsentRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      isConsented: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_consented'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      consentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consent_version'],
      )!,
      grantedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}granted_at'],
      ),
      withdrawnAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}withdrawn_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PregnancyConsentRecordsTable createAlias(String alias) {
    return $PregnancyConsentRecordsTable(attachedDatabase, alias);
  }
}

class PregnancyConsentRecord extends DataClass
    implements Insertable<PregnancyConsentRecord> {
  final String id;
  final bool isConsented;
  final String scope;
  final String consentVersion;
  final DateTime? grantedAt;
  final DateTime? withdrawnAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PregnancyConsentRecord({
    required this.id,
    required this.isConsented,
    required this.scope,
    required this.consentVersion,
    this.grantedAt,
    this.withdrawnAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['is_consented'] = Variable<bool>(isConsented);
    map['scope'] = Variable<String>(scope);
    map['consent_version'] = Variable<String>(consentVersion);
    if (!nullToAbsent || grantedAt != null) {
      map['granted_at'] = Variable<DateTime>(grantedAt);
    }
    if (!nullToAbsent || withdrawnAt != null) {
      map['withdrawn_at'] = Variable<DateTime>(withdrawnAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PregnancyConsentRecordsCompanion toCompanion(bool nullToAbsent) {
    return PregnancyConsentRecordsCompanion(
      id: Value(id),
      isConsented: Value(isConsented),
      scope: Value(scope),
      consentVersion: Value(consentVersion),
      grantedAt: grantedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(grantedAt),
      withdrawnAt: withdrawnAt == null && nullToAbsent
          ? const Value.absent()
          : Value(withdrawnAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PregnancyConsentRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PregnancyConsentRecord(
      id: serializer.fromJson<String>(json['id']),
      isConsented: serializer.fromJson<bool>(json['isConsented']),
      scope: serializer.fromJson<String>(json['scope']),
      consentVersion: serializer.fromJson<String>(json['consentVersion']),
      grantedAt: serializer.fromJson<DateTime?>(json['grantedAt']),
      withdrawnAt: serializer.fromJson<DateTime?>(json['withdrawnAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'isConsented': serializer.toJson<bool>(isConsented),
      'scope': serializer.toJson<String>(scope),
      'consentVersion': serializer.toJson<String>(consentVersion),
      'grantedAt': serializer.toJson<DateTime?>(grantedAt),
      'withdrawnAt': serializer.toJson<DateTime?>(withdrawnAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PregnancyConsentRecord copyWith({
    String? id,
    bool? isConsented,
    String? scope,
    String? consentVersion,
    Value<DateTime?> grantedAt = const Value.absent(),
    Value<DateTime?> withdrawnAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PregnancyConsentRecord(
    id: id ?? this.id,
    isConsented: isConsented ?? this.isConsented,
    scope: scope ?? this.scope,
    consentVersion: consentVersion ?? this.consentVersion,
    grantedAt: grantedAt.present ? grantedAt.value : this.grantedAt,
    withdrawnAt: withdrawnAt.present ? withdrawnAt.value : this.withdrawnAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PregnancyConsentRecord copyWithCompanion(
    PregnancyConsentRecordsCompanion data,
  ) {
    return PregnancyConsentRecord(
      id: data.id.present ? data.id.value : this.id,
      isConsented: data.isConsented.present
          ? data.isConsented.value
          : this.isConsented,
      scope: data.scope.present ? data.scope.value : this.scope,
      consentVersion: data.consentVersion.present
          ? data.consentVersion.value
          : this.consentVersion,
      grantedAt: data.grantedAt.present ? data.grantedAt.value : this.grantedAt,
      withdrawnAt: data.withdrawnAt.present
          ? data.withdrawnAt.value
          : this.withdrawnAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PregnancyConsentRecord(')
          ..write('id: $id, ')
          ..write('isConsented: $isConsented, ')
          ..write('scope: $scope, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('withdrawnAt: $withdrawnAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    isConsented,
    scope,
    consentVersion,
    grantedAt,
    withdrawnAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PregnancyConsentRecord &&
          other.id == this.id &&
          other.isConsented == this.isConsented &&
          other.scope == this.scope &&
          other.consentVersion == this.consentVersion &&
          other.grantedAt == this.grantedAt &&
          other.withdrawnAt == this.withdrawnAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PregnancyConsentRecordsCompanion
    extends UpdateCompanion<PregnancyConsentRecord> {
  final Value<String> id;
  final Value<bool> isConsented;
  final Value<String> scope;
  final Value<String> consentVersion;
  final Value<DateTime?> grantedAt;
  final Value<DateTime?> withdrawnAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PregnancyConsentRecordsCompanion({
    this.id = const Value.absent(),
    this.isConsented = const Value.absent(),
    this.scope = const Value.absent(),
    this.consentVersion = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.withdrawnAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PregnancyConsentRecordsCompanion.insert({
    required String id,
    this.isConsented = const Value.absent(),
    this.scope = const Value.absent(),
    this.consentVersion = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.withdrawnAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PregnancyConsentRecord> custom({
    Expression<String>? id,
    Expression<bool>? isConsented,
    Expression<String>? scope,
    Expression<String>? consentVersion,
    Expression<DateTime>? grantedAt,
    Expression<DateTime>? withdrawnAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isConsented != null) 'is_consented': isConsented,
      if (scope != null) 'scope': scope,
      if (consentVersion != null) 'consent_version': consentVersion,
      if (grantedAt != null) 'granted_at': grantedAt,
      if (withdrawnAt != null) 'withdrawn_at': withdrawnAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PregnancyConsentRecordsCompanion copyWith({
    Value<String>? id,
    Value<bool>? isConsented,
    Value<String>? scope,
    Value<String>? consentVersion,
    Value<DateTime?>? grantedAt,
    Value<DateTime?>? withdrawnAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PregnancyConsentRecordsCompanion(
      id: id ?? this.id,
      isConsented: isConsented ?? this.isConsented,
      scope: scope ?? this.scope,
      consentVersion: consentVersion ?? this.consentVersion,
      grantedAt: grantedAt ?? this.grantedAt,
      withdrawnAt: withdrawnAt ?? this.withdrawnAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (isConsented.present) {
      map['is_consented'] = Variable<bool>(isConsented.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (consentVersion.present) {
      map['consent_version'] = Variable<String>(consentVersion.value);
    }
    if (grantedAt.present) {
      map['granted_at'] = Variable<DateTime>(grantedAt.value);
    }
    if (withdrawnAt.present) {
      map['withdrawn_at'] = Variable<DateTime>(withdrawnAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PregnancyConsentRecordsCompanion(')
          ..write('id: $id, ')
          ..write('isConsented: $isConsented, ')
          ..write('scope: $scope, ')
          ..write('consentVersion: $consentVersion, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('withdrawnAt: $withdrawnAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FertilityObservationsTable extends FertilityObservations
    with TableInfo<$FertilityObservationsTable, FertilityObservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FertilityObservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bbtValueMeta = const VerificationMeta(
    'bbtValue',
  );
  @override
  late final GeneratedColumn<double> bbtValue = GeneratedColumn<double>(
    'bbt_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bbtUnitMeta = const VerificationMeta(
    'bbtUnit',
  );
  @override
  late final GeneratedColumn<String> bbtUnit = GeneratedColumn<String>(
    'bbt_unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('celsius'),
  );
  static const VerificationMeta _bbtMeasurementTimeMeta =
      const VerificationMeta('bbtMeasurementTime');
  @override
  late final GeneratedColumn<String> bbtMeasurementTime =
      GeneratedColumn<String>(
        'bbt_measurement_time',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _cervicalMucusMeta = const VerificationMeta(
    'cervicalMucus',
  );
  @override
  late final GeneratedColumn<String> cervicalMucus = GeneratedColumn<String>(
    'cervical_mucus',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cervicalMucusCustomMeta =
      const VerificationMeta('cervicalMucusCustom');
  @override
  late final GeneratedColumn<String> cervicalMucusCustom =
      GeneratedColumn<String>(
        'cervical_mucus_custom',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ovulationTestResultMeta =
      const VerificationMeta('ovulationTestResult');
  @override
  late final GeneratedColumn<String> ovulationTestResult =
      GeneratedColumn<String>(
        'ovulation_test_result',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ovulationSymptomsJsonMeta =
      const VerificationMeta('ovulationSymptomsJson');
  @override
  late final GeneratedColumn<String> ovulationSymptomsJson =
      GeneratedColumn<String>(
        'ovulation_symptoms_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    bbtValue,
    bbtUnit,
    bbtMeasurementTime,
    cervicalMucus,
    cervicalMucusCustom,
    ovulationTestResult,
    ovulationSymptomsJson,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fertility_observations';
  @override
  VerificationContext validateIntegrity(
    Insertable<FertilityObservation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('bbt_value')) {
      context.handle(
        _bbtValueMeta,
        bbtValue.isAcceptableOrUnknown(data['bbt_value']!, _bbtValueMeta),
      );
    }
    if (data.containsKey('bbt_unit')) {
      context.handle(
        _bbtUnitMeta,
        bbtUnit.isAcceptableOrUnknown(data['bbt_unit']!, _bbtUnitMeta),
      );
    }
    if (data.containsKey('bbt_measurement_time')) {
      context.handle(
        _bbtMeasurementTimeMeta,
        bbtMeasurementTime.isAcceptableOrUnknown(
          data['bbt_measurement_time']!,
          _bbtMeasurementTimeMeta,
        ),
      );
    }
    if (data.containsKey('cervical_mucus')) {
      context.handle(
        _cervicalMucusMeta,
        cervicalMucus.isAcceptableOrUnknown(
          data['cervical_mucus']!,
          _cervicalMucusMeta,
        ),
      );
    }
    if (data.containsKey('cervical_mucus_custom')) {
      context.handle(
        _cervicalMucusCustomMeta,
        cervicalMucusCustom.isAcceptableOrUnknown(
          data['cervical_mucus_custom']!,
          _cervicalMucusCustomMeta,
        ),
      );
    }
    if (data.containsKey('ovulation_test_result')) {
      context.handle(
        _ovulationTestResultMeta,
        ovulationTestResult.isAcceptableOrUnknown(
          data['ovulation_test_result']!,
          _ovulationTestResultMeta,
        ),
      );
    }
    if (data.containsKey('ovulation_symptoms_json')) {
      context.handle(
        _ovulationSymptomsJsonMeta,
        ovulationSymptomsJson.isAcceptableOrUnknown(
          data['ovulation_symptoms_json']!,
          _ovulationSymptomsJsonMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FertilityObservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FertilityObservation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      bbtValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bbt_value'],
      ),
      bbtUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bbt_unit'],
      )!,
      bbtMeasurementTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bbt_measurement_time'],
      ),
      cervicalMucus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cervical_mucus'],
      ),
      cervicalMucusCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cervical_mucus_custom'],
      ),
      ovulationTestResult: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ovulation_test_result'],
      ),
      ovulationSymptomsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ovulation_symptoms_json'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $FertilityObservationsTable createAlias(String alias) {
    return $FertilityObservationsTable(attachedDatabase, alias);
  }
}

class FertilityObservation extends DataClass
    implements Insertable<FertilityObservation> {
  final String id;
  final String date;
  final double? bbtValue;
  final String bbtUnit;
  final String? bbtMeasurementTime;
  final String? cervicalMucus;
  final String? cervicalMucusCustom;
  final String? ovulationTestResult;
  final String ovulationSymptomsJson;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const FertilityObservation({
    required this.id,
    required this.date,
    this.bbtValue,
    required this.bbtUnit,
    this.bbtMeasurementTime,
    this.cervicalMucus,
    this.cervicalMucusCustom,
    this.ovulationTestResult,
    required this.ovulationSymptomsJson,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || bbtValue != null) {
      map['bbt_value'] = Variable<double>(bbtValue);
    }
    map['bbt_unit'] = Variable<String>(bbtUnit);
    if (!nullToAbsent || bbtMeasurementTime != null) {
      map['bbt_measurement_time'] = Variable<String>(bbtMeasurementTime);
    }
    if (!nullToAbsent || cervicalMucus != null) {
      map['cervical_mucus'] = Variable<String>(cervicalMucus);
    }
    if (!nullToAbsent || cervicalMucusCustom != null) {
      map['cervical_mucus_custom'] = Variable<String>(cervicalMucusCustom);
    }
    if (!nullToAbsent || ovulationTestResult != null) {
      map['ovulation_test_result'] = Variable<String>(ovulationTestResult);
    }
    map['ovulation_symptoms_json'] = Variable<String>(ovulationSymptomsJson);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  FertilityObservationsCompanion toCompanion(bool nullToAbsent) {
    return FertilityObservationsCompanion(
      id: Value(id),
      date: Value(date),
      bbtValue: bbtValue == null && nullToAbsent
          ? const Value.absent()
          : Value(bbtValue),
      bbtUnit: Value(bbtUnit),
      bbtMeasurementTime: bbtMeasurementTime == null && nullToAbsent
          ? const Value.absent()
          : Value(bbtMeasurementTime),
      cervicalMucus: cervicalMucus == null && nullToAbsent
          ? const Value.absent()
          : Value(cervicalMucus),
      cervicalMucusCustom: cervicalMucusCustom == null && nullToAbsent
          ? const Value.absent()
          : Value(cervicalMucusCustom),
      ovulationTestResult: ovulationTestResult == null && nullToAbsent
          ? const Value.absent()
          : Value(ovulationTestResult),
      ovulationSymptomsJson: Value(ovulationSymptomsJson),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory FertilityObservation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FertilityObservation(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      bbtValue: serializer.fromJson<double?>(json['bbtValue']),
      bbtUnit: serializer.fromJson<String>(json['bbtUnit']),
      bbtMeasurementTime: serializer.fromJson<String?>(
        json['bbtMeasurementTime'],
      ),
      cervicalMucus: serializer.fromJson<String?>(json['cervicalMucus']),
      cervicalMucusCustom: serializer.fromJson<String?>(
        json['cervicalMucusCustom'],
      ),
      ovulationTestResult: serializer.fromJson<String?>(
        json['ovulationTestResult'],
      ),
      ovulationSymptomsJson: serializer.fromJson<String>(
        json['ovulationSymptomsJson'],
      ),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'bbtValue': serializer.toJson<double?>(bbtValue),
      'bbtUnit': serializer.toJson<String>(bbtUnit),
      'bbtMeasurementTime': serializer.toJson<String?>(bbtMeasurementTime),
      'cervicalMucus': serializer.toJson<String?>(cervicalMucus),
      'cervicalMucusCustom': serializer.toJson<String?>(cervicalMucusCustom),
      'ovulationTestResult': serializer.toJson<String?>(ovulationTestResult),
      'ovulationSymptomsJson': serializer.toJson<String>(ovulationSymptomsJson),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  FertilityObservation copyWith({
    String? id,
    String? date,
    Value<double?> bbtValue = const Value.absent(),
    String? bbtUnit,
    Value<String?> bbtMeasurementTime = const Value.absent(),
    Value<String?> cervicalMucus = const Value.absent(),
    Value<String?> cervicalMucusCustom = const Value.absent(),
    Value<String?> ovulationTestResult = const Value.absent(),
    String? ovulationSymptomsJson,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => FertilityObservation(
    id: id ?? this.id,
    date: date ?? this.date,
    bbtValue: bbtValue.present ? bbtValue.value : this.bbtValue,
    bbtUnit: bbtUnit ?? this.bbtUnit,
    bbtMeasurementTime: bbtMeasurementTime.present
        ? bbtMeasurementTime.value
        : this.bbtMeasurementTime,
    cervicalMucus: cervicalMucus.present
        ? cervicalMucus.value
        : this.cervicalMucus,
    cervicalMucusCustom: cervicalMucusCustom.present
        ? cervicalMucusCustom.value
        : this.cervicalMucusCustom,
    ovulationTestResult: ovulationTestResult.present
        ? ovulationTestResult.value
        : this.ovulationTestResult,
    ovulationSymptomsJson: ovulationSymptomsJson ?? this.ovulationSymptomsJson,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  FertilityObservation copyWithCompanion(FertilityObservationsCompanion data) {
    return FertilityObservation(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      bbtValue: data.bbtValue.present ? data.bbtValue.value : this.bbtValue,
      bbtUnit: data.bbtUnit.present ? data.bbtUnit.value : this.bbtUnit,
      bbtMeasurementTime: data.bbtMeasurementTime.present
          ? data.bbtMeasurementTime.value
          : this.bbtMeasurementTime,
      cervicalMucus: data.cervicalMucus.present
          ? data.cervicalMucus.value
          : this.cervicalMucus,
      cervicalMucusCustom: data.cervicalMucusCustom.present
          ? data.cervicalMucusCustom.value
          : this.cervicalMucusCustom,
      ovulationTestResult: data.ovulationTestResult.present
          ? data.ovulationTestResult.value
          : this.ovulationTestResult,
      ovulationSymptomsJson: data.ovulationSymptomsJson.present
          ? data.ovulationSymptomsJson.value
          : this.ovulationSymptomsJson,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FertilityObservation(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('bbtValue: $bbtValue, ')
          ..write('bbtUnit: $bbtUnit, ')
          ..write('bbtMeasurementTime: $bbtMeasurementTime, ')
          ..write('cervicalMucus: $cervicalMucus, ')
          ..write('cervicalMucusCustom: $cervicalMucusCustom, ')
          ..write('ovulationTestResult: $ovulationTestResult, ')
          ..write('ovulationSymptomsJson: $ovulationSymptomsJson, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    bbtValue,
    bbtUnit,
    bbtMeasurementTime,
    cervicalMucus,
    cervicalMucusCustom,
    ovulationTestResult,
    ovulationSymptomsJson,
    notes,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FertilityObservation &&
          other.id == this.id &&
          other.date == this.date &&
          other.bbtValue == this.bbtValue &&
          other.bbtUnit == this.bbtUnit &&
          other.bbtMeasurementTime == this.bbtMeasurementTime &&
          other.cervicalMucus == this.cervicalMucus &&
          other.cervicalMucusCustom == this.cervicalMucusCustom &&
          other.ovulationTestResult == this.ovulationTestResult &&
          other.ovulationSymptomsJson == this.ovulationSymptomsJson &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class FertilityObservationsCompanion
    extends UpdateCompanion<FertilityObservation> {
  final Value<String> id;
  final Value<String> date;
  final Value<double?> bbtValue;
  final Value<String> bbtUnit;
  final Value<String?> bbtMeasurementTime;
  final Value<String?> cervicalMucus;
  final Value<String?> cervicalMucusCustom;
  final Value<String?> ovulationTestResult;
  final Value<String> ovulationSymptomsJson;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const FertilityObservationsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.bbtValue = const Value.absent(),
    this.bbtUnit = const Value.absent(),
    this.bbtMeasurementTime = const Value.absent(),
    this.cervicalMucus = const Value.absent(),
    this.cervicalMucusCustom = const Value.absent(),
    this.ovulationTestResult = const Value.absent(),
    this.ovulationSymptomsJson = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FertilityObservationsCompanion.insert({
    required String id,
    required String date,
    this.bbtValue = const Value.absent(),
    this.bbtUnit = const Value.absent(),
    this.bbtMeasurementTime = const Value.absent(),
    this.cervicalMucus = const Value.absent(),
    this.cervicalMucusCustom = const Value.absent(),
    this.ovulationTestResult = const Value.absent(),
    this.ovulationSymptomsJson = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<FertilityObservation> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<double>? bbtValue,
    Expression<String>? bbtUnit,
    Expression<String>? bbtMeasurementTime,
    Expression<String>? cervicalMucus,
    Expression<String>? cervicalMucusCustom,
    Expression<String>? ovulationTestResult,
    Expression<String>? ovulationSymptomsJson,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (bbtValue != null) 'bbt_value': bbtValue,
      if (bbtUnit != null) 'bbt_unit': bbtUnit,
      if (bbtMeasurementTime != null)
        'bbt_measurement_time': bbtMeasurementTime,
      if (cervicalMucus != null) 'cervical_mucus': cervicalMucus,
      if (cervicalMucusCustom != null)
        'cervical_mucus_custom': cervicalMucusCustom,
      if (ovulationTestResult != null)
        'ovulation_test_result': ovulationTestResult,
      if (ovulationSymptomsJson != null)
        'ovulation_symptoms_json': ovulationSymptomsJson,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FertilityObservationsCompanion copyWith({
    Value<String>? id,
    Value<String>? date,
    Value<double?>? bbtValue,
    Value<String>? bbtUnit,
    Value<String?>? bbtMeasurementTime,
    Value<String?>? cervicalMucus,
    Value<String?>? cervicalMucusCustom,
    Value<String?>? ovulationTestResult,
    Value<String>? ovulationSymptomsJson,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return FertilityObservationsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      bbtValue: bbtValue ?? this.bbtValue,
      bbtUnit: bbtUnit ?? this.bbtUnit,
      bbtMeasurementTime: bbtMeasurementTime ?? this.bbtMeasurementTime,
      cervicalMucus: cervicalMucus ?? this.cervicalMucus,
      cervicalMucusCustom: cervicalMucusCustom ?? this.cervicalMucusCustom,
      ovulationTestResult: ovulationTestResult ?? this.ovulationTestResult,
      ovulationSymptomsJson:
          ovulationSymptomsJson ?? this.ovulationSymptomsJson,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (bbtValue.present) {
      map['bbt_value'] = Variable<double>(bbtValue.value);
    }
    if (bbtUnit.present) {
      map['bbt_unit'] = Variable<String>(bbtUnit.value);
    }
    if (bbtMeasurementTime.present) {
      map['bbt_measurement_time'] = Variable<String>(bbtMeasurementTime.value);
    }
    if (cervicalMucus.present) {
      map['cervical_mucus'] = Variable<String>(cervicalMucus.value);
    }
    if (cervicalMucusCustom.present) {
      map['cervical_mucus_custom'] = Variable<String>(
        cervicalMucusCustom.value,
      );
    }
    if (ovulationTestResult.present) {
      map['ovulation_test_result'] = Variable<String>(
        ovulationTestResult.value,
      );
    }
    if (ovulationSymptomsJson.present) {
      map['ovulation_symptoms_json'] = Variable<String>(
        ovulationSymptomsJson.value,
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FertilityObservationsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('bbtValue: $bbtValue, ')
          ..write('bbtUnit: $bbtUnit, ')
          ..write('bbtMeasurementTime: $bbtMeasurementTime, ')
          ..write('cervicalMucus: $cervicalMucus, ')
          ..write('cervicalMucusCustom: $cervicalMucusCustom, ')
          ..write('ovulationTestResult: $ovulationTestResult, ')
          ..write('ovulationSymptomsJson: $ovulationSymptomsJson, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $MenstrualPeriodsTable menstrualPeriods = $MenstrualPeriodsTable(
    this,
  );
  late final $DailyBleedingRecordsTable dailyBleedingRecords =
      $DailyBleedingRecordsTable(this);
  late final $DailySymptomsTable dailySymptoms = $DailySymptomsTable(this);
  late final $MoodRecordsTable moodRecords = $MoodRecordsTable(this);
  late final $DailyNotesTable dailyNotes = $DailyNotesTable(this);
  late final $PredictionHistoriesTable predictionHistories =
      $PredictionHistoriesTable(this);
  late final $SyncMetadataTableTable syncMetadataTable =
      $SyncMetadataTableTable(this);
  late final $PmosScreeningsTable pmosScreenings = $PmosScreeningsTable(this);
  late final $ClinicalRecordsTable clinicalRecords = $ClinicalRecordsTable(
    this,
  );
  late final $PmosClinicalAssessmentsTable pmosClinicalAssessments =
      $PmosClinicalAssessmentsTable(this);
  late final $ResearchConsentRecordsTable researchConsentRecords =
      $ResearchConsentRecordsTable(this);
  late final $IntercourseEventsTable intercourseEvents =
      $IntercourseEventsTable(this);
  late final $EmergencyContraceptionRecordsTable emergencyContraceptionRecords =
      $EmergencyContraceptionRecordsTable(this);
  late final $PregnancyTestRecordsTable pregnancyTestRecords =
      $PregnancyTestRecordsTable(this);
  late final $PregnancyAssessmentSnapshotsTable pregnancyAssessmentSnapshots =
      $PregnancyAssessmentSnapshotsTable(this);
  late final $PregnancyConsentRecordsTable pregnancyConsentRecords =
      $PregnancyConsentRecordsTable(this);
  late final $FertilityObservationsTable fertilityObservations =
      $FertilityObservationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    menstrualPeriods,
    dailyBleedingRecords,
    dailySymptoms,
    moodRecords,
    dailyNotes,
    predictionHistories,
    syncMetadataTable,
    pmosScreenings,
    clinicalRecords,
    pmosClinicalAssessments,
    researchConsentRecords,
    intercourseEvents,
    emergencyContraceptionRecords,
    pregnancyTestRecords,
    pregnancyAssessmentSnapshots,
    pregnancyConsentRecords,
    fertilityObservations,
  ];
}

typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      required String id,
      Value<String?> displayName,
      Value<String?> email,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int?> preferredCycleLength,
      Value<int?> preferredBleedingDuration,
      Value<bool> onboardingCompleted,
      Value<String> themePreference,
      Value<int> rowid,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<String> id,
      Value<String?> displayName,
      Value<String?> email,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int?> preferredCycleLength,
      Value<int?> preferredBleedingDuration,
      Value<bool> onboardingCompleted,
      Value<String> themePreference,
      Value<int> rowid,
    });

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preferredCycleLength => $composableBuilder(
    column: $table.preferredCycleLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preferredBleedingDuration => $composableBuilder(
    column: $table.preferredBleedingDuration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preferredCycleLength => $composableBuilder(
    column: $table.preferredCycleLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preferredBleedingDuration => $composableBuilder(
    column: $table.preferredBleedingDuration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get preferredCycleLength => $composableBuilder(
    column: $table.preferredCycleLength,
    builder: (column) => column,
  );

  GeneratedColumn<int> get preferredBleedingDuration => $composableBuilder(
    column: $table.preferredBleedingDuration,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => column,
  );
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfile,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (
            UserProfile,
            BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
          ),
          UserProfile,
          PrefetchHooks Function()
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> preferredCycleLength = const Value.absent(),
                Value<int?> preferredBleedingDuration = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String> themePreference = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion(
                id: id,
                displayName: displayName,
                email: email,
                createdAt: createdAt,
                updatedAt: updatedAt,
                preferredCycleLength: preferredCycleLength,
                preferredBleedingDuration: preferredBleedingDuration,
                onboardingCompleted: onboardingCompleted,
                themePreference: themePreference,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> displayName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int?> preferredCycleLength = const Value.absent(),
                Value<int?> preferredBleedingDuration = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String> themePreference = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                id: id,
                displayName: displayName,
                email: email,
                createdAt: createdAt,
                updatedAt: updatedAt,
                preferredCycleLength: preferredCycleLength,
                preferredBleedingDuration: preferredBleedingDuration,
                onboardingCompleted: onboardingCompleted,
                themePreference: themePreference,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfilesTable, UserProfile>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserProfilesTable,
                    UserProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfile,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (
        UserProfile,
        BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
      ),
      UserProfile,
      PrefetchHooks Function()
    >;
typedef $$MenstrualPeriodsTableCreateCompanionBuilder =
    MenstrualPeriodsCompanion Function({
      required String id,
      required String startDate,
      Value<String?> endDate,
      Value<String?> flowIntensity,
      Value<String?> notes,
      required String entryMethod,
      Value<bool> isOngoing,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$MenstrualPeriodsTableUpdateCompanionBuilder =
    MenstrualPeriodsCompanion Function({
      Value<String> id,
      Value<String> startDate,
      Value<String?> endDate,
      Value<String?> flowIntensity,
      Value<String?> notes,
      Value<String> entryMethod,
      Value<bool> isOngoing,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$MenstrualPeriodsTableFilterComposer
    extends Composer<_$AppDatabase, $MenstrualPeriodsTable> {
  $$MenstrualPeriodsTableFilterComposer({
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

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flowIntensity => $composableBuilder(
    column: $table.flowIntensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryMethod => $composableBuilder(
    column: $table.entryMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOngoing => $composableBuilder(
    column: $table.isOngoing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MenstrualPeriodsTableOrderingComposer
    extends Composer<_$AppDatabase, $MenstrualPeriodsTable> {
  $$MenstrualPeriodsTableOrderingComposer({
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

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flowIntensity => $composableBuilder(
    column: $table.flowIntensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryMethod => $composableBuilder(
    column: $table.entryMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOngoing => $composableBuilder(
    column: $table.isOngoing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MenstrualPeriodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MenstrualPeriodsTable> {
  $$MenstrualPeriodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get flowIntensity => $composableBuilder(
    column: $table.flowIntensity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get entryMethod => $composableBuilder(
    column: $table.entryMethod,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOngoing =>
      $composableBuilder(column: $table.isOngoing, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$MenstrualPeriodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MenstrualPeriodsTable,
          MenstrualPeriod,
          $$MenstrualPeriodsTableFilterComposer,
          $$MenstrualPeriodsTableOrderingComposer,
          $$MenstrualPeriodsTableAnnotationComposer,
          $$MenstrualPeriodsTableCreateCompanionBuilder,
          $$MenstrualPeriodsTableUpdateCompanionBuilder,
          (
            MenstrualPeriod,
            BaseReferences<
              _$AppDatabase,
              $MenstrualPeriodsTable,
              MenstrualPeriod
            >,
          ),
          MenstrualPeriod,
          PrefetchHooks Function()
        > {
  $$MenstrualPeriodsTableTableManager(
    _$AppDatabase db,
    $MenstrualPeriodsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MenstrualPeriodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MenstrualPeriodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MenstrualPeriodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String?> flowIntensity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> entryMethod = const Value.absent(),
                Value<bool> isOngoing = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MenstrualPeriodsCompanion(
                id: id,
                startDate: startDate,
                endDate: endDate,
                flowIntensity: flowIntensity,
                notes: notes,
                entryMethod: entryMethod,
                isOngoing: isOngoing,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String startDate,
                Value<String?> endDate = const Value.absent(),
                Value<String?> flowIntensity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required String entryMethod,
                Value<bool> isOngoing = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MenstrualPeriodsCompanion.insert(
                id: id,
                startDate: startDate,
                endDate: endDate,
                flowIntensity: flowIntensity,
                notes: notes,
                entryMethod: entryMethod,
                isOngoing: isOngoing,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MenstrualPeriodsTable, MenstrualPeriod>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MenstrualPeriodsTable,
                    MenstrualPeriod
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MenstrualPeriodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MenstrualPeriodsTable,
      MenstrualPeriod,
      $$MenstrualPeriodsTableFilterComposer,
      $$MenstrualPeriodsTableOrderingComposer,
      $$MenstrualPeriodsTableAnnotationComposer,
      $$MenstrualPeriodsTableCreateCompanionBuilder,
      $$MenstrualPeriodsTableUpdateCompanionBuilder,
      (
        MenstrualPeriod,
        BaseReferences<_$AppDatabase, $MenstrualPeriodsTable, MenstrualPeriod>,
      ),
      MenstrualPeriod,
      PrefetchHooks Function()
    >;
typedef $$DailyBleedingRecordsTableCreateCompanionBuilder =
    DailyBleedingRecordsCompanion Function({
      required String id,
      Value<String?> periodId,
      required String date,
      Value<String?> flowIntensity,
      required String bleedingStatus,
      Value<String?> bloodColor,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$DailyBleedingRecordsTableUpdateCompanionBuilder =
    DailyBleedingRecordsCompanion Function({
      Value<String> id,
      Value<String?> periodId,
      Value<String> date,
      Value<String?> flowIntensity,
      Value<String> bleedingStatus,
      Value<String?> bloodColor,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$DailyBleedingRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyBleedingRecordsTable> {
  $$DailyBleedingRecordsTableFilterComposer({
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

  ColumnFilters<String> get periodId => $composableBuilder(
    column: $table.periodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get flowIntensity => $composableBuilder(
    column: $table.flowIntensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bleedingStatus => $composableBuilder(
    column: $table.bleedingStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bloodColor => $composableBuilder(
    column: $table.bloodColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyBleedingRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyBleedingRecordsTable> {
  $$DailyBleedingRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get periodId => $composableBuilder(
    column: $table.periodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get flowIntensity => $composableBuilder(
    column: $table.flowIntensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bleedingStatus => $composableBuilder(
    column: $table.bleedingStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bloodColor => $composableBuilder(
    column: $table.bloodColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyBleedingRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyBleedingRecordsTable> {
  $$DailyBleedingRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get periodId =>
      $composableBuilder(column: $table.periodId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get flowIntensity => $composableBuilder(
    column: $table.flowIntensity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bleedingStatus => $composableBuilder(
    column: $table.bleedingStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bloodColor => $composableBuilder(
    column: $table.bloodColor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$DailyBleedingRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyBleedingRecordsTable,
          DailyBleedingRecord,
          $$DailyBleedingRecordsTableFilterComposer,
          $$DailyBleedingRecordsTableOrderingComposer,
          $$DailyBleedingRecordsTableAnnotationComposer,
          $$DailyBleedingRecordsTableCreateCompanionBuilder,
          $$DailyBleedingRecordsTableUpdateCompanionBuilder,
          (
            DailyBleedingRecord,
            BaseReferences<
              _$AppDatabase,
              $DailyBleedingRecordsTable,
              DailyBleedingRecord
            >,
          ),
          DailyBleedingRecord,
          PrefetchHooks Function()
        > {
  $$DailyBleedingRecordsTableTableManager(
    _$AppDatabase db,
    $DailyBleedingRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyBleedingRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyBleedingRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DailyBleedingRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> periodId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> flowIntensity = const Value.absent(),
                Value<String> bleedingStatus = const Value.absent(),
                Value<String?> bloodColor = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyBleedingRecordsCompanion(
                id: id,
                periodId: periodId,
                date: date,
                flowIntensity: flowIntensity,
                bleedingStatus: bleedingStatus,
                bloodColor: bloodColor,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> periodId = const Value.absent(),
                required String date,
                Value<String?> flowIntensity = const Value.absent(),
                required String bleedingStatus,
                Value<String?> bloodColor = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyBleedingRecordsCompanion.insert(
                id: id,
                periodId: periodId,
                date: date,
                flowIntensity: flowIntensity,
                bleedingStatus: bleedingStatus,
                bloodColor: bloodColor,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyBleedingRecordsTable, DailyBleedingRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyBleedingRecordsTable,
                    DailyBleedingRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyBleedingRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyBleedingRecordsTable,
      DailyBleedingRecord,
      $$DailyBleedingRecordsTableFilterComposer,
      $$DailyBleedingRecordsTableOrderingComposer,
      $$DailyBleedingRecordsTableAnnotationComposer,
      $$DailyBleedingRecordsTableCreateCompanionBuilder,
      $$DailyBleedingRecordsTableUpdateCompanionBuilder,
      (
        DailyBleedingRecord,
        BaseReferences<
          _$AppDatabase,
          $DailyBleedingRecordsTable,
          DailyBleedingRecord
        >,
      ),
      DailyBleedingRecord,
      PrefetchHooks Function()
    >;
typedef $$DailySymptomsTableCreateCompanionBuilder =
    DailySymptomsCompanion Function({
      required String id,
      required String date,
      required String symptomType,
      Value<int> severity,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$DailySymptomsTableUpdateCompanionBuilder =
    DailySymptomsCompanion Function({
      Value<String> id,
      Value<String> date,
      Value<String> symptomType,
      Value<int> severity,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$DailySymptomsTableFilterComposer
    extends Composer<_$AppDatabase, $DailySymptomsTable> {
  $$DailySymptomsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symptomType => $composableBuilder(
    column: $table.symptomType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailySymptomsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailySymptomsTable> {
  $$DailySymptomsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symptomType => $composableBuilder(
    column: $table.symptomType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get severity => $composableBuilder(
    column: $table.severity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailySymptomsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailySymptomsTable> {
  $$DailySymptomsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get symptomType => $composableBuilder(
    column: $table.symptomType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get severity =>
      $composableBuilder(column: $table.severity, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$DailySymptomsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailySymptomsTable,
          DailySymptom,
          $$DailySymptomsTableFilterComposer,
          $$DailySymptomsTableOrderingComposer,
          $$DailySymptomsTableAnnotationComposer,
          $$DailySymptomsTableCreateCompanionBuilder,
          $$DailySymptomsTableUpdateCompanionBuilder,
          (
            DailySymptom,
            BaseReferences<_$AppDatabase, $DailySymptomsTable, DailySymptom>,
          ),
          DailySymptom,
          PrefetchHooks Function()
        > {
  $$DailySymptomsTableTableManager(_$AppDatabase db, $DailySymptomsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailySymptomsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailySymptomsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailySymptomsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> symptomType = const Value.absent(),
                Value<int> severity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailySymptomsCompanion(
                id: id,
                date: date,
                symptomType: symptomType,
                severity: severity,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String date,
                required String symptomType,
                Value<int> severity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailySymptomsCompanion.insert(
                id: id,
                date: date,
                symptomType: symptomType,
                severity: severity,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailySymptomsTable, DailySymptom>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailySymptomsTable,
                    DailySymptom
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailySymptomsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailySymptomsTable,
      DailySymptom,
      $$DailySymptomsTableFilterComposer,
      $$DailySymptomsTableOrderingComposer,
      $$DailySymptomsTableAnnotationComposer,
      $$DailySymptomsTableCreateCompanionBuilder,
      $$DailySymptomsTableUpdateCompanionBuilder,
      (
        DailySymptom,
        BaseReferences<_$AppDatabase, $DailySymptomsTable, DailySymptom>,
      ),
      DailySymptom,
      PrefetchHooks Function()
    >;
typedef $$MoodRecordsTableCreateCompanionBuilder =
    MoodRecordsCompanion Function({
      required String id,
      required String date,
      required String mood,
      Value<int> intensity,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$MoodRecordsTableUpdateCompanionBuilder =
    MoodRecordsCompanion Function({
      Value<String> id,
      Value<String> date,
      Value<String> mood,
      Value<int> intensity,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$MoodRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $MoodRecordsTable> {
  $$MoodRecordsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MoodRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $MoodRecordsTable> {
  $$MoodRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mood => $composableBuilder(
    column: $table.mood,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MoodRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MoodRecordsTable> {
  $$MoodRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get mood =>
      $composableBuilder(column: $table.mood, builder: (column) => column);

  GeneratedColumn<int> get intensity =>
      $composableBuilder(column: $table.intensity, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$MoodRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MoodRecordsTable,
          MoodRecord,
          $$MoodRecordsTableFilterComposer,
          $$MoodRecordsTableOrderingComposer,
          $$MoodRecordsTableAnnotationComposer,
          $$MoodRecordsTableCreateCompanionBuilder,
          $$MoodRecordsTableUpdateCompanionBuilder,
          (
            MoodRecord,
            BaseReferences<_$AppDatabase, $MoodRecordsTable, MoodRecord>,
          ),
          MoodRecord,
          PrefetchHooks Function()
        > {
  $$MoodRecordsTableTableManager(_$AppDatabase db, $MoodRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoodRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoodRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoodRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> mood = const Value.absent(),
                Value<int> intensity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoodRecordsCompanion(
                id: id,
                date: date,
                mood: mood,
                intensity: intensity,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String date,
                required String mood,
                Value<int> intensity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoodRecordsCompanion.insert(
                id: id,
                date: date,
                mood: mood,
                intensity: intensity,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoodRecordsTable, MoodRecord>(table),
                  BaseReferences<_$AppDatabase, $MoodRecordsTable, MoodRecord>(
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

typedef $$MoodRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MoodRecordsTable,
      MoodRecord,
      $$MoodRecordsTableFilterComposer,
      $$MoodRecordsTableOrderingComposer,
      $$MoodRecordsTableAnnotationComposer,
      $$MoodRecordsTableCreateCompanionBuilder,
      $$MoodRecordsTableUpdateCompanionBuilder,
      (
        MoodRecord,
        BaseReferences<_$AppDatabase, $MoodRecordsTable, MoodRecord>,
      ),
      MoodRecord,
      PrefetchHooks Function()
    >;
typedef $$DailyNotesTableCreateCompanionBuilder = DailyNotesCompanion Function({
  required String id,
  required String date,
  required String content,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$DailyNotesTableUpdateCompanionBuilder = DailyNotesCompanion Function({
  Value<String> id,
  Value<String> date,
  Value<String> content,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$DailyNotesTableFilterComposer
    extends Composer<_$AppDatabase, $DailyNotesTable> {
  $$DailyNotesTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyNotesTable> {
  $$DailyNotesTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyNotesTable> {
  $$DailyNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$DailyNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyNotesTable,
          DailyNote,
          $$DailyNotesTableFilterComposer,
          $$DailyNotesTableOrderingComposer,
          $$DailyNotesTableAnnotationComposer,
          $$DailyNotesTableCreateCompanionBuilder,
          $$DailyNotesTableUpdateCompanionBuilder,
          (
            DailyNote,
            BaseReferences<_$AppDatabase, $DailyNotesTable, DailyNote>,
          ),
          DailyNote,
          PrefetchHooks Function()
        > {
  $$DailyNotesTableTableManager(_$AppDatabase db, $DailyNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyNotesCompanion(
                id: id,
                date: date,
                content: content,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String date,
                required String content,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyNotesCompanion.insert(
                id: id,
                date: date,
                content: content,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyNotesTable, DailyNote>(table),
                  BaseReferences<_$AppDatabase, $DailyNotesTable, DailyNote>(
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

typedef $$DailyNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyNotesTable,
      DailyNote,
      $$DailyNotesTableFilterComposer,
      $$DailyNotesTableOrderingComposer,
      $$DailyNotesTableAnnotationComposer,
      $$DailyNotesTableCreateCompanionBuilder,
      $$DailyNotesTableUpdateCompanionBuilder,
      (DailyNote, BaseReferences<_$AppDatabase, $DailyNotesTable, DailyNote>),
      DailyNote,
      PrefetchHooks Function()
    >;
typedef $$PredictionHistoriesTableCreateCompanionBuilder =
    PredictionHistoriesCompanion Function({
      required String id,
      required DateTime generatedAt,
      Value<String?> predictedNextPeriodDate,
      Value<int?> predictedCycleLength,
      Value<int?> predictedBleedingDuration,
      Value<String?> earliestEstimatedDate,
      Value<String?> latestEstimatedDate,
      required String variability,
      required String confidenceLevel,
      required String algorithmVersion,
      Value<int> validCycleCount,
      Value<int> rowid,
    });
typedef $$PredictionHistoriesTableUpdateCompanionBuilder =
    PredictionHistoriesCompanion Function({
      Value<String> id,
      Value<DateTime> generatedAt,
      Value<String?> predictedNextPeriodDate,
      Value<int?> predictedCycleLength,
      Value<int?> predictedBleedingDuration,
      Value<String?> earliestEstimatedDate,
      Value<String?> latestEstimatedDate,
      Value<String> variability,
      Value<String> confidenceLevel,
      Value<String> algorithmVersion,
      Value<int> validCycleCount,
      Value<int> rowid,
    });

class $$PredictionHistoriesTableFilterComposer
    extends Composer<_$AppDatabase, $PredictionHistoriesTable> {
  $$PredictionHistoriesTableFilterComposer({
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

  ColumnFilters<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get predictedNextPeriodDate => $composableBuilder(
    column: $table.predictedNextPeriodDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get predictedCycleLength => $composableBuilder(
    column: $table.predictedCycleLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get predictedBleedingDuration => $composableBuilder(
    column: $table.predictedBleedingDuration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get earliestEstimatedDate => $composableBuilder(
    column: $table.earliestEstimatedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestEstimatedDate => $composableBuilder(
    column: $table.latestEstimatedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variability => $composableBuilder(
    column: $table.variability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidenceLevel => $composableBuilder(
    column: $table.confidenceLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validCycleCount => $composableBuilder(
    column: $table.validCycleCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PredictionHistoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PredictionHistoriesTable> {
  $$PredictionHistoriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get predictedNextPeriodDate => $composableBuilder(
    column: $table.predictedNextPeriodDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get predictedCycleLength => $composableBuilder(
    column: $table.predictedCycleLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get predictedBleedingDuration => $composableBuilder(
    column: $table.predictedBleedingDuration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get earliestEstimatedDate => $composableBuilder(
    column: $table.earliestEstimatedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestEstimatedDate => $composableBuilder(
    column: $table.latestEstimatedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variability => $composableBuilder(
    column: $table.variability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidenceLevel => $composableBuilder(
    column: $table.confidenceLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validCycleCount => $composableBuilder(
    column: $table.validCycleCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PredictionHistoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PredictionHistoriesTable> {
  $$PredictionHistoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get predictedNextPeriodDate => $composableBuilder(
    column: $table.predictedNextPeriodDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get predictedCycleLength => $composableBuilder(
    column: $table.predictedCycleLength,
    builder: (column) => column,
  );

  GeneratedColumn<int> get predictedBleedingDuration => $composableBuilder(
    column: $table.predictedBleedingDuration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get earliestEstimatedDate => $composableBuilder(
    column: $table.earliestEstimatedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get latestEstimatedDate => $composableBuilder(
    column: $table.latestEstimatedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variability => $composableBuilder(
    column: $table.variability,
    builder: (column) => column,
  );

  GeneratedColumn<String> get confidenceLevel => $composableBuilder(
    column: $table.confidenceLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get algorithmVersion => $composableBuilder(
    column: $table.algorithmVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get validCycleCount => $composableBuilder(
    column: $table.validCycleCount,
    builder: (column) => column,
  );
}

class $$PredictionHistoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PredictionHistoriesTable,
          PredictionHistory,
          $$PredictionHistoriesTableFilterComposer,
          $$PredictionHistoriesTableOrderingComposer,
          $$PredictionHistoriesTableAnnotationComposer,
          $$PredictionHistoriesTableCreateCompanionBuilder,
          $$PredictionHistoriesTableUpdateCompanionBuilder,
          (
            PredictionHistory,
            BaseReferences<
              _$AppDatabase,
              $PredictionHistoriesTable,
              PredictionHistory
            >,
          ),
          PredictionHistory,
          PrefetchHooks Function()
        > {
  $$PredictionHistoriesTableTableManager(
    _$AppDatabase db,
    $PredictionHistoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PredictionHistoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PredictionHistoriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PredictionHistoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> generatedAt = const Value.absent(),
                Value<String?> predictedNextPeriodDate = const Value.absent(),
                Value<int?> predictedCycleLength = const Value.absent(),
                Value<int?> predictedBleedingDuration = const Value.absent(),
                Value<String?> earliestEstimatedDate = const Value.absent(),
                Value<String?> latestEstimatedDate = const Value.absent(),
                Value<String> variability = const Value.absent(),
                Value<String> confidenceLevel = const Value.absent(),
                Value<String> algorithmVersion = const Value.absent(),
                Value<int> validCycleCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PredictionHistoriesCompanion(
                id: id,
                generatedAt: generatedAt,
                predictedNextPeriodDate: predictedNextPeriodDate,
                predictedCycleLength: predictedCycleLength,
                predictedBleedingDuration: predictedBleedingDuration,
                earliestEstimatedDate: earliestEstimatedDate,
                latestEstimatedDate: latestEstimatedDate,
                variability: variability,
                confidenceLevel: confidenceLevel,
                algorithmVersion: algorithmVersion,
                validCycleCount: validCycleCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime generatedAt,
                Value<String?> predictedNextPeriodDate = const Value.absent(),
                Value<int?> predictedCycleLength = const Value.absent(),
                Value<int?> predictedBleedingDuration = const Value.absent(),
                Value<String?> earliestEstimatedDate = const Value.absent(),
                Value<String?> latestEstimatedDate = const Value.absent(),
                required String variability,
                required String confidenceLevel,
                required String algorithmVersion,
                Value<int> validCycleCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PredictionHistoriesCompanion.insert(
                id: id,
                generatedAt: generatedAt,
                predictedNextPeriodDate: predictedNextPeriodDate,
                predictedCycleLength: predictedCycleLength,
                predictedBleedingDuration: predictedBleedingDuration,
                earliestEstimatedDate: earliestEstimatedDate,
                latestEstimatedDate: latestEstimatedDate,
                variability: variability,
                confidenceLevel: confidenceLevel,
                algorithmVersion: algorithmVersion,
                validCycleCount: validCycleCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PredictionHistoriesTable, PredictionHistory>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PredictionHistoriesTable,
                    PredictionHistory
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PredictionHistoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PredictionHistoriesTable,
      PredictionHistory,
      $$PredictionHistoriesTableFilterComposer,
      $$PredictionHistoriesTableOrderingComposer,
      $$PredictionHistoriesTableAnnotationComposer,
      $$PredictionHistoriesTableCreateCompanionBuilder,
      $$PredictionHistoriesTableUpdateCompanionBuilder,
      (
        PredictionHistory,
        BaseReferences<
          _$AppDatabase,
          $PredictionHistoriesTable,
          PredictionHistory
        >,
      ),
      PredictionHistory,
      PrefetchHooks Function()
    >;
typedef $$SyncMetadataTableTableCreateCompanionBuilder =
    SyncMetadataTableCompanion Function({
      required String id,
      required String deviceId,
      Value<DateTime?> lastSuccessfulSync,
      Value<String?> remoteFileId,
      Value<String?> remoteRevision,
      Value<int> localRevision,
      required String syncStatus,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SyncMetadataTableTableUpdateCompanionBuilder =
    SyncMetadataTableCompanion Function({
      Value<String> id,
      Value<String> deviceId,
      Value<DateTime?> lastSuccessfulSync,
      Value<String?> remoteFileId,
      Value<String?> remoteRevision,
      Value<int> localRevision,
      Value<String> syncStatus,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SyncMetadataTableTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTableTable> {
  $$SyncMetadataTableTableFilterComposer({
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

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSuccessfulSync => $composableBuilder(
    column: $table.lastSuccessfulSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localRevision => $composableBuilder(
    column: $table.localRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetadataTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTableTable> {
  $$SyncMetadataTableTableOrderingComposer({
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

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSuccessfulSync => $composableBuilder(
    column: $table.lastSuccessfulSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localRevision => $composableBuilder(
    column: $table.localRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetadataTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTableTable> {
  $$SyncMetadataTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSuccessfulSync => $composableBuilder(
    column: $table.lastSuccessfulSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get localRevision => $composableBuilder(
    column: $table.localRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncMetadataTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncMetadataTableTable,
          SyncMetadataTableData,
          $$SyncMetadataTableTableFilterComposer,
          $$SyncMetadataTableTableOrderingComposer,
          $$SyncMetadataTableTableAnnotationComposer,
          $$SyncMetadataTableTableCreateCompanionBuilder,
          $$SyncMetadataTableTableUpdateCompanionBuilder,
          (
            SyncMetadataTableData,
            BaseReferences<
              _$AppDatabase,
              $SyncMetadataTableTable,
              SyncMetadataTableData
            >,
          ),
          SyncMetadataTableData,
          PrefetchHooks Function()
        > {
  $$SyncMetadataTableTableTableManager(
    _$AppDatabase db,
    $SyncMetadataTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<DateTime?> lastSuccessfulSync = const Value.absent(),
                Value<String?> remoteFileId = const Value.absent(),
                Value<String?> remoteRevision = const Value.absent(),
                Value<int> localRevision = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataTableCompanion(
                id: id,
                deviceId: deviceId,
                lastSuccessfulSync: lastSuccessfulSync,
                remoteFileId: remoteFileId,
                remoteRevision: remoteRevision,
                localRevision: localRevision,
                syncStatus: syncStatus,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String deviceId,
                Value<DateTime?> lastSuccessfulSync = const Value.absent(),
                Value<String?> remoteFileId = const Value.absent(),
                Value<String?> remoteRevision = const Value.absent(),
                Value<int> localRevision = const Value.absent(),
                required String syncStatus,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncMetadataTableCompanion.insert(
                id: id,
                deviceId: deviceId,
                lastSuccessfulSync: lastSuccessfulSync,
                remoteFileId: remoteFileId,
                remoteRevision: remoteRevision,
                localRevision: localRevision,
                syncStatus: syncStatus,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetadataTableTable, SyncMetadataTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncMetadataTableTable,
                    SyncMetadataTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetadataTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncMetadataTableTable,
      SyncMetadataTableData,
      $$SyncMetadataTableTableFilterComposer,
      $$SyncMetadataTableTableOrderingComposer,
      $$SyncMetadataTableTableAnnotationComposer,
      $$SyncMetadataTableTableCreateCompanionBuilder,
      $$SyncMetadataTableTableUpdateCompanionBuilder,
      (
        SyncMetadataTableData,
        BaseReferences<
          _$AppDatabase,
          $SyncMetadataTableTable,
          SyncMetadataTableData
        >,
      ),
      SyncMetadataTableData,
      PrefetchHooks Function()
    >;
typedef $$PmosScreeningsTableCreateCompanionBuilder =
    PmosScreeningsCompanion Function({
      required String id,
      required String status,
      required String answersJson,
      Value<String?> resultCategory,
      Value<String?> resultSummaryJson,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PmosScreeningsTableUpdateCompanionBuilder =
    PmosScreeningsCompanion Function({
      Value<String> id,
      Value<String> status,
      Value<String> answersJson,
      Value<String?> resultCategory,
      Value<String?> resultSummaryJson,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$PmosScreeningsTableFilterComposer
    extends Composer<_$AppDatabase, $PmosScreeningsTable> {
  $$PmosScreeningsTableFilterComposer({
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

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultCategory => $composableBuilder(
    column: $table.resultCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultSummaryJson => $composableBuilder(
    column: $table.resultSummaryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PmosScreeningsTableOrderingComposer
    extends Composer<_$AppDatabase, $PmosScreeningsTable> {
  $$PmosScreeningsTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultCategory => $composableBuilder(
    column: $table.resultCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultSummaryJson => $composableBuilder(
    column: $table.resultSummaryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PmosScreeningsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PmosScreeningsTable> {
  $$PmosScreeningsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultCategory => $composableBuilder(
    column: $table.resultCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultSummaryJson => $composableBuilder(
    column: $table.resultSummaryJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PmosScreeningsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PmosScreeningsTable,
          PmosScreening,
          $$PmosScreeningsTableFilterComposer,
          $$PmosScreeningsTableOrderingComposer,
          $$PmosScreeningsTableAnnotationComposer,
          $$PmosScreeningsTableCreateCompanionBuilder,
          $$PmosScreeningsTableUpdateCompanionBuilder,
          (
            PmosScreening,
            BaseReferences<_$AppDatabase, $PmosScreeningsTable, PmosScreening>,
          ),
          PmosScreening,
          PrefetchHooks Function()
        > {
  $$PmosScreeningsTableTableManager(
    _$AppDatabase db,
    $PmosScreeningsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PmosScreeningsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PmosScreeningsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PmosScreeningsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> answersJson = const Value.absent(),
                Value<String?> resultCategory = const Value.absent(),
                Value<String?> resultSummaryJson = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PmosScreeningsCompanion(
                id: id,
                status: status,
                answersJson: answersJson,
                resultCategory: resultCategory,
                resultSummaryJson: resultSummaryJson,
                startedAt: startedAt,
                completedAt: completedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String status,
                required String answersJson,
                Value<String?> resultCategory = const Value.absent(),
                Value<String?> resultSummaryJson = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PmosScreeningsCompanion.insert(
                id: id,
                status: status,
                answersJson: answersJson,
                resultCategory: resultCategory,
                resultSummaryJson: resultSummaryJson,
                startedAt: startedAt,
                completedAt: completedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PmosScreeningsTable, PmosScreening>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PmosScreeningsTable,
                    PmosScreening
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PmosScreeningsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PmosScreeningsTable,
      PmosScreening,
      $$PmosScreeningsTableFilterComposer,
      $$PmosScreeningsTableOrderingComposer,
      $$PmosScreeningsTableAnnotationComposer,
      $$PmosScreeningsTableCreateCompanionBuilder,
      $$PmosScreeningsTableUpdateCompanionBuilder,
      (
        PmosScreening,
        BaseReferences<_$AppDatabase, $PmosScreeningsTable, PmosScreening>,
      ),
      PmosScreening,
      PrefetchHooks Function()
    >;
typedef $$ClinicalRecordsTableCreateCompanionBuilder =
    ClinicalRecordsCompanion Function({
      required String id,
      Value<String?> priorPmosDiagnosis,
      Value<String?> diagnosisTerminology,
      Value<String?> diagnosisDate,
      Value<String?> doctorAssessment,
      Value<String?> ultrasoundFindings,
      Value<String?> hormonalTestResults,
      Value<String?> metabolicTestResults,
      Value<String?> medicationHistory,
      Value<String?> otherMedicalHistory,
      Value<String> sourceType,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$ClinicalRecordsTableUpdateCompanionBuilder =
    ClinicalRecordsCompanion Function({
      Value<String> id,
      Value<String?> priorPmosDiagnosis,
      Value<String?> diagnosisTerminology,
      Value<String?> diagnosisDate,
      Value<String?> doctorAssessment,
      Value<String?> ultrasoundFindings,
      Value<String?> hormonalTestResults,
      Value<String?> metabolicTestResults,
      Value<String?> medicationHistory,
      Value<String?> otherMedicalHistory,
      Value<String> sourceType,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$ClinicalRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ClinicalRecordsTable> {
  $$ClinicalRecordsTableFilterComposer({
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

  ColumnFilters<String> get priorPmosDiagnosis => $composableBuilder(
    column: $table.priorPmosDiagnosis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagnosisTerminology => $composableBuilder(
    column: $table.diagnosisTerminology,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diagnosisDate => $composableBuilder(
    column: $table.diagnosisDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doctorAssessment => $composableBuilder(
    column: $table.doctorAssessment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultrasoundFindings => $composableBuilder(
    column: $table.ultrasoundFindings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hormonalTestResults => $composableBuilder(
    column: $table.hormonalTestResults,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metabolicTestResults => $composableBuilder(
    column: $table.metabolicTestResults,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicationHistory => $composableBuilder(
    column: $table.medicationHistory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get otherMedicalHistory => $composableBuilder(
    column: $table.otherMedicalHistory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ClinicalRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClinicalRecordsTable> {
  $$ClinicalRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get priorPmosDiagnosis => $composableBuilder(
    column: $table.priorPmosDiagnosis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagnosisTerminology => $composableBuilder(
    column: $table.diagnosisTerminology,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diagnosisDate => $composableBuilder(
    column: $table.diagnosisDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doctorAssessment => $composableBuilder(
    column: $table.doctorAssessment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultrasoundFindings => $composableBuilder(
    column: $table.ultrasoundFindings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hormonalTestResults => $composableBuilder(
    column: $table.hormonalTestResults,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metabolicTestResults => $composableBuilder(
    column: $table.metabolicTestResults,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicationHistory => $composableBuilder(
    column: $table.medicationHistory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get otherMedicalHistory => $composableBuilder(
    column: $table.otherMedicalHistory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ClinicalRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClinicalRecordsTable> {
  $$ClinicalRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get priorPmosDiagnosis => $composableBuilder(
    column: $table.priorPmosDiagnosis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get diagnosisTerminology => $composableBuilder(
    column: $table.diagnosisTerminology,
    builder: (column) => column,
  );

  GeneratedColumn<String> get diagnosisDate => $composableBuilder(
    column: $table.diagnosisDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get doctorAssessment => $composableBuilder(
    column: $table.doctorAssessment,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ultrasoundFindings => $composableBuilder(
    column: $table.ultrasoundFindings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hormonalTestResults => $composableBuilder(
    column: $table.hormonalTestResults,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metabolicTestResults => $composableBuilder(
    column: $table.metabolicTestResults,
    builder: (column) => column,
  );

  GeneratedColumn<String> get medicationHistory => $composableBuilder(
    column: $table.medicationHistory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get otherMedicalHistory => $composableBuilder(
    column: $table.otherMedicalHistory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ClinicalRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClinicalRecordsTable,
          ClinicalRecord,
          $$ClinicalRecordsTableFilterComposer,
          $$ClinicalRecordsTableOrderingComposer,
          $$ClinicalRecordsTableAnnotationComposer,
          $$ClinicalRecordsTableCreateCompanionBuilder,
          $$ClinicalRecordsTableUpdateCompanionBuilder,
          (
            ClinicalRecord,
            BaseReferences<
              _$AppDatabase,
              $ClinicalRecordsTable,
              ClinicalRecord
            >,
          ),
          ClinicalRecord,
          PrefetchHooks Function()
        > {
  $$ClinicalRecordsTableTableManager(
    _$AppDatabase db,
    $ClinicalRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClinicalRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClinicalRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClinicalRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> priorPmosDiagnosis = const Value.absent(),
                Value<String?> diagnosisTerminology = const Value.absent(),
                Value<String?> diagnosisDate = const Value.absent(),
                Value<String?> doctorAssessment = const Value.absent(),
                Value<String?> ultrasoundFindings = const Value.absent(),
                Value<String?> hormonalTestResults = const Value.absent(),
                Value<String?> metabolicTestResults = const Value.absent(),
                Value<String?> medicationHistory = const Value.absent(),
                Value<String?> otherMedicalHistory = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClinicalRecordsCompanion(
                id: id,
                priorPmosDiagnosis: priorPmosDiagnosis,
                diagnosisTerminology: diagnosisTerminology,
                diagnosisDate: diagnosisDate,
                doctorAssessment: doctorAssessment,
                ultrasoundFindings: ultrasoundFindings,
                hormonalTestResults: hormonalTestResults,
                metabolicTestResults: metabolicTestResults,
                medicationHistory: medicationHistory,
                otherMedicalHistory: otherMedicalHistory,
                sourceType: sourceType,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> priorPmosDiagnosis = const Value.absent(),
                Value<String?> diagnosisTerminology = const Value.absent(),
                Value<String?> diagnosisDate = const Value.absent(),
                Value<String?> doctorAssessment = const Value.absent(),
                Value<String?> ultrasoundFindings = const Value.absent(),
                Value<String?> hormonalTestResults = const Value.absent(),
                Value<String?> metabolicTestResults = const Value.absent(),
                Value<String?> medicationHistory = const Value.absent(),
                Value<String?> otherMedicalHistory = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ClinicalRecordsCompanion.insert(
                id: id,
                priorPmosDiagnosis: priorPmosDiagnosis,
                diagnosisTerminology: diagnosisTerminology,
                diagnosisDate: diagnosisDate,
                doctorAssessment: doctorAssessment,
                ultrasoundFindings: ultrasoundFindings,
                hormonalTestResults: hormonalTestResults,
                metabolicTestResults: metabolicTestResults,
                medicationHistory: medicationHistory,
                otherMedicalHistory: otherMedicalHistory,
                sourceType: sourceType,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClinicalRecordsTable, ClinicalRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ClinicalRecordsTable,
                    ClinicalRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ClinicalRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClinicalRecordsTable,
      ClinicalRecord,
      $$ClinicalRecordsTableFilterComposer,
      $$ClinicalRecordsTableOrderingComposer,
      $$ClinicalRecordsTableAnnotationComposer,
      $$ClinicalRecordsTableCreateCompanionBuilder,
      $$ClinicalRecordsTableUpdateCompanionBuilder,
      (
        ClinicalRecord,
        BaseReferences<_$AppDatabase, $ClinicalRecordsTable, ClinicalRecord>,
      ),
      ClinicalRecord,
      PrefetchHooks Function()
    >;
typedef $$PmosClinicalAssessmentsTableCreateCompanionBuilder =
    PmosClinicalAssessmentsCompanion Function({
      required String id,
      Value<String> physicalAssessmentsJson,
      Value<String> labTestsJson,
      Value<String?> ultrasoundExamDate,
      Value<bool?> ultrasoundMorphologyAssessed,
      Value<String?> ultrasoundFindings,
      Value<String?> ultrasoundMeasurements,
      Value<String?> amhTestDate,
      Value<String?> amhResultValue,
      Value<String?> amhUnit,
      Value<String?> amhReferenceInfo,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PmosClinicalAssessmentsTableUpdateCompanionBuilder =
    PmosClinicalAssessmentsCompanion Function({
      Value<String> id,
      Value<String> physicalAssessmentsJson,
      Value<String> labTestsJson,
      Value<String?> ultrasoundExamDate,
      Value<bool?> ultrasoundMorphologyAssessed,
      Value<String?> ultrasoundFindings,
      Value<String?> ultrasoundMeasurements,
      Value<String?> amhTestDate,
      Value<String?> amhResultValue,
      Value<String?> amhUnit,
      Value<String?> amhReferenceInfo,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$PmosClinicalAssessmentsTableFilterComposer
    extends Composer<_$AppDatabase, $PmosClinicalAssessmentsTable> {
  $$PmosClinicalAssessmentsTableFilterComposer({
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

  ColumnFilters<String> get physicalAssessmentsJson => $composableBuilder(
    column: $table.physicalAssessmentsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labTestsJson => $composableBuilder(
    column: $table.labTestsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultrasoundExamDate => $composableBuilder(
    column: $table.ultrasoundExamDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ultrasoundMorphologyAssessed => $composableBuilder(
    column: $table.ultrasoundMorphologyAssessed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultrasoundFindings => $composableBuilder(
    column: $table.ultrasoundFindings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultrasoundMeasurements => $composableBuilder(
    column: $table.ultrasoundMeasurements,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amhTestDate => $composableBuilder(
    column: $table.amhTestDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amhResultValue => $composableBuilder(
    column: $table.amhResultValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amhUnit => $composableBuilder(
    column: $table.amhUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amhReferenceInfo => $composableBuilder(
    column: $table.amhReferenceInfo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PmosClinicalAssessmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PmosClinicalAssessmentsTable> {
  $$PmosClinicalAssessmentsTableOrderingComposer({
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

  ColumnOrderings<String> get physicalAssessmentsJson => $composableBuilder(
    column: $table.physicalAssessmentsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labTestsJson => $composableBuilder(
    column: $table.labTestsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultrasoundExamDate => $composableBuilder(
    column: $table.ultrasoundExamDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ultrasoundMorphologyAssessed => $composableBuilder(
    column: $table.ultrasoundMorphologyAssessed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultrasoundFindings => $composableBuilder(
    column: $table.ultrasoundFindings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultrasoundMeasurements => $composableBuilder(
    column: $table.ultrasoundMeasurements,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amhTestDate => $composableBuilder(
    column: $table.amhTestDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amhResultValue => $composableBuilder(
    column: $table.amhResultValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amhUnit => $composableBuilder(
    column: $table.amhUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amhReferenceInfo => $composableBuilder(
    column: $table.amhReferenceInfo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PmosClinicalAssessmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PmosClinicalAssessmentsTable> {
  $$PmosClinicalAssessmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get physicalAssessmentsJson => $composableBuilder(
    column: $table.physicalAssessmentsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get labTestsJson => $composableBuilder(
    column: $table.labTestsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ultrasoundExamDate => $composableBuilder(
    column: $table.ultrasoundExamDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ultrasoundMorphologyAssessed => $composableBuilder(
    column: $table.ultrasoundMorphologyAssessed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ultrasoundFindings => $composableBuilder(
    column: $table.ultrasoundFindings,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ultrasoundMeasurements => $composableBuilder(
    column: $table.ultrasoundMeasurements,
    builder: (column) => column,
  );

  GeneratedColumn<String> get amhTestDate => $composableBuilder(
    column: $table.amhTestDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get amhResultValue => $composableBuilder(
    column: $table.amhResultValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get amhUnit =>
      $composableBuilder(column: $table.amhUnit, builder: (column) => column);

  GeneratedColumn<String> get amhReferenceInfo => $composableBuilder(
    column: $table.amhReferenceInfo,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PmosClinicalAssessmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PmosClinicalAssessmentsTable,
          PmosClinicalAssessment,
          $$PmosClinicalAssessmentsTableFilterComposer,
          $$PmosClinicalAssessmentsTableOrderingComposer,
          $$PmosClinicalAssessmentsTableAnnotationComposer,
          $$PmosClinicalAssessmentsTableCreateCompanionBuilder,
          $$PmosClinicalAssessmentsTableUpdateCompanionBuilder,
          (
            PmosClinicalAssessment,
            BaseReferences<
              _$AppDatabase,
              $PmosClinicalAssessmentsTable,
              PmosClinicalAssessment
            >,
          ),
          PmosClinicalAssessment,
          PrefetchHooks Function()
        > {
  $$PmosClinicalAssessmentsTableTableManager(
    _$AppDatabase db,
    $PmosClinicalAssessmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PmosClinicalAssessmentsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PmosClinicalAssessmentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PmosClinicalAssessmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> physicalAssessmentsJson = const Value.absent(),
                Value<String> labTestsJson = const Value.absent(),
                Value<String?> ultrasoundExamDate = const Value.absent(),
                Value<bool?> ultrasoundMorphologyAssessed =
                    const Value.absent(),
                Value<String?> ultrasoundFindings = const Value.absent(),
                Value<String?> ultrasoundMeasurements = const Value.absent(),
                Value<String?> amhTestDate = const Value.absent(),
                Value<String?> amhResultValue = const Value.absent(),
                Value<String?> amhUnit = const Value.absent(),
                Value<String?> amhReferenceInfo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PmosClinicalAssessmentsCompanion(
                id: id,
                physicalAssessmentsJson: physicalAssessmentsJson,
                labTestsJson: labTestsJson,
                ultrasoundExamDate: ultrasoundExamDate,
                ultrasoundMorphologyAssessed: ultrasoundMorphologyAssessed,
                ultrasoundFindings: ultrasoundFindings,
                ultrasoundMeasurements: ultrasoundMeasurements,
                amhTestDate: amhTestDate,
                amhResultValue: amhResultValue,
                amhUnit: amhUnit,
                amhReferenceInfo: amhReferenceInfo,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> physicalAssessmentsJson = const Value.absent(),
                Value<String> labTestsJson = const Value.absent(),
                Value<String?> ultrasoundExamDate = const Value.absent(),
                Value<bool?> ultrasoundMorphologyAssessed =
                    const Value.absent(),
                Value<String?> ultrasoundFindings = const Value.absent(),
                Value<String?> ultrasoundMeasurements = const Value.absent(),
                Value<String?> amhTestDate = const Value.absent(),
                Value<String?> amhResultValue = const Value.absent(),
                Value<String?> amhUnit = const Value.absent(),
                Value<String?> amhReferenceInfo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PmosClinicalAssessmentsCompanion.insert(
                id: id,
                physicalAssessmentsJson: physicalAssessmentsJson,
                labTestsJson: labTestsJson,
                ultrasoundExamDate: ultrasoundExamDate,
                ultrasoundMorphologyAssessed: ultrasoundMorphologyAssessed,
                ultrasoundFindings: ultrasoundFindings,
                ultrasoundMeasurements: ultrasoundMeasurements,
                amhTestDate: amhTestDate,
                amhResultValue: amhResultValue,
                amhUnit: amhUnit,
                amhReferenceInfo: amhReferenceInfo,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PmosClinicalAssessmentsTable,
                    PmosClinicalAssessment
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PmosClinicalAssessmentsTable,
                    PmosClinicalAssessment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PmosClinicalAssessmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PmosClinicalAssessmentsTable,
      PmosClinicalAssessment,
      $$PmosClinicalAssessmentsTableFilterComposer,
      $$PmosClinicalAssessmentsTableOrderingComposer,
      $$PmosClinicalAssessmentsTableAnnotationComposer,
      $$PmosClinicalAssessmentsTableCreateCompanionBuilder,
      $$PmosClinicalAssessmentsTableUpdateCompanionBuilder,
      (
        PmosClinicalAssessment,
        BaseReferences<
          _$AppDatabase,
          $PmosClinicalAssessmentsTable,
          PmosClinicalAssessment
        >,
      ),
      PmosClinicalAssessment,
      PrefetchHooks Function()
    >;
typedef $$ResearchConsentRecordsTableCreateCompanionBuilder =
    ResearchConsentRecordsCompanion Function({
      required String id,
      Value<bool> isConsented,
      Value<String> scope,
      Value<String> consentVersion,
      Value<DateTime?> grantedAt,
      Value<DateTime?> withdrawnAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ResearchConsentRecordsTableUpdateCompanionBuilder =
    ResearchConsentRecordsCompanion Function({
      Value<String> id,
      Value<bool> isConsented,
      Value<String> scope,
      Value<String> consentVersion,
      Value<DateTime?> grantedAt,
      Value<DateTime?> withdrawnAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ResearchConsentRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ResearchConsentRecordsTable> {
  $$ResearchConsentRecordsTableFilterComposer({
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

  ColumnFilters<bool> get isConsented => $composableBuilder(
    column: $table.isConsented,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ResearchConsentRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ResearchConsentRecordsTable> {
  $$ResearchConsentRecordsTableOrderingComposer({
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

  ColumnOrderings<bool> get isConsented => $composableBuilder(
    column: $table.isConsented,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ResearchConsentRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResearchConsentRecordsTable> {
  $$ResearchConsentRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isConsented => $composableBuilder(
    column: $table.isConsented,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get grantedAt =>
      $composableBuilder(column: $table.grantedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ResearchConsentRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResearchConsentRecordsTable,
          ResearchConsentRecord,
          $$ResearchConsentRecordsTableFilterComposer,
          $$ResearchConsentRecordsTableOrderingComposer,
          $$ResearchConsentRecordsTableAnnotationComposer,
          $$ResearchConsentRecordsTableCreateCompanionBuilder,
          $$ResearchConsentRecordsTableUpdateCompanionBuilder,
          (
            ResearchConsentRecord,
            BaseReferences<
              _$AppDatabase,
              $ResearchConsentRecordsTable,
              ResearchConsentRecord
            >,
          ),
          ResearchConsentRecord,
          PrefetchHooks Function()
        > {
  $$ResearchConsentRecordsTableTableManager(
    _$AppDatabase db,
    $ResearchConsentRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResearchConsentRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ResearchConsentRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ResearchConsentRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> isConsented = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<String> consentVersion = const Value.absent(),
                Value<DateTime?> grantedAt = const Value.absent(),
                Value<DateTime?> withdrawnAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResearchConsentRecordsCompanion(
                id: id,
                isConsented: isConsented,
                scope: scope,
                consentVersion: consentVersion,
                grantedAt: grantedAt,
                withdrawnAt: withdrawnAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> isConsented = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<String> consentVersion = const Value.absent(),
                Value<DateTime?> grantedAt = const Value.absent(),
                Value<DateTime?> withdrawnAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ResearchConsentRecordsCompanion.insert(
                id: id,
                isConsented: isConsented,
                scope: scope,
                consentVersion: consentVersion,
                grantedAt: grantedAt,
                withdrawnAt: withdrawnAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ResearchConsentRecordsTable,
                    ResearchConsentRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ResearchConsentRecordsTable,
                    ResearchConsentRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ResearchConsentRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResearchConsentRecordsTable,
      ResearchConsentRecord,
      $$ResearchConsentRecordsTableFilterComposer,
      $$ResearchConsentRecordsTableOrderingComposer,
      $$ResearchConsentRecordsTableAnnotationComposer,
      $$ResearchConsentRecordsTableCreateCompanionBuilder,
      $$ResearchConsentRecordsTableUpdateCompanionBuilder,
      (
        ResearchConsentRecord,
        BaseReferences<
          _$AppDatabase,
          $ResearchConsentRecordsTable,
          ResearchConsentRecord
        >,
      ),
      ResearchConsentRecord,
      PrefetchHooks Function()
    >;
typedef $$IntercourseEventsTableCreateCompanionBuilder =
    IntercourseEventsCompanion Function({
      required String id,
      required String occurredDate,
      Value<String?> approximateTime,
      required String activityType,
      required String ejaculationStatus,
      Value<bool> contraceptionUsed,
      Value<String?> contraceptiveCategory,
      Value<String> contraceptiveMethod,
      Value<String> contraceptiveDetailsJson,
      Value<bool?> usedCorrectly,
      Value<bool> contraceptiveFailureReported,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$IntercourseEventsTableUpdateCompanionBuilder =
    IntercourseEventsCompanion Function({
      Value<String> id,
      Value<String> occurredDate,
      Value<String?> approximateTime,
      Value<String> activityType,
      Value<String> ejaculationStatus,
      Value<bool> contraceptionUsed,
      Value<String?> contraceptiveCategory,
      Value<String> contraceptiveMethod,
      Value<String> contraceptiveDetailsJson,
      Value<bool?> usedCorrectly,
      Value<bool> contraceptiveFailureReported,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$IntercourseEventsTableFilterComposer
    extends Composer<_$AppDatabase, $IntercourseEventsTable> {
  $$IntercourseEventsTableFilterComposer({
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

  ColumnFilters<String> get occurredDate => $composableBuilder(
    column: $table.occurredDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get approximateTime => $composableBuilder(
    column: $table.approximateTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ejaculationStatus => $composableBuilder(
    column: $table.ejaculationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get contraceptionUsed => $composableBuilder(
    column: $table.contraceptionUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contraceptiveCategory => $composableBuilder(
    column: $table.contraceptiveCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contraceptiveMethod => $composableBuilder(
    column: $table.contraceptiveMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contraceptiveDetailsJson => $composableBuilder(
    column: $table.contraceptiveDetailsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get usedCorrectly => $composableBuilder(
    column: $table.usedCorrectly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get contraceptiveFailureReported => $composableBuilder(
    column: $table.contraceptiveFailureReported,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IntercourseEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $IntercourseEventsTable> {
  $$IntercourseEventsTableOrderingComposer({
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

  ColumnOrderings<String> get occurredDate => $composableBuilder(
    column: $table.occurredDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get approximateTime => $composableBuilder(
    column: $table.approximateTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ejaculationStatus => $composableBuilder(
    column: $table.ejaculationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get contraceptionUsed => $composableBuilder(
    column: $table.contraceptionUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contraceptiveCategory => $composableBuilder(
    column: $table.contraceptiveCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contraceptiveMethod => $composableBuilder(
    column: $table.contraceptiveMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contraceptiveDetailsJson => $composableBuilder(
    column: $table.contraceptiveDetailsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get usedCorrectly => $composableBuilder(
    column: $table.usedCorrectly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get contraceptiveFailureReported => $composableBuilder(
    column: $table.contraceptiveFailureReported,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IntercourseEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $IntercourseEventsTable> {
  $$IntercourseEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get occurredDate => $composableBuilder(
    column: $table.occurredDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get approximateTime => $composableBuilder(
    column: $table.approximateTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ejaculationStatus => $composableBuilder(
    column: $table.ejaculationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get contraceptionUsed => $composableBuilder(
    column: $table.contraceptionUsed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contraceptiveCategory => $composableBuilder(
    column: $table.contraceptiveCategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contraceptiveMethod => $composableBuilder(
    column: $table.contraceptiveMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contraceptiveDetailsJson => $composableBuilder(
    column: $table.contraceptiveDetailsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get usedCorrectly => $composableBuilder(
    column: $table.usedCorrectly,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get contraceptiveFailureReported => $composableBuilder(
    column: $table.contraceptiveFailureReported,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$IntercourseEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IntercourseEventsTable,
          IntercourseEvent,
          $$IntercourseEventsTableFilterComposer,
          $$IntercourseEventsTableOrderingComposer,
          $$IntercourseEventsTableAnnotationComposer,
          $$IntercourseEventsTableCreateCompanionBuilder,
          $$IntercourseEventsTableUpdateCompanionBuilder,
          (
            IntercourseEvent,
            BaseReferences<
              _$AppDatabase,
              $IntercourseEventsTable,
              IntercourseEvent
            >,
          ),
          IntercourseEvent,
          PrefetchHooks Function()
        > {
  $$IntercourseEventsTableTableManager(
    _$AppDatabase db,
    $IntercourseEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IntercourseEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IntercourseEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IntercourseEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> occurredDate = const Value.absent(),
                Value<String?> approximateTime = const Value.absent(),
                Value<String> activityType = const Value.absent(),
                Value<String> ejaculationStatus = const Value.absent(),
                Value<bool> contraceptionUsed = const Value.absent(),
                Value<String?> contraceptiveCategory = const Value.absent(),
                Value<String> contraceptiveMethod = const Value.absent(),
                Value<String> contraceptiveDetailsJson = const Value.absent(),
                Value<bool?> usedCorrectly = const Value.absent(),
                Value<bool> contraceptiveFailureReported = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IntercourseEventsCompanion(
                id: id,
                occurredDate: occurredDate,
                approximateTime: approximateTime,
                activityType: activityType,
                ejaculationStatus: ejaculationStatus,
                contraceptionUsed: contraceptionUsed,
                contraceptiveCategory: contraceptiveCategory,
                contraceptiveMethod: contraceptiveMethod,
                contraceptiveDetailsJson: contraceptiveDetailsJson,
                usedCorrectly: usedCorrectly,
                contraceptiveFailureReported: contraceptiveFailureReported,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String occurredDate,
                Value<String?> approximateTime = const Value.absent(),
                required String activityType,
                required String ejaculationStatus,
                Value<bool> contraceptionUsed = const Value.absent(),
                Value<String?> contraceptiveCategory = const Value.absent(),
                Value<String> contraceptiveMethod = const Value.absent(),
                Value<String> contraceptiveDetailsJson = const Value.absent(),
                Value<bool?> usedCorrectly = const Value.absent(),
                Value<bool> contraceptiveFailureReported = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IntercourseEventsCompanion.insert(
                id: id,
                occurredDate: occurredDate,
                approximateTime: approximateTime,
                activityType: activityType,
                ejaculationStatus: ejaculationStatus,
                contraceptionUsed: contraceptionUsed,
                contraceptiveCategory: contraceptiveCategory,
                contraceptiveMethod: contraceptiveMethod,
                contraceptiveDetailsJson: contraceptiveDetailsJson,
                usedCorrectly: usedCorrectly,
                contraceptiveFailureReported: contraceptiveFailureReported,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IntercourseEventsTable, IntercourseEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $IntercourseEventsTable,
                    IntercourseEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IntercourseEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IntercourseEventsTable,
      IntercourseEvent,
      $$IntercourseEventsTableFilterComposer,
      $$IntercourseEventsTableOrderingComposer,
      $$IntercourseEventsTableAnnotationComposer,
      $$IntercourseEventsTableCreateCompanionBuilder,
      $$IntercourseEventsTableUpdateCompanionBuilder,
      (
        IntercourseEvent,
        BaseReferences<
          _$AppDatabase,
          $IntercourseEventsTable,
          IntercourseEvent
        >,
      ),
      IntercourseEvent,
      PrefetchHooks Function()
    >;
typedef $$EmergencyContraceptionRecordsTableCreateCompanionBuilder =
    EmergencyContraceptionRecordsCompanion Function({
      required String id,
      Value<String?> intercourseEventId,
      required String method,
      required String takenDate,
      Value<String?> approximateTime,
      Value<int?> hoursElapsedSinceIntercourse,
      Value<bool?> vomitedAfterTaking,
      Value<bool> additionalUnprotectedIntercourseAfter,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$EmergencyContraceptionRecordsTableUpdateCompanionBuilder =
    EmergencyContraceptionRecordsCompanion Function({
      Value<String> id,
      Value<String?> intercourseEventId,
      Value<String> method,
      Value<String> takenDate,
      Value<String?> approximateTime,
      Value<int?> hoursElapsedSinceIntercourse,
      Value<bool?> vomitedAfterTaking,
      Value<bool> additionalUnprotectedIntercourseAfter,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$EmergencyContraceptionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $EmergencyContraceptionRecordsTable> {
  $$EmergencyContraceptionRecordsTableFilterComposer({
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

  ColumnFilters<String> get intercourseEventId => $composableBuilder(
    column: $table.intercourseEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get takenDate => $composableBuilder(
    column: $table.takenDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get approximateTime => $composableBuilder(
    column: $table.approximateTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hoursElapsedSinceIntercourse => $composableBuilder(
    column: $table.hoursElapsedSinceIntercourse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vomitedAfterTaking => $composableBuilder(
    column: $table.vomitedAfterTaking,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get additionalUnprotectedIntercourseAfter =>
      $composableBuilder(
        column: $table.additionalUnprotectedIntercourseAfter,
        builder: (column) => ColumnFilters(column),
      );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EmergencyContraceptionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $EmergencyContraceptionRecordsTable> {
  $$EmergencyContraceptionRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get intercourseEventId => $composableBuilder(
    column: $table.intercourseEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get takenDate => $composableBuilder(
    column: $table.takenDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get approximateTime => $composableBuilder(
    column: $table.approximateTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hoursElapsedSinceIntercourse => $composableBuilder(
    column: $table.hoursElapsedSinceIntercourse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vomitedAfterTaking => $composableBuilder(
    column: $table.vomitedAfterTaking,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get additionalUnprotectedIntercourseAfter =>
      $composableBuilder(
        column: $table.additionalUnprotectedIntercourseAfter,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EmergencyContraceptionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmergencyContraceptionRecordsTable> {
  $$EmergencyContraceptionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get intercourseEventId => $composableBuilder(
    column: $table.intercourseEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get takenDate =>
      $composableBuilder(column: $table.takenDate, builder: (column) => column);

  GeneratedColumn<String> get approximateTime => $composableBuilder(
    column: $table.approximateTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hoursElapsedSinceIntercourse => $composableBuilder(
    column: $table.hoursElapsedSinceIntercourse,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get vomitedAfterTaking => $composableBuilder(
    column: $table.vomitedAfterTaking,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get additionalUnprotectedIntercourseAfter =>
      $composableBuilder(
        column: $table.additionalUnprotectedIntercourseAfter,
        builder: (column) => column,
      );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$EmergencyContraceptionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmergencyContraceptionRecordsTable,
          EmergencyContraceptionRecord,
          $$EmergencyContraceptionRecordsTableFilterComposer,
          $$EmergencyContraceptionRecordsTableOrderingComposer,
          $$EmergencyContraceptionRecordsTableAnnotationComposer,
          $$EmergencyContraceptionRecordsTableCreateCompanionBuilder,
          $$EmergencyContraceptionRecordsTableUpdateCompanionBuilder,
          (
            EmergencyContraceptionRecord,
            BaseReferences<
              _$AppDatabase,
              $EmergencyContraceptionRecordsTable,
              EmergencyContraceptionRecord
            >,
          ),
          EmergencyContraceptionRecord,
          PrefetchHooks Function()
        > {
  $$EmergencyContraceptionRecordsTableTableManager(
    _$AppDatabase db,
    $EmergencyContraceptionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmergencyContraceptionRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$EmergencyContraceptionRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EmergencyContraceptionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> intercourseEventId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> takenDate = const Value.absent(),
                Value<String?> approximateTime = const Value.absent(),
                Value<int?> hoursElapsedSinceIntercourse = const Value.absent(),
                Value<bool?> vomitedAfterTaking = const Value.absent(),
                Value<bool> additionalUnprotectedIntercourseAfter =
                    const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmergencyContraceptionRecordsCompanion(
                id: id,
                intercourseEventId: intercourseEventId,
                method: method,
                takenDate: takenDate,
                approximateTime: approximateTime,
                hoursElapsedSinceIntercourse: hoursElapsedSinceIntercourse,
                vomitedAfterTaking: vomitedAfterTaking,
                additionalUnprotectedIntercourseAfter:
                    additionalUnprotectedIntercourseAfter,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> intercourseEventId = const Value.absent(),
                required String method,
                required String takenDate,
                Value<String?> approximateTime = const Value.absent(),
                Value<int?> hoursElapsedSinceIntercourse = const Value.absent(),
                Value<bool?> vomitedAfterTaking = const Value.absent(),
                Value<bool> additionalUnprotectedIntercourseAfter =
                    const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmergencyContraceptionRecordsCompanion.insert(
                id: id,
                intercourseEventId: intercourseEventId,
                method: method,
                takenDate: takenDate,
                approximateTime: approximateTime,
                hoursElapsedSinceIntercourse: hoursElapsedSinceIntercourse,
                vomitedAfterTaking: vomitedAfterTaking,
                additionalUnprotectedIntercourseAfter:
                    additionalUnprotectedIntercourseAfter,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $EmergencyContraceptionRecordsTable,
                    EmergencyContraceptionRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EmergencyContraceptionRecordsTable,
                    EmergencyContraceptionRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EmergencyContraceptionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmergencyContraceptionRecordsTable,
      EmergencyContraceptionRecord,
      $$EmergencyContraceptionRecordsTableFilterComposer,
      $$EmergencyContraceptionRecordsTableOrderingComposer,
      $$EmergencyContraceptionRecordsTableAnnotationComposer,
      $$EmergencyContraceptionRecordsTableCreateCompanionBuilder,
      $$EmergencyContraceptionRecordsTableUpdateCompanionBuilder,
      (
        EmergencyContraceptionRecord,
        BaseReferences<
          _$AppDatabase,
          $EmergencyContraceptionRecordsTable,
          EmergencyContraceptionRecord
        >,
      ),
      EmergencyContraceptionRecord,
      PrefetchHooks Function()
    >;
typedef $$PregnancyTestRecordsTableCreateCompanionBuilder =
    PregnancyTestRecordsCompanion Function({
      required String id,
      required String testDate,
      required String testType,
      required String result,
      Value<bool?> performedAccordingToInstructions,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PregnancyTestRecordsTableUpdateCompanionBuilder =
    PregnancyTestRecordsCompanion Function({
      Value<String> id,
      Value<String> testDate,
      Value<String> testType,
      Value<String> result,
      Value<bool?> performedAccordingToInstructions,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$PregnancyTestRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PregnancyTestRecordsTable> {
  $$PregnancyTestRecordsTableFilterComposer({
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

  ColumnFilters<String> get testDate => $composableBuilder(
    column: $table.testDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get testType => $composableBuilder(
    column: $table.testType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get performedAccordingToInstructions =>
      $composableBuilder(
        column: $table.performedAccordingToInstructions,
        builder: (column) => ColumnFilters(column),
      );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PregnancyTestRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PregnancyTestRecordsTable> {
  $$PregnancyTestRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get testDate => $composableBuilder(
    column: $table.testDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get testType => $composableBuilder(
    column: $table.testType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get performedAccordingToInstructions =>
      $composableBuilder(
        column: $table.performedAccordingToInstructions,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PregnancyTestRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PregnancyTestRecordsTable> {
  $$PregnancyTestRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get testDate =>
      $composableBuilder(column: $table.testDate, builder: (column) => column);

  GeneratedColumn<String> get testType =>
      $composableBuilder(column: $table.testType, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<bool> get performedAccordingToInstructions =>
      $composableBuilder(
        column: $table.performedAccordingToInstructions,
        builder: (column) => column,
      );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PregnancyTestRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PregnancyTestRecordsTable,
          PregnancyTestRecord,
          $$PregnancyTestRecordsTableFilterComposer,
          $$PregnancyTestRecordsTableOrderingComposer,
          $$PregnancyTestRecordsTableAnnotationComposer,
          $$PregnancyTestRecordsTableCreateCompanionBuilder,
          $$PregnancyTestRecordsTableUpdateCompanionBuilder,
          (
            PregnancyTestRecord,
            BaseReferences<
              _$AppDatabase,
              $PregnancyTestRecordsTable,
              PregnancyTestRecord
            >,
          ),
          PregnancyTestRecord,
          PrefetchHooks Function()
        > {
  $$PregnancyTestRecordsTableTableManager(
    _$AppDatabase db,
    $PregnancyTestRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PregnancyTestRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PregnancyTestRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PregnancyTestRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> testDate = const Value.absent(),
                Value<String> testType = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<bool?> performedAccordingToInstructions =
                    const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PregnancyTestRecordsCompanion(
                id: id,
                testDate: testDate,
                testType: testType,
                result: result,
                performedAccordingToInstructions:
                    performedAccordingToInstructions,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String testDate,
                required String testType,
                required String result,
                Value<bool?> performedAccordingToInstructions =
                    const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PregnancyTestRecordsCompanion.insert(
                id: id,
                testDate: testDate,
                testType: testType,
                result: result,
                performedAccordingToInstructions:
                    performedAccordingToInstructions,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PregnancyTestRecordsTable, PregnancyTestRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PregnancyTestRecordsTable,
                    PregnancyTestRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PregnancyTestRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PregnancyTestRecordsTable,
      PregnancyTestRecord,
      $$PregnancyTestRecordsTableFilterComposer,
      $$PregnancyTestRecordsTableOrderingComposer,
      $$PregnancyTestRecordsTableAnnotationComposer,
      $$PregnancyTestRecordsTableCreateCompanionBuilder,
      $$PregnancyTestRecordsTableUpdateCompanionBuilder,
      (
        PregnancyTestRecord,
        BaseReferences<
          _$AppDatabase,
          $PregnancyTestRecordsTable,
          PregnancyTestRecord
        >,
      ),
      PregnancyTestRecord,
      PrefetchHooks Function()
    >;
typedef $$PregnancyAssessmentSnapshotsTableCreateCompanionBuilder =
    PregnancyAssessmentSnapshotsCompanion Function({
      required String id,
      required DateTime assessedAt,
      Value<String?> latestRelevantExposureDate,
      required String exposureClassification,
      required String contraceptiveReliability,
      required String cycleTimingConfidence,
      Value<bool> ecTimeSensitive,
      Value<String?> recommendedTestingDate,
      Value<String?> earliestTestingDate,
      required String testingStatus,
      required String summaryJson,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$PregnancyAssessmentSnapshotsTableUpdateCompanionBuilder =
    PregnancyAssessmentSnapshotsCompanion Function({
      Value<String> id,
      Value<DateTime> assessedAt,
      Value<String?> latestRelevantExposureDate,
      Value<String> exposureClassification,
      Value<String> contraceptiveReliability,
      Value<String> cycleTimingConfidence,
      Value<bool> ecTimeSensitive,
      Value<String?> recommendedTestingDate,
      Value<String?> earliestTestingDate,
      Value<String> testingStatus,
      Value<String> summaryJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$PregnancyAssessmentSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $PregnancyAssessmentSnapshotsTable> {
  $$PregnancyAssessmentSnapshotsTableFilterComposer({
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

  ColumnFilters<DateTime> get assessedAt => $composableBuilder(
    column: $table.assessedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latestRelevantExposureDate => $composableBuilder(
    column: $table.latestRelevantExposureDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exposureClassification => $composableBuilder(
    column: $table.exposureClassification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contraceptiveReliability => $composableBuilder(
    column: $table.contraceptiveReliability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cycleTimingConfidence => $composableBuilder(
    column: $table.cycleTimingConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ecTimeSensitive => $composableBuilder(
    column: $table.ecTimeSensitive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recommendedTestingDate => $composableBuilder(
    column: $table.recommendedTestingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get earliestTestingDate => $composableBuilder(
    column: $table.earliestTestingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get testingStatus => $composableBuilder(
    column: $table.testingStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PregnancyAssessmentSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $PregnancyAssessmentSnapshotsTable> {
  $$PregnancyAssessmentSnapshotsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get assessedAt => $composableBuilder(
    column: $table.assessedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latestRelevantExposureDate => $composableBuilder(
    column: $table.latestRelevantExposureDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exposureClassification => $composableBuilder(
    column: $table.exposureClassification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contraceptiveReliability => $composableBuilder(
    column: $table.contraceptiveReliability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cycleTimingConfidence => $composableBuilder(
    column: $table.cycleTimingConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ecTimeSensitive => $composableBuilder(
    column: $table.ecTimeSensitive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recommendedTestingDate => $composableBuilder(
    column: $table.recommendedTestingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get earliestTestingDate => $composableBuilder(
    column: $table.earliestTestingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get testingStatus => $composableBuilder(
    column: $table.testingStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PregnancyAssessmentSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PregnancyAssessmentSnapshotsTable> {
  $$PregnancyAssessmentSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get assessedAt => $composableBuilder(
    column: $table.assessedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get latestRelevantExposureDate => $composableBuilder(
    column: $table.latestRelevantExposureDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exposureClassification => $composableBuilder(
    column: $table.exposureClassification,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contraceptiveReliability => $composableBuilder(
    column: $table.contraceptiveReliability,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cycleTimingConfidence => $composableBuilder(
    column: $table.cycleTimingConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ecTimeSensitive => $composableBuilder(
    column: $table.ecTimeSensitive,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recommendedTestingDate => $composableBuilder(
    column: $table.recommendedTestingDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get earliestTestingDate => $composableBuilder(
    column: $table.earliestTestingDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get testingStatus => $composableBuilder(
    column: $table.testingStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summaryJson => $composableBuilder(
    column: $table.summaryJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PregnancyAssessmentSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PregnancyAssessmentSnapshotsTable,
          PregnancyAssessmentSnapshot,
          $$PregnancyAssessmentSnapshotsTableFilterComposer,
          $$PregnancyAssessmentSnapshotsTableOrderingComposer,
          $$PregnancyAssessmentSnapshotsTableAnnotationComposer,
          $$PregnancyAssessmentSnapshotsTableCreateCompanionBuilder,
          $$PregnancyAssessmentSnapshotsTableUpdateCompanionBuilder,
          (
            PregnancyAssessmentSnapshot,
            BaseReferences<
              _$AppDatabase,
              $PregnancyAssessmentSnapshotsTable,
              PregnancyAssessmentSnapshot
            >,
          ),
          PregnancyAssessmentSnapshot,
          PrefetchHooks Function()
        > {
  $$PregnancyAssessmentSnapshotsTableTableManager(
    _$AppDatabase db,
    $PregnancyAssessmentSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PregnancyAssessmentSnapshotsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PregnancyAssessmentSnapshotsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PregnancyAssessmentSnapshotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> assessedAt = const Value.absent(),
                Value<String?> latestRelevantExposureDate =
                    const Value.absent(),
                Value<String> exposureClassification = const Value.absent(),
                Value<String> contraceptiveReliability = const Value.absent(),
                Value<String> cycleTimingConfidence = const Value.absent(),
                Value<bool> ecTimeSensitive = const Value.absent(),
                Value<String?> recommendedTestingDate = const Value.absent(),
                Value<String?> earliestTestingDate = const Value.absent(),
                Value<String> testingStatus = const Value.absent(),
                Value<String> summaryJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PregnancyAssessmentSnapshotsCompanion(
                id: id,
                assessedAt: assessedAt,
                latestRelevantExposureDate: latestRelevantExposureDate,
                exposureClassification: exposureClassification,
                contraceptiveReliability: contraceptiveReliability,
                cycleTimingConfidence: cycleTimingConfidence,
                ecTimeSensitive: ecTimeSensitive,
                recommendedTestingDate: recommendedTestingDate,
                earliestTestingDate: earliestTestingDate,
                testingStatus: testingStatus,
                summaryJson: summaryJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime assessedAt,
                Value<String?> latestRelevantExposureDate =
                    const Value.absent(),
                required String exposureClassification,
                required String contraceptiveReliability,
                required String cycleTimingConfidence,
                Value<bool> ecTimeSensitive = const Value.absent(),
                Value<String?> recommendedTestingDate = const Value.absent(),
                Value<String?> earliestTestingDate = const Value.absent(),
                required String testingStatus,
                required String summaryJson,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PregnancyAssessmentSnapshotsCompanion.insert(
                id: id,
                assessedAt: assessedAt,
                latestRelevantExposureDate: latestRelevantExposureDate,
                exposureClassification: exposureClassification,
                contraceptiveReliability: contraceptiveReliability,
                cycleTimingConfidence: cycleTimingConfidence,
                ecTimeSensitive: ecTimeSensitive,
                recommendedTestingDate: recommendedTestingDate,
                earliestTestingDate: earliestTestingDate,
                testingStatus: testingStatus,
                summaryJson: summaryJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PregnancyAssessmentSnapshotsTable,
                    PregnancyAssessmentSnapshot
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PregnancyAssessmentSnapshotsTable,
                    PregnancyAssessmentSnapshot
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PregnancyAssessmentSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PregnancyAssessmentSnapshotsTable,
      PregnancyAssessmentSnapshot,
      $$PregnancyAssessmentSnapshotsTableFilterComposer,
      $$PregnancyAssessmentSnapshotsTableOrderingComposer,
      $$PregnancyAssessmentSnapshotsTableAnnotationComposer,
      $$PregnancyAssessmentSnapshotsTableCreateCompanionBuilder,
      $$PregnancyAssessmentSnapshotsTableUpdateCompanionBuilder,
      (
        PregnancyAssessmentSnapshot,
        BaseReferences<
          _$AppDatabase,
          $PregnancyAssessmentSnapshotsTable,
          PregnancyAssessmentSnapshot
        >,
      ),
      PregnancyAssessmentSnapshot,
      PrefetchHooks Function()
    >;
typedef $$PregnancyConsentRecordsTableCreateCompanionBuilder =
    PregnancyConsentRecordsCompanion Function({
      required String id,
      Value<bool> isConsented,
      Value<String> scope,
      Value<String> consentVersion,
      Value<DateTime?> grantedAt,
      Value<DateTime?> withdrawnAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PregnancyConsentRecordsTableUpdateCompanionBuilder =
    PregnancyConsentRecordsCompanion Function({
      Value<String> id,
      Value<bool> isConsented,
      Value<String> scope,
      Value<String> consentVersion,
      Value<DateTime?> grantedAt,
      Value<DateTime?> withdrawnAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PregnancyConsentRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $PregnancyConsentRecordsTable> {
  $$PregnancyConsentRecordsTableFilterComposer({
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

  ColumnFilters<bool> get isConsented => $composableBuilder(
    column: $table.isConsented,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PregnancyConsentRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $PregnancyConsentRecordsTable> {
  $$PregnancyConsentRecordsTableOrderingComposer({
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

  ColumnOrderings<bool> get isConsented => $composableBuilder(
    column: $table.isConsented,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PregnancyConsentRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PregnancyConsentRecordsTable> {
  $$PregnancyConsentRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isConsented => $composableBuilder(
    column: $table.isConsented,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<String> get consentVersion => $composableBuilder(
    column: $table.consentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get grantedAt =>
      $composableBuilder(column: $table.grantedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get withdrawnAt => $composableBuilder(
    column: $table.withdrawnAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PregnancyConsentRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PregnancyConsentRecordsTable,
          PregnancyConsentRecord,
          $$PregnancyConsentRecordsTableFilterComposer,
          $$PregnancyConsentRecordsTableOrderingComposer,
          $$PregnancyConsentRecordsTableAnnotationComposer,
          $$PregnancyConsentRecordsTableCreateCompanionBuilder,
          $$PregnancyConsentRecordsTableUpdateCompanionBuilder,
          (
            PregnancyConsentRecord,
            BaseReferences<
              _$AppDatabase,
              $PregnancyConsentRecordsTable,
              PregnancyConsentRecord
            >,
          ),
          PregnancyConsentRecord,
          PrefetchHooks Function()
        > {
  $$PregnancyConsentRecordsTableTableManager(
    _$AppDatabase db,
    $PregnancyConsentRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PregnancyConsentRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PregnancyConsentRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PregnancyConsentRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> isConsented = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<String> consentVersion = const Value.absent(),
                Value<DateTime?> grantedAt = const Value.absent(),
                Value<DateTime?> withdrawnAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PregnancyConsentRecordsCompanion(
                id: id,
                isConsented: isConsented,
                scope: scope,
                consentVersion: consentVersion,
                grantedAt: grantedAt,
                withdrawnAt: withdrawnAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> isConsented = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<String> consentVersion = const Value.absent(),
                Value<DateTime?> grantedAt = const Value.absent(),
                Value<DateTime?> withdrawnAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PregnancyConsentRecordsCompanion.insert(
                id: id,
                isConsented: isConsented,
                scope: scope,
                consentVersion: consentVersion,
                grantedAt: grantedAt,
                withdrawnAt: withdrawnAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PregnancyConsentRecordsTable,
                    PregnancyConsentRecord
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PregnancyConsentRecordsTable,
                    PregnancyConsentRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PregnancyConsentRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PregnancyConsentRecordsTable,
      PregnancyConsentRecord,
      $$PregnancyConsentRecordsTableFilterComposer,
      $$PregnancyConsentRecordsTableOrderingComposer,
      $$PregnancyConsentRecordsTableAnnotationComposer,
      $$PregnancyConsentRecordsTableCreateCompanionBuilder,
      $$PregnancyConsentRecordsTableUpdateCompanionBuilder,
      (
        PregnancyConsentRecord,
        BaseReferences<
          _$AppDatabase,
          $PregnancyConsentRecordsTable,
          PregnancyConsentRecord
        >,
      ),
      PregnancyConsentRecord,
      PrefetchHooks Function()
    >;
typedef $$FertilityObservationsTableCreateCompanionBuilder =
    FertilityObservationsCompanion Function({
      required String id,
      required String date,
      Value<double?> bbtValue,
      Value<String> bbtUnit,
      Value<String?> bbtMeasurementTime,
      Value<String?> cervicalMucus,
      Value<String?> cervicalMucusCustom,
      Value<String?> ovulationTestResult,
      Value<String> ovulationSymptomsJson,
      Value<String?> notes,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$FertilityObservationsTableUpdateCompanionBuilder =
    FertilityObservationsCompanion Function({
      Value<String> id,
      Value<String> date,
      Value<double?> bbtValue,
      Value<String> bbtUnit,
      Value<String?> bbtMeasurementTime,
      Value<String?> cervicalMucus,
      Value<String?> cervicalMucusCustom,
      Value<String?> ovulationTestResult,
      Value<String> ovulationSymptomsJson,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

class $$FertilityObservationsTableFilterComposer
    extends Composer<_$AppDatabase, $FertilityObservationsTable> {
  $$FertilityObservationsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bbtValue => $composableBuilder(
    column: $table.bbtValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bbtUnit => $composableBuilder(
    column: $table.bbtUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bbtMeasurementTime => $composableBuilder(
    column: $table.bbtMeasurementTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cervicalMucus => $composableBuilder(
    column: $table.cervicalMucus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cervicalMucusCustom => $composableBuilder(
    column: $table.cervicalMucusCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ovulationTestResult => $composableBuilder(
    column: $table.ovulationTestResult,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ovulationSymptomsJson => $composableBuilder(
    column: $table.ovulationSymptomsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FertilityObservationsTableOrderingComposer
    extends Composer<_$AppDatabase, $FertilityObservationsTable> {
  $$FertilityObservationsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bbtValue => $composableBuilder(
    column: $table.bbtValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bbtUnit => $composableBuilder(
    column: $table.bbtUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bbtMeasurementTime => $composableBuilder(
    column: $table.bbtMeasurementTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cervicalMucus => $composableBuilder(
    column: $table.cervicalMucus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cervicalMucusCustom => $composableBuilder(
    column: $table.cervicalMucusCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ovulationTestResult => $composableBuilder(
    column: $table.ovulationTestResult,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ovulationSymptomsJson => $composableBuilder(
    column: $table.ovulationSymptomsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FertilityObservationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FertilityObservationsTable> {
  $$FertilityObservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get bbtValue =>
      $composableBuilder(column: $table.bbtValue, builder: (column) => column);

  GeneratedColumn<String> get bbtUnit =>
      $composableBuilder(column: $table.bbtUnit, builder: (column) => column);

  GeneratedColumn<String> get bbtMeasurementTime => $composableBuilder(
    column: $table.bbtMeasurementTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cervicalMucus => $composableBuilder(
    column: $table.cervicalMucus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cervicalMucusCustom => $composableBuilder(
    column: $table.cervicalMucusCustom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ovulationTestResult => $composableBuilder(
    column: $table.ovulationTestResult,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ovulationSymptomsJson => $composableBuilder(
    column: $table.ovulationSymptomsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$FertilityObservationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FertilityObservationsTable,
          FertilityObservation,
          $$FertilityObservationsTableFilterComposer,
          $$FertilityObservationsTableOrderingComposer,
          $$FertilityObservationsTableAnnotationComposer,
          $$FertilityObservationsTableCreateCompanionBuilder,
          $$FertilityObservationsTableUpdateCompanionBuilder,
          (
            FertilityObservation,
            BaseReferences<
              _$AppDatabase,
              $FertilityObservationsTable,
              FertilityObservation
            >,
          ),
          FertilityObservation,
          PrefetchHooks Function()
        > {
  $$FertilityObservationsTableTableManager(
    _$AppDatabase db,
    $FertilityObservationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FertilityObservationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$FertilityObservationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FertilityObservationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<double?> bbtValue = const Value.absent(),
                Value<String> bbtUnit = const Value.absent(),
                Value<String?> bbtMeasurementTime = const Value.absent(),
                Value<String?> cervicalMucus = const Value.absent(),
                Value<String?> cervicalMucusCustom = const Value.absent(),
                Value<String?> ovulationTestResult = const Value.absent(),
                Value<String> ovulationSymptomsJson = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FertilityObservationsCompanion(
                id: id,
                date: date,
                bbtValue: bbtValue,
                bbtUnit: bbtUnit,
                bbtMeasurementTime: bbtMeasurementTime,
                cervicalMucus: cervicalMucus,
                cervicalMucusCustom: cervicalMucusCustom,
                ovulationTestResult: ovulationTestResult,
                ovulationSymptomsJson: ovulationSymptomsJson,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String date,
                Value<double?> bbtValue = const Value.absent(),
                Value<String> bbtUnit = const Value.absent(),
                Value<String?> bbtMeasurementTime = const Value.absent(),
                Value<String?> cervicalMucus = const Value.absent(),
                Value<String?> cervicalMucusCustom = const Value.absent(),
                Value<String?> ovulationTestResult = const Value.absent(),
                Value<String> ovulationSymptomsJson = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FertilityObservationsCompanion.insert(
                id: id,
                date: date,
                bbtValue: bbtValue,
                bbtUnit: bbtUnit,
                bbtMeasurementTime: bbtMeasurementTime,
                cervicalMucus: cervicalMucus,
                cervicalMucusCustom: cervicalMucusCustom,
                ovulationTestResult: ovulationTestResult,
                ovulationSymptomsJson: ovulationSymptomsJson,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $FertilityObservationsTable,
                    FertilityObservation
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $FertilityObservationsTable,
                    FertilityObservation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FertilityObservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FertilityObservationsTable,
      FertilityObservation,
      $$FertilityObservationsTableFilterComposer,
      $$FertilityObservationsTableOrderingComposer,
      $$FertilityObservationsTableAnnotationComposer,
      $$FertilityObservationsTableCreateCompanionBuilder,
      $$FertilityObservationsTableUpdateCompanionBuilder,
      (
        FertilityObservation,
        BaseReferences<
          _$AppDatabase,
          $FertilityObservationsTable,
          FertilityObservation
        >,
      ),
      FertilityObservation,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$MenstrualPeriodsTableTableManager get menstrualPeriods =>
      $$MenstrualPeriodsTableTableManager(_db, _db.menstrualPeriods);
  $$DailyBleedingRecordsTableTableManager get dailyBleedingRecords =>
      $$DailyBleedingRecordsTableTableManager(_db, _db.dailyBleedingRecords);
  $$DailySymptomsTableTableManager get dailySymptoms =>
      $$DailySymptomsTableTableManager(_db, _db.dailySymptoms);
  $$MoodRecordsTableTableManager get moodRecords =>
      $$MoodRecordsTableTableManager(_db, _db.moodRecords);
  $$DailyNotesTableTableManager get dailyNotes =>
      $$DailyNotesTableTableManager(_db, _db.dailyNotes);
  $$PredictionHistoriesTableTableManager get predictionHistories =>
      $$PredictionHistoriesTableTableManager(_db, _db.predictionHistories);
  $$SyncMetadataTableTableTableManager get syncMetadataTable =>
      $$SyncMetadataTableTableTableManager(_db, _db.syncMetadataTable);
  $$PmosScreeningsTableTableManager get pmosScreenings =>
      $$PmosScreeningsTableTableManager(_db, _db.pmosScreenings);
  $$ClinicalRecordsTableTableManager get clinicalRecords =>
      $$ClinicalRecordsTableTableManager(_db, _db.clinicalRecords);
  $$PmosClinicalAssessmentsTableTableManager get pmosClinicalAssessments =>
      $$PmosClinicalAssessmentsTableTableManager(
        _db,
        _db.pmosClinicalAssessments,
      );
  $$ResearchConsentRecordsTableTableManager get researchConsentRecords =>
      $$ResearchConsentRecordsTableTableManager(
        _db,
        _db.researchConsentRecords,
      );
  $$IntercourseEventsTableTableManager get intercourseEvents =>
      $$IntercourseEventsTableTableManager(_db, _db.intercourseEvents);
  $$EmergencyContraceptionRecordsTableTableManager
  get emergencyContraceptionRecords =>
      $$EmergencyContraceptionRecordsTableTableManager(
        _db,
        _db.emergencyContraceptionRecords,
      );
  $$PregnancyTestRecordsTableTableManager get pregnancyTestRecords =>
      $$PregnancyTestRecordsTableTableManager(_db, _db.pregnancyTestRecords);
  $$PregnancyAssessmentSnapshotsTableTableManager
  get pregnancyAssessmentSnapshots =>
      $$PregnancyAssessmentSnapshotsTableTableManager(
        _db,
        _db.pregnancyAssessmentSnapshots,
      );
  $$PregnancyConsentRecordsTableTableManager get pregnancyConsentRecords =>
      $$PregnancyConsentRecordsTableTableManager(
        _db,
        _db.pregnancyConsentRecords,
      );
  $$FertilityObservationsTableTableManager get fertilityObservations =>
      $$FertilityObservationsTableTableManager(_db, _db.fertilityObservations);
}

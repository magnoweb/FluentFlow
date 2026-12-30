// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DeckTableTable extends DeckTable
    with TableInfo<$DeckTableTable, DeckTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeckTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nativeLanguageMeta = const VerificationMeta(
    'nativeLanguage',
  );
  @override
  late final GeneratedColumn<String> nativeLanguage = GeneratedColumn<String>(
    'native_language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxNewCardsPerDayMeta = const VerificationMeta(
    'maxNewCardsPerDay',
  );
  @override
  late final GeneratedColumn<int> maxNewCardsPerDay = GeneratedColumn<int>(
    'max_new_cards_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _maxReviewsPerDayMeta = const VerificationMeta(
    'maxReviewsPerDay',
  );
  @override
  late final GeneratedColumn<int> maxReviewsPerDay = GeneratedColumn<int>(
    'max_reviews_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAt = GeneratedColumn<DateTime>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    description,
    language,
    nativeLanguage,
    maxNewCardsPerDay,
    maxReviewsPerDay,
    isActive,
    createdAt,
    updatedAt,
    lastSyncAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deck_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('native_language')) {
      context.handle(
        _nativeLanguageMeta,
        nativeLanguage.isAcceptableOrUnknown(
          data['native_language']!,
          _nativeLanguageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nativeLanguageMeta);
    }
    if (data.containsKey('max_new_cards_per_day')) {
      context.handle(
        _maxNewCardsPerDayMeta,
        maxNewCardsPerDay.isAcceptableOrUnknown(
          data['max_new_cards_per_day']!,
          _maxNewCardsPerDayMeta,
        ),
      );
    }
    if (data.containsKey('max_reviews_per_day')) {
      context.handle(
        _maxReviewsPerDayMeta,
        maxReviewsPerDay.isAcceptableOrUnknown(
          data['max_reviews_per_day']!,
          _maxReviewsPerDayMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeckTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      nativeLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_language'],
      )!,
      maxNewCardsPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_new_cards_per_day'],
      )!,
      maxReviewsPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_reviews_per_day'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_at'],
      ),
    );
  }

  @override
  $DeckTableTable createAlias(String alias) {
    return $DeckTableTable(attachedDatabase, alias);
  }
}

class DeckTableData extends DataClass implements Insertable<DeckTableData> {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String language;
  final String nativeLanguage;
  final int maxNewCardsPerDay;
  final int maxReviewsPerDay;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastSyncAt;
  const DeckTableData({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.language,
    required this.nativeLanguage,
    required this.maxNewCardsPerDay,
    required this.maxReviewsPerDay,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.lastSyncAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['language'] = Variable<String>(language);
    map['native_language'] = Variable<String>(nativeLanguage);
    map['max_new_cards_per_day'] = Variable<int>(maxNewCardsPerDay);
    map['max_reviews_per_day'] = Variable<int>(maxReviewsPerDay);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt);
    }
    return map;
  }

  DeckTableCompanion toCompanion(bool nullToAbsent) {
    return DeckTableCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      language: Value(language),
      nativeLanguage: Value(nativeLanguage),
      maxNewCardsPerDay: Value(maxNewCardsPerDay),
      maxReviewsPerDay: Value(maxReviewsPerDay),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
    );
  }

  factory DeckTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckTableData(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      language: serializer.fromJson<String>(json['language']),
      nativeLanguage: serializer.fromJson<String>(json['nativeLanguage']),
      maxNewCardsPerDay: serializer.fromJson<int>(json['maxNewCardsPerDay']),
      maxReviewsPerDay: serializer.fromJson<int>(json['maxReviewsPerDay']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'language': serializer.toJson<String>(language),
      'nativeLanguage': serializer.toJson<String>(nativeLanguage),
      'maxNewCardsPerDay': serializer.toJson<int>(maxNewCardsPerDay),
      'maxReviewsPerDay': serializer.toJson<int>(maxReviewsPerDay),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
    };
  }

  DeckTableData copyWith({
    String? id,
    String? userId,
    String? name,
    Value<String?> description = const Value.absent(),
    String? language,
    String? nativeLanguage,
    int? maxNewCardsPerDay,
    int? maxReviewsPerDay,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> lastSyncAt = const Value.absent(),
  }) => DeckTableData(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    language: language ?? this.language,
    nativeLanguage: nativeLanguage ?? this.nativeLanguage,
    maxNewCardsPerDay: maxNewCardsPerDay ?? this.maxNewCardsPerDay,
    maxReviewsPerDay: maxReviewsPerDay ?? this.maxReviewsPerDay,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
  );
  DeckTableData copyWithCompanion(DeckTableCompanion data) {
    return DeckTableData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      language: data.language.present ? data.language.value : this.language,
      nativeLanguage: data.nativeLanguage.present
          ? data.nativeLanguage.value
          : this.nativeLanguage,
      maxNewCardsPerDay: data.maxNewCardsPerDay.present
          ? data.maxNewCardsPerDay.value
          : this.maxNewCardsPerDay,
      maxReviewsPerDay: data.maxReviewsPerDay.present
          ? data.maxReviewsPerDay.value
          : this.maxReviewsPerDay,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckTableData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('language: $language, ')
          ..write('nativeLanguage: $nativeLanguage, ')
          ..write('maxNewCardsPerDay: $maxNewCardsPerDay, ')
          ..write('maxReviewsPerDay: $maxReviewsPerDay, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncAt: $lastSyncAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    name,
    description,
    language,
    nativeLanguage,
    maxNewCardsPerDay,
    maxReviewsPerDay,
    isActive,
    createdAt,
    updatedAt,
    lastSyncAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckTableData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.description == this.description &&
          other.language == this.language &&
          other.nativeLanguage == this.nativeLanguage &&
          other.maxNewCardsPerDay == this.maxNewCardsPerDay &&
          other.maxReviewsPerDay == this.maxReviewsPerDay &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastSyncAt == this.lastSyncAt);
}

class DeckTableCompanion extends UpdateCompanion<DeckTableData> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<String?> description;
  final Value<String> language;
  final Value<String> nativeLanguage;
  final Value<int> maxNewCardsPerDay;
  final Value<int> maxReviewsPerDay;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastSyncAt;
  final Value<int> rowid;
  const DeckTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.language = const Value.absent(),
    this.nativeLanguage = const Value.absent(),
    this.maxNewCardsPerDay = const Value.absent(),
    this.maxReviewsPerDay = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeckTableCompanion.insert({
    required String id,
    required String userId,
    required String name,
    this.description = const Value.absent(),
    required String language,
    required String nativeLanguage,
    this.maxNewCardsPerDay = const Value.absent(),
    this.maxReviewsPerDay = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.lastSyncAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       name = Value(name),
       language = Value(language),
       nativeLanguage = Value(nativeLanguage),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DeckTableData> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? language,
    Expression<String>? nativeLanguage,
    Expression<int>? maxNewCardsPerDay,
    Expression<int>? maxReviewsPerDay,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastSyncAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (language != null) 'language': language,
      if (nativeLanguage != null) 'native_language': nativeLanguage,
      if (maxNewCardsPerDay != null) 'max_new_cards_per_day': maxNewCardsPerDay,
      if (maxReviewsPerDay != null) 'max_reviews_per_day': maxReviewsPerDay,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeckTableCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? name,
    Value<String?>? description,
    Value<String>? language,
    Value<String>? nativeLanguage,
    Value<int>? maxNewCardsPerDay,
    Value<int>? maxReviewsPerDay,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? lastSyncAt,
    Value<int>? rowid,
  }) {
    return DeckTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      language: language ?? this.language,
      nativeLanguage: nativeLanguage ?? this.nativeLanguage,
      maxNewCardsPerDay: maxNewCardsPerDay ?? this.maxNewCardsPerDay,
      maxReviewsPerDay: maxReviewsPerDay ?? this.maxReviewsPerDay,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (nativeLanguage.present) {
      map['native_language'] = Variable<String>(nativeLanguage.value);
    }
    if (maxNewCardsPerDay.present) {
      map['max_new_cards_per_day'] = Variable<int>(maxNewCardsPerDay.value);
    }
    if (maxReviewsPerDay.present) {
      map['max_reviews_per_day'] = Variable<int>(maxReviewsPerDay.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeckTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('language: $language, ')
          ..write('nativeLanguage: $nativeLanguage, ')
          ..write('maxNewCardsPerDay: $maxNewCardsPerDay, ')
          ..write('maxReviewsPerDay: $maxReviewsPerDay, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardTableTable extends CardTable
    with TableInfo<$CardTableTable, CardTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<String> deckId = GeneratedColumn<String>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frontMeta = const VerificationMeta('front');
  @override
  late final GeneratedColumn<String> front = GeneratedColumn<String>(
    'front',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backMeta = const VerificationMeta('back');
  @override
  late final GeneratedColumn<String> back = GeneratedColumn<String>(
    'back',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pronunciationMeta = const VerificationMeta(
    'pronunciation',
  );
  @override
  late final GeneratedColumn<String> pronunciation = GeneratedColumn<String>(
    'pronunciation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioPathMeta = const VerificationMeta(
    'audioPath',
  );
  @override
  late final GeneratedColumn<String> audioPath = GeneratedColumn<String>(
    'audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cefrLevelMeta = const VerificationMeta(
    'cefrLevel',
  );
  @override
  late final GeneratedColumn<String> cefrLevel = GeneratedColumn<String>(
    'cefr_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _listeningRepetitionsMeta =
      const VerificationMeta('listeningRepetitions');
  @override
  late final GeneratedColumn<int> listeningRepetitions = GeneratedColumn<int>(
    'listening_repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _listeningEaseFactorMeta =
      const VerificationMeta('listeningEaseFactor');
  @override
  late final GeneratedColumn<double> listeningEaseFactor =
      GeneratedColumn<double>(
        'listening_ease_factor',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(2.5),
      );
  static const VerificationMeta _listeningIntervalMeta = const VerificationMeta(
    'listeningInterval',
  );
  @override
  late final GeneratedColumn<int> listeningInterval = GeneratedColumn<int>(
    'listening_interval',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _listeningNextReviewMeta =
      const VerificationMeta('listeningNextReview');
  @override
  late final GeneratedColumn<DateTime> listeningNextReview =
      GeneratedColumn<DateTime>(
        'listening_next_review',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _speakingRepetitionsMeta =
      const VerificationMeta('speakingRepetitions');
  @override
  late final GeneratedColumn<int> speakingRepetitions = GeneratedColumn<int>(
    'speaking_repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _speakingEaseFactorMeta =
      const VerificationMeta('speakingEaseFactor');
  @override
  late final GeneratedColumn<double> speakingEaseFactor =
      GeneratedColumn<double>(
        'speaking_ease_factor',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(2.5),
      );
  static const VerificationMeta _speakingIntervalMeta = const VerificationMeta(
    'speakingInterval',
  );
  @override
  late final GeneratedColumn<int> speakingInterval = GeneratedColumn<int>(
    'speaking_interval',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _speakingNextReviewMeta =
      const VerificationMeta('speakingNextReview');
  @override
  late final GeneratedColumn<DateTime> speakingNextReview =
      GeneratedColumn<DateTime>(
        'speaking_next_review',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _createdAtUsMeta = const VerificationMeta(
    'createdAtUs',
  );
  @override
  late final GeneratedColumn<int> createdAtUs = GeneratedColumn<int>(
    'created_at_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deckId,
    front,
    back,
    pronunciation,
    audioPath,
    cefrLevel,
    listeningRepetitions,
    listeningEaseFactor,
    listeningInterval,
    listeningNextReview,
    speakingRepetitions,
    speakingEaseFactor,
    speakingInterval,
    speakingNextReview,
    isActive,
    updatedAt,
    createdAtUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('front')) {
      context.handle(
        _frontMeta,
        front.isAcceptableOrUnknown(data['front']!, _frontMeta),
      );
    } else if (isInserting) {
      context.missing(_frontMeta);
    }
    if (data.containsKey('back')) {
      context.handle(
        _backMeta,
        back.isAcceptableOrUnknown(data['back']!, _backMeta),
      );
    } else if (isInserting) {
      context.missing(_backMeta);
    }
    if (data.containsKey('pronunciation')) {
      context.handle(
        _pronunciationMeta,
        pronunciation.isAcceptableOrUnknown(
          data['pronunciation']!,
          _pronunciationMeta,
        ),
      );
    }
    if (data.containsKey('audio_path')) {
      context.handle(
        _audioPathMeta,
        audioPath.isAcceptableOrUnknown(data['audio_path']!, _audioPathMeta),
      );
    }
    if (data.containsKey('cefr_level')) {
      context.handle(
        _cefrLevelMeta,
        cefrLevel.isAcceptableOrUnknown(data['cefr_level']!, _cefrLevelMeta),
      );
    }
    if (data.containsKey('listening_repetitions')) {
      context.handle(
        _listeningRepetitionsMeta,
        listeningRepetitions.isAcceptableOrUnknown(
          data['listening_repetitions']!,
          _listeningRepetitionsMeta,
        ),
      );
    }
    if (data.containsKey('listening_ease_factor')) {
      context.handle(
        _listeningEaseFactorMeta,
        listeningEaseFactor.isAcceptableOrUnknown(
          data['listening_ease_factor']!,
          _listeningEaseFactorMeta,
        ),
      );
    }
    if (data.containsKey('listening_interval')) {
      context.handle(
        _listeningIntervalMeta,
        listeningInterval.isAcceptableOrUnknown(
          data['listening_interval']!,
          _listeningIntervalMeta,
        ),
      );
    }
    if (data.containsKey('listening_next_review')) {
      context.handle(
        _listeningNextReviewMeta,
        listeningNextReview.isAcceptableOrUnknown(
          data['listening_next_review']!,
          _listeningNextReviewMeta,
        ),
      );
    }
    if (data.containsKey('speaking_repetitions')) {
      context.handle(
        _speakingRepetitionsMeta,
        speakingRepetitions.isAcceptableOrUnknown(
          data['speaking_repetitions']!,
          _speakingRepetitionsMeta,
        ),
      );
    }
    if (data.containsKey('speaking_ease_factor')) {
      context.handle(
        _speakingEaseFactorMeta,
        speakingEaseFactor.isAcceptableOrUnknown(
          data['speaking_ease_factor']!,
          _speakingEaseFactorMeta,
        ),
      );
    }
    if (data.containsKey('speaking_interval')) {
      context.handle(
        _speakingIntervalMeta,
        speakingInterval.isAcceptableOrUnknown(
          data['speaking_interval']!,
          _speakingIntervalMeta,
        ),
      );
    }
    if (data.containsKey('speaking_next_review')) {
      context.handle(
        _speakingNextReviewMeta,
        speakingNextReview.isAcceptableOrUnknown(
          data['speaking_next_review']!,
          _speakingNextReviewMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('created_at_us')) {
      context.handle(
        _createdAtUsMeta,
        createdAtUs.isAcceptableOrUnknown(
          data['created_at_us']!,
          _createdAtUsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck_id'],
      )!,
      front: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front'],
      )!,
      back: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back'],
      )!,
      pronunciation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pronunciation'],
      ),
      audioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_path'],
      ),
      cefrLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cefr_level'],
      ),
      listeningRepetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}listening_repetitions'],
      )!,
      listeningEaseFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}listening_ease_factor'],
      )!,
      listeningInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}listening_interval'],
      )!,
      listeningNextReview: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}listening_next_review'],
      ),
      speakingRepetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speaking_repetitions'],
      )!,
      speakingEaseFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speaking_ease_factor'],
      )!,
      speakingInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speaking_interval'],
      )!,
      speakingNextReview: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}speaking_next_review'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      createdAtUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_us'],
      ),
    );
  }

  @override
  $CardTableTable createAlias(String alias) {
    return $CardTableTable(attachedDatabase, alias);
  }
}

class CardTableData extends DataClass implements Insertable<CardTableData> {
  final String id;
  final String deckId;
  final String front;
  final String back;
  final String? pronunciation;
  final String? audioPath;
  final String? cefrLevel;
  final int listeningRepetitions;
  final double listeningEaseFactor;
  final int listeningInterval;
  final DateTime? listeningNextReview;
  final int speakingRepetitions;
  final double speakingEaseFactor;
  final int speakingInterval;
  final DateTime? speakingNextReview;
  final bool isActive;
  final DateTime updatedAt;
  final int? createdAtUs;
  const CardTableData({
    required this.id,
    required this.deckId,
    required this.front,
    required this.back,
    this.pronunciation,
    this.audioPath,
    this.cefrLevel,
    required this.listeningRepetitions,
    required this.listeningEaseFactor,
    required this.listeningInterval,
    this.listeningNextReview,
    required this.speakingRepetitions,
    required this.speakingEaseFactor,
    required this.speakingInterval,
    this.speakingNextReview,
    required this.isActive,
    required this.updatedAt,
    this.createdAtUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deck_id'] = Variable<String>(deckId);
    map['front'] = Variable<String>(front);
    map['back'] = Variable<String>(back);
    if (!nullToAbsent || pronunciation != null) {
      map['pronunciation'] = Variable<String>(pronunciation);
    }
    if (!nullToAbsent || audioPath != null) {
      map['audio_path'] = Variable<String>(audioPath);
    }
    if (!nullToAbsent || cefrLevel != null) {
      map['cefr_level'] = Variable<String>(cefrLevel);
    }
    map['listening_repetitions'] = Variable<int>(listeningRepetitions);
    map['listening_ease_factor'] = Variable<double>(listeningEaseFactor);
    map['listening_interval'] = Variable<int>(listeningInterval);
    if (!nullToAbsent || listeningNextReview != null) {
      map['listening_next_review'] = Variable<DateTime>(listeningNextReview);
    }
    map['speaking_repetitions'] = Variable<int>(speakingRepetitions);
    map['speaking_ease_factor'] = Variable<double>(speakingEaseFactor);
    map['speaking_interval'] = Variable<int>(speakingInterval);
    if (!nullToAbsent || speakingNextReview != null) {
      map['speaking_next_review'] = Variable<DateTime>(speakingNextReview);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || createdAtUs != null) {
      map['created_at_us'] = Variable<int>(createdAtUs);
    }
    return map;
  }

  CardTableCompanion toCompanion(bool nullToAbsent) {
    return CardTableCompanion(
      id: Value(id),
      deckId: Value(deckId),
      front: Value(front),
      back: Value(back),
      pronunciation: pronunciation == null && nullToAbsent
          ? const Value.absent()
          : Value(pronunciation),
      audioPath: audioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPath),
      cefrLevel: cefrLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(cefrLevel),
      listeningRepetitions: Value(listeningRepetitions),
      listeningEaseFactor: Value(listeningEaseFactor),
      listeningInterval: Value(listeningInterval),
      listeningNextReview: listeningNextReview == null && nullToAbsent
          ? const Value.absent()
          : Value(listeningNextReview),
      speakingRepetitions: Value(speakingRepetitions),
      speakingEaseFactor: Value(speakingEaseFactor),
      speakingInterval: Value(speakingInterval),
      speakingNextReview: speakingNextReview == null && nullToAbsent
          ? const Value.absent()
          : Value(speakingNextReview),
      isActive: Value(isActive),
      updatedAt: Value(updatedAt),
      createdAtUs: createdAtUs == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAtUs),
    );
  }

  factory CardTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardTableData(
      id: serializer.fromJson<String>(json['id']),
      deckId: serializer.fromJson<String>(json['deckId']),
      front: serializer.fromJson<String>(json['front']),
      back: serializer.fromJson<String>(json['back']),
      pronunciation: serializer.fromJson<String?>(json['pronunciation']),
      audioPath: serializer.fromJson<String?>(json['audioPath']),
      cefrLevel: serializer.fromJson<String?>(json['cefrLevel']),
      listeningRepetitions: serializer.fromJson<int>(
        json['listeningRepetitions'],
      ),
      listeningEaseFactor: serializer.fromJson<double>(
        json['listeningEaseFactor'],
      ),
      listeningInterval: serializer.fromJson<int>(json['listeningInterval']),
      listeningNextReview: serializer.fromJson<DateTime?>(
        json['listeningNextReview'],
      ),
      speakingRepetitions: serializer.fromJson<int>(
        json['speakingRepetitions'],
      ),
      speakingEaseFactor: serializer.fromJson<double>(
        json['speakingEaseFactor'],
      ),
      speakingInterval: serializer.fromJson<int>(json['speakingInterval']),
      speakingNextReview: serializer.fromJson<DateTime?>(
        json['speakingNextReview'],
      ),
      isActive: serializer.fromJson<bool>(json['isActive']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      createdAtUs: serializer.fromJson<int?>(json['createdAtUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deckId': serializer.toJson<String>(deckId),
      'front': serializer.toJson<String>(front),
      'back': serializer.toJson<String>(back),
      'pronunciation': serializer.toJson<String?>(pronunciation),
      'audioPath': serializer.toJson<String?>(audioPath),
      'cefrLevel': serializer.toJson<String?>(cefrLevel),
      'listeningRepetitions': serializer.toJson<int>(listeningRepetitions),
      'listeningEaseFactor': serializer.toJson<double>(listeningEaseFactor),
      'listeningInterval': serializer.toJson<int>(listeningInterval),
      'listeningNextReview': serializer.toJson<DateTime?>(listeningNextReview),
      'speakingRepetitions': serializer.toJson<int>(speakingRepetitions),
      'speakingEaseFactor': serializer.toJson<double>(speakingEaseFactor),
      'speakingInterval': serializer.toJson<int>(speakingInterval),
      'speakingNextReview': serializer.toJson<DateTime?>(speakingNextReview),
      'isActive': serializer.toJson<bool>(isActive),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'createdAtUs': serializer.toJson<int?>(createdAtUs),
    };
  }

  CardTableData copyWith({
    String? id,
    String? deckId,
    String? front,
    String? back,
    Value<String?> pronunciation = const Value.absent(),
    Value<String?> audioPath = const Value.absent(),
    Value<String?> cefrLevel = const Value.absent(),
    int? listeningRepetitions,
    double? listeningEaseFactor,
    int? listeningInterval,
    Value<DateTime?> listeningNextReview = const Value.absent(),
    int? speakingRepetitions,
    double? speakingEaseFactor,
    int? speakingInterval,
    Value<DateTime?> speakingNextReview = const Value.absent(),
    bool? isActive,
    DateTime? updatedAt,
    Value<int?> createdAtUs = const Value.absent(),
  }) => CardTableData(
    id: id ?? this.id,
    deckId: deckId ?? this.deckId,
    front: front ?? this.front,
    back: back ?? this.back,
    pronunciation: pronunciation.present
        ? pronunciation.value
        : this.pronunciation,
    audioPath: audioPath.present ? audioPath.value : this.audioPath,
    cefrLevel: cefrLevel.present ? cefrLevel.value : this.cefrLevel,
    listeningRepetitions: listeningRepetitions ?? this.listeningRepetitions,
    listeningEaseFactor: listeningEaseFactor ?? this.listeningEaseFactor,
    listeningInterval: listeningInterval ?? this.listeningInterval,
    listeningNextReview: listeningNextReview.present
        ? listeningNextReview.value
        : this.listeningNextReview,
    speakingRepetitions: speakingRepetitions ?? this.speakingRepetitions,
    speakingEaseFactor: speakingEaseFactor ?? this.speakingEaseFactor,
    speakingInterval: speakingInterval ?? this.speakingInterval,
    speakingNextReview: speakingNextReview.present
        ? speakingNextReview.value
        : this.speakingNextReview,
    isActive: isActive ?? this.isActive,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAtUs: createdAtUs.present ? createdAtUs.value : this.createdAtUs,
  );
  CardTableData copyWithCompanion(CardTableCompanion data) {
    return CardTableData(
      id: data.id.present ? data.id.value : this.id,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      front: data.front.present ? data.front.value : this.front,
      back: data.back.present ? data.back.value : this.back,
      pronunciation: data.pronunciation.present
          ? data.pronunciation.value
          : this.pronunciation,
      audioPath: data.audioPath.present ? data.audioPath.value : this.audioPath,
      cefrLevel: data.cefrLevel.present ? data.cefrLevel.value : this.cefrLevel,
      listeningRepetitions: data.listeningRepetitions.present
          ? data.listeningRepetitions.value
          : this.listeningRepetitions,
      listeningEaseFactor: data.listeningEaseFactor.present
          ? data.listeningEaseFactor.value
          : this.listeningEaseFactor,
      listeningInterval: data.listeningInterval.present
          ? data.listeningInterval.value
          : this.listeningInterval,
      listeningNextReview: data.listeningNextReview.present
          ? data.listeningNextReview.value
          : this.listeningNextReview,
      speakingRepetitions: data.speakingRepetitions.present
          ? data.speakingRepetitions.value
          : this.speakingRepetitions,
      speakingEaseFactor: data.speakingEaseFactor.present
          ? data.speakingEaseFactor.value
          : this.speakingEaseFactor,
      speakingInterval: data.speakingInterval.present
          ? data.speakingInterval.value
          : this.speakingInterval,
      speakingNextReview: data.speakingNextReview.present
          ? data.speakingNextReview.value
          : this.speakingNextReview,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdAtUs: data.createdAtUs.present
          ? data.createdAtUs.value
          : this.createdAtUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardTableData(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('pronunciation: $pronunciation, ')
          ..write('audioPath: $audioPath, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('listeningRepetitions: $listeningRepetitions, ')
          ..write('listeningEaseFactor: $listeningEaseFactor, ')
          ..write('listeningInterval: $listeningInterval, ')
          ..write('listeningNextReview: $listeningNextReview, ')
          ..write('speakingRepetitions: $speakingRepetitions, ')
          ..write('speakingEaseFactor: $speakingEaseFactor, ')
          ..write('speakingInterval: $speakingInterval, ')
          ..write('speakingNextReview: $speakingNextReview, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAtUs: $createdAtUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deckId,
    front,
    back,
    pronunciation,
    audioPath,
    cefrLevel,
    listeningRepetitions,
    listeningEaseFactor,
    listeningInterval,
    listeningNextReview,
    speakingRepetitions,
    speakingEaseFactor,
    speakingInterval,
    speakingNextReview,
    isActive,
    updatedAt,
    createdAtUs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardTableData &&
          other.id == this.id &&
          other.deckId == this.deckId &&
          other.front == this.front &&
          other.back == this.back &&
          other.pronunciation == this.pronunciation &&
          other.audioPath == this.audioPath &&
          other.cefrLevel == this.cefrLevel &&
          other.listeningRepetitions == this.listeningRepetitions &&
          other.listeningEaseFactor == this.listeningEaseFactor &&
          other.listeningInterval == this.listeningInterval &&
          other.listeningNextReview == this.listeningNextReview &&
          other.speakingRepetitions == this.speakingRepetitions &&
          other.speakingEaseFactor == this.speakingEaseFactor &&
          other.speakingInterval == this.speakingInterval &&
          other.speakingNextReview == this.speakingNextReview &&
          other.isActive == this.isActive &&
          other.updatedAt == this.updatedAt &&
          other.createdAtUs == this.createdAtUs);
}

class CardTableCompanion extends UpdateCompanion<CardTableData> {
  final Value<String> id;
  final Value<String> deckId;
  final Value<String> front;
  final Value<String> back;
  final Value<String?> pronunciation;
  final Value<String?> audioPath;
  final Value<String?> cefrLevel;
  final Value<int> listeningRepetitions;
  final Value<double> listeningEaseFactor;
  final Value<int> listeningInterval;
  final Value<DateTime?> listeningNextReview;
  final Value<int> speakingRepetitions;
  final Value<double> speakingEaseFactor;
  final Value<int> speakingInterval;
  final Value<DateTime?> speakingNextReview;
  final Value<bool> isActive;
  final Value<DateTime> updatedAt;
  final Value<int?> createdAtUs;
  final Value<int> rowid;
  const CardTableCompanion({
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    this.front = const Value.absent(),
    this.back = const Value.absent(),
    this.pronunciation = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.cefrLevel = const Value.absent(),
    this.listeningRepetitions = const Value.absent(),
    this.listeningEaseFactor = const Value.absent(),
    this.listeningInterval = const Value.absent(),
    this.listeningNextReview = const Value.absent(),
    this.speakingRepetitions = const Value.absent(),
    this.speakingEaseFactor = const Value.absent(),
    this.speakingInterval = const Value.absent(),
    this.speakingNextReview = const Value.absent(),
    this.isActive = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdAtUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardTableCompanion.insert({
    required String id,
    required String deckId,
    required String front,
    required String back,
    this.pronunciation = const Value.absent(),
    this.audioPath = const Value.absent(),
    this.cefrLevel = const Value.absent(),
    this.listeningRepetitions = const Value.absent(),
    this.listeningEaseFactor = const Value.absent(),
    this.listeningInterval = const Value.absent(),
    this.listeningNextReview = const Value.absent(),
    this.speakingRepetitions = const Value.absent(),
    this.speakingEaseFactor = const Value.absent(),
    this.speakingInterval = const Value.absent(),
    this.speakingNextReview = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime updatedAt,
    this.createdAtUs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deckId = Value(deckId),
       front = Value(front),
       back = Value(back),
       updatedAt = Value(updatedAt);
  static Insertable<CardTableData> custom({
    Expression<String>? id,
    Expression<String>? deckId,
    Expression<String>? front,
    Expression<String>? back,
    Expression<String>? pronunciation,
    Expression<String>? audioPath,
    Expression<String>? cefrLevel,
    Expression<int>? listeningRepetitions,
    Expression<double>? listeningEaseFactor,
    Expression<int>? listeningInterval,
    Expression<DateTime>? listeningNextReview,
    Expression<int>? speakingRepetitions,
    Expression<double>? speakingEaseFactor,
    Expression<int>? speakingInterval,
    Expression<DateTime>? speakingNextReview,
    Expression<bool>? isActive,
    Expression<DateTime>? updatedAt,
    Expression<int>? createdAtUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckId != null) 'deck_id': deckId,
      if (front != null) 'front': front,
      if (back != null) 'back': back,
      if (pronunciation != null) 'pronunciation': pronunciation,
      if (audioPath != null) 'audio_path': audioPath,
      if (cefrLevel != null) 'cefr_level': cefrLevel,
      if (listeningRepetitions != null)
        'listening_repetitions': listeningRepetitions,
      if (listeningEaseFactor != null)
        'listening_ease_factor': listeningEaseFactor,
      if (listeningInterval != null) 'listening_interval': listeningInterval,
      if (listeningNextReview != null)
        'listening_next_review': listeningNextReview,
      if (speakingRepetitions != null)
        'speaking_repetitions': speakingRepetitions,
      if (speakingEaseFactor != null)
        'speaking_ease_factor': speakingEaseFactor,
      if (speakingInterval != null) 'speaking_interval': speakingInterval,
      if (speakingNextReview != null)
        'speaking_next_review': speakingNextReview,
      if (isActive != null) 'is_active': isActive,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdAtUs != null) 'created_at_us': createdAtUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardTableCompanion copyWith({
    Value<String>? id,
    Value<String>? deckId,
    Value<String>? front,
    Value<String>? back,
    Value<String?>? pronunciation,
    Value<String?>? audioPath,
    Value<String?>? cefrLevel,
    Value<int>? listeningRepetitions,
    Value<double>? listeningEaseFactor,
    Value<int>? listeningInterval,
    Value<DateTime?>? listeningNextReview,
    Value<int>? speakingRepetitions,
    Value<double>? speakingEaseFactor,
    Value<int>? speakingInterval,
    Value<DateTime?>? speakingNextReview,
    Value<bool>? isActive,
    Value<DateTime>? updatedAt,
    Value<int?>? createdAtUs,
    Value<int>? rowid,
  }) {
    return CardTableCompanion(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      front: front ?? this.front,
      back: back ?? this.back,
      pronunciation: pronunciation ?? this.pronunciation,
      audioPath: audioPath ?? this.audioPath,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      listeningRepetitions: listeningRepetitions ?? this.listeningRepetitions,
      listeningEaseFactor: listeningEaseFactor ?? this.listeningEaseFactor,
      listeningInterval: listeningInterval ?? this.listeningInterval,
      listeningNextReview: listeningNextReview ?? this.listeningNextReview,
      speakingRepetitions: speakingRepetitions ?? this.speakingRepetitions,
      speakingEaseFactor: speakingEaseFactor ?? this.speakingEaseFactor,
      speakingInterval: speakingInterval ?? this.speakingInterval,
      speakingNextReview: speakingNextReview ?? this.speakingNextReview,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAtUs: createdAtUs ?? this.createdAtUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (front.present) {
      map['front'] = Variable<String>(front.value);
    }
    if (back.present) {
      map['back'] = Variable<String>(back.value);
    }
    if (pronunciation.present) {
      map['pronunciation'] = Variable<String>(pronunciation.value);
    }
    if (audioPath.present) {
      map['audio_path'] = Variable<String>(audioPath.value);
    }
    if (cefrLevel.present) {
      map['cefr_level'] = Variable<String>(cefrLevel.value);
    }
    if (listeningRepetitions.present) {
      map['listening_repetitions'] = Variable<int>(listeningRepetitions.value);
    }
    if (listeningEaseFactor.present) {
      map['listening_ease_factor'] = Variable<double>(
        listeningEaseFactor.value,
      );
    }
    if (listeningInterval.present) {
      map['listening_interval'] = Variable<int>(listeningInterval.value);
    }
    if (listeningNextReview.present) {
      map['listening_next_review'] = Variable<DateTime>(
        listeningNextReview.value,
      );
    }
    if (speakingRepetitions.present) {
      map['speaking_repetitions'] = Variable<int>(speakingRepetitions.value);
    }
    if (speakingEaseFactor.present) {
      map['speaking_ease_factor'] = Variable<double>(speakingEaseFactor.value);
    }
    if (speakingInterval.present) {
      map['speaking_interval'] = Variable<int>(speakingInterval.value);
    }
    if (speakingNextReview.present) {
      map['speaking_next_review'] = Variable<DateTime>(
        speakingNextReview.value,
      );
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (createdAtUs.present) {
      map['created_at_us'] = Variable<int>(createdAtUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardTableCompanion(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('pronunciation: $pronunciation, ')
          ..write('audioPath: $audioPath, ')
          ..write('cefrLevel: $cefrLevel, ')
          ..write('listeningRepetitions: $listeningRepetitions, ')
          ..write('listeningEaseFactor: $listeningEaseFactor, ')
          ..write('listeningInterval: $listeningInterval, ')
          ..write('listeningNextReview: $listeningNextReview, ')
          ..write('speakingRepetitions: $speakingRepetitions, ')
          ..write('speakingEaseFactor: $speakingEaseFactor, ')
          ..write('speakingInterval: $speakingInterval, ')
          ..write('speakingNextReview: $speakingNextReview, ')
          ..write('isActive: $isActive, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdAtUs: $createdAtUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingSyncTableTable extends PendingSyncTable
    with TableInfo<$PendingSyncTableTable, PendingSyncData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingSyncTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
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
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operation,
    payload,
    createdAt,
    retryCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_sync';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingSyncData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingSyncData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingSyncData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
    );
  }

  @override
  $PendingSyncTableTable createAlias(String alias) {
    return $PendingSyncTableTable(attachedDatabase, alias);
  }
}

class PendingSyncData extends DataClass implements Insertable<PendingSyncData> {
  final int id;
  final String operation;
  final String payload;
  final DateTime createdAt;
  final int retryCount;
  const PendingSyncData({
    required this.id,
    required this.operation,
    required this.payload,
    required this.createdAt,
    required this.retryCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['operation'] = Variable<String>(operation);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['retry_count'] = Variable<int>(retryCount);
    return map;
  }

  PendingSyncTableCompanion toCompanion(bool nullToAbsent) {
    return PendingSyncTableCompanion(
      id: Value(id),
      operation: Value(operation),
      payload: Value(payload),
      createdAt: Value(createdAt),
      retryCount: Value(retryCount),
    );
  }

  factory PendingSyncData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingSyncData(
      id: serializer.fromJson<int>(json['id']),
      operation: serializer.fromJson<String>(json['operation']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'operation': serializer.toJson<String>(operation),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'retryCount': serializer.toJson<int>(retryCount),
    };
  }

  PendingSyncData copyWith({
    int? id,
    String? operation,
    String? payload,
    DateTime? createdAt,
    int? retryCount,
  }) => PendingSyncData(
    id: id ?? this.id,
    operation: operation ?? this.operation,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    retryCount: retryCount ?? this.retryCount,
  );
  PendingSyncData copyWithCompanion(PendingSyncTableCompanion data) {
    return PendingSyncData(
      id: data.id.present ? data.id.value : this.id,
      operation: data.operation.present ? data.operation.value : this.operation,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingSyncData(')
          ..write('id: $id, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, operation, payload, createdAt, retryCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingSyncData &&
          other.id == this.id &&
          other.operation == this.operation &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.retryCount == this.retryCount);
}

class PendingSyncTableCompanion extends UpdateCompanion<PendingSyncData> {
  final Value<int> id;
  final Value<String> operation;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<int> retryCount;
  const PendingSyncTableCompanion({
    this.id = const Value.absent(),
    this.operation = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
  });
  PendingSyncTableCompanion.insert({
    this.id = const Value.absent(),
    required String operation,
    required String payload,
    required DateTime createdAt,
    this.retryCount = const Value.absent(),
  }) : operation = Value(operation),
       payload = Value(payload),
       createdAt = Value(createdAt);
  static Insertable<PendingSyncData> custom({
    Expression<int>? id,
    Expression<String>? operation,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<int>? retryCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operation != null) 'operation': operation,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (retryCount != null) 'retry_count': retryCount,
    });
  }

  PendingSyncTableCompanion copyWith({
    Value<int>? id,
    Value<String>? operation,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<int>? retryCount,
  }) {
    return PendingSyncTableCompanion(
      id: id ?? this.id,
      operation: operation ?? this.operation,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingSyncTableCompanion(')
          ..write('id: $id, ')
          ..write('operation: $operation, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount')
          ..write(')'))
        .toString();
  }
}

class $CourseCacheTableTable extends CourseCacheTable
    with TableInfo<$CourseCacheTableTable, CourseCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CourseCacheTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtUsMeta = const VerificationMeta(
    'savedAtUs',
  );
  @override
  late final GeneratedColumn<int> savedAtUs = GeneratedColumn<int>(
    'saved_at_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cacheKey, body, savedAtUs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'course_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<CourseCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('saved_at_us')) {
      context.handle(
        _savedAtUsMeta,
        savedAtUs.isAcceptableOrUnknown(data['saved_at_us']!, _savedAtUsMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtUsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  CourseCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourseCacheData(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      savedAtUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_at_us'],
      )!,
    );
  }

  @override
  $CourseCacheTableTable createAlias(String alias) {
    return $CourseCacheTableTable(attachedDatabase, alias);
  }
}

class CourseCacheData extends DataClass implements Insertable<CourseCacheData> {
  /// 'courses', 'course:{id}' ou 'lesson:{id}'
  final String cacheKey;
  final String body;
  final int savedAtUs;
  const CourseCacheData({
    required this.cacheKey,
    required this.body,
    required this.savedAtUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['body'] = Variable<String>(body);
    map['saved_at_us'] = Variable<int>(savedAtUs);
    return map;
  }

  CourseCacheTableCompanion toCompanion(bool nullToAbsent) {
    return CourseCacheTableCompanion(
      cacheKey: Value(cacheKey),
      body: Value(body),
      savedAtUs: Value(savedAtUs),
    );
  }

  factory CourseCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourseCacheData(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      body: serializer.fromJson<String>(json['body']),
      savedAtUs: serializer.fromJson<int>(json['savedAtUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'body': serializer.toJson<String>(body),
      'savedAtUs': serializer.toJson<int>(savedAtUs),
    };
  }

  CourseCacheData copyWith({String? cacheKey, String? body, int? savedAtUs}) =>
      CourseCacheData(
        cacheKey: cacheKey ?? this.cacheKey,
        body: body ?? this.body,
        savedAtUs: savedAtUs ?? this.savedAtUs,
      );
  CourseCacheData copyWithCompanion(CourseCacheTableCompanion data) {
    return CourseCacheData(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      body: data.body.present ? data.body.value : this.body,
      savedAtUs: data.savedAtUs.present ? data.savedAtUs.value : this.savedAtUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourseCacheData(')
          ..write('cacheKey: $cacheKey, ')
          ..write('body: $body, ')
          ..write('savedAtUs: $savedAtUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cacheKey, body, savedAtUs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourseCacheData &&
          other.cacheKey == this.cacheKey &&
          other.body == this.body &&
          other.savedAtUs == this.savedAtUs);
}

class CourseCacheTableCompanion extends UpdateCompanion<CourseCacheData> {
  final Value<String> cacheKey;
  final Value<String> body;
  final Value<int> savedAtUs;
  final Value<int> rowid;
  const CourseCacheTableCompanion({
    this.cacheKey = const Value.absent(),
    this.body = const Value.absent(),
    this.savedAtUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CourseCacheTableCompanion.insert({
    required String cacheKey,
    required String body,
    required int savedAtUs,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       body = Value(body),
       savedAtUs = Value(savedAtUs);
  static Insertable<CourseCacheData> custom({
    Expression<String>? cacheKey,
    Expression<String>? body,
    Expression<int>? savedAtUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (body != null) 'body': body,
      if (savedAtUs != null) 'saved_at_us': savedAtUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CourseCacheTableCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? body,
    Value<int>? savedAtUs,
    Value<int>? rowid,
  }) {
    return CourseCacheTableCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      body: body ?? this.body,
      savedAtUs: savedAtUs ?? this.savedAtUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (savedAtUs.present) {
      map['saved_at_us'] = Variable<int>(savedAtUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CourseCacheTableCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('body: $body, ')
          ..write('savedAtUs: $savedAtUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LessonProgressTableTable extends LessonProgressTable
    with TableInfo<$LessonProgressTableTable, LocalLessonProgress> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMsMeta = const VerificationMeta(
    'positionMs',
  );
  @override
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>(
    'position_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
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
  static const VerificationMeta _isDirtyMeta = const VerificationMeta(
    'isDirty',
  );
  @override
  late final GeneratedColumn<bool> isDirty = GeneratedColumn<bool>(
    'is_dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtUsMeta = const VerificationMeta(
    'updatedAtUs',
  );
  @override
  late final GeneratedColumn<int> updatedAtUs = GeneratedColumn<int>(
    'updated_at_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    lessonId,
    positionMs,
    isCompleted,
    notes,
    isDirty,
    updatedAtUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalLessonProgress> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('position_ms')) {
      context.handle(
        _positionMsMeta,
        positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_dirty')) {
      context.handle(
        _isDirtyMeta,
        isDirty.isAcceptableOrUnknown(data['is_dirty']!, _isDirtyMeta),
      );
    }
    if (data.containsKey('updated_at_us')) {
      context.handle(
        _updatedAtUsMeta,
        updatedAtUs.isAcceptableOrUnknown(
          data['updated_at_us']!,
          _updatedAtUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lessonId};
  @override
  LocalLessonProgress map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalLessonProgress(
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      positionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_ms'],
      ),
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isDirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dirty'],
      )!,
      updatedAtUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_us'],
      )!,
    );
  }

  @override
  $LessonProgressTableTable createAlias(String alias) {
    return $LessonProgressTableTable(attachedDatabase, alias);
  }
}

class LocalLessonProgress extends DataClass
    implements Insertable<LocalLessonProgress> {
  final String lessonId;
  final int? positionMs;
  final bool? isCompleted;
  final String? notes;

  /// Ainda por enviar à API.
  final bool isDirty;
  final int updatedAtUs;
  const LocalLessonProgress({
    required this.lessonId,
    this.positionMs,
    this.isCompleted,
    this.notes,
    required this.isDirty,
    required this.updatedAtUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lesson_id'] = Variable<String>(lessonId);
    if (!nullToAbsent || positionMs != null) {
      map['position_ms'] = Variable<int>(positionMs);
    }
    if (!nullToAbsent || isCompleted != null) {
      map['is_completed'] = Variable<bool>(isCompleted);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_dirty'] = Variable<bool>(isDirty);
    map['updated_at_us'] = Variable<int>(updatedAtUs);
    return map;
  }

  LessonProgressTableCompanion toCompanion(bool nullToAbsent) {
    return LessonProgressTableCompanion(
      lessonId: Value(lessonId),
      positionMs: positionMs == null && nullToAbsent
          ? const Value.absent()
          : Value(positionMs),
      isCompleted: isCompleted == null && nullToAbsent
          ? const Value.absent()
          : Value(isCompleted),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isDirty: Value(isDirty),
      updatedAtUs: Value(updatedAtUs),
    );
  }

  factory LocalLessonProgress.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalLessonProgress(
      lessonId: serializer.fromJson<String>(json['lessonId']),
      positionMs: serializer.fromJson<int?>(json['positionMs']),
      isCompleted: serializer.fromJson<bool?>(json['isCompleted']),
      notes: serializer.fromJson<String?>(json['notes']),
      isDirty: serializer.fromJson<bool>(json['isDirty']),
      updatedAtUs: serializer.fromJson<int>(json['updatedAtUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lessonId': serializer.toJson<String>(lessonId),
      'positionMs': serializer.toJson<int?>(positionMs),
      'isCompleted': serializer.toJson<bool?>(isCompleted),
      'notes': serializer.toJson<String?>(notes),
      'isDirty': serializer.toJson<bool>(isDirty),
      'updatedAtUs': serializer.toJson<int>(updatedAtUs),
    };
  }

  LocalLessonProgress copyWith({
    String? lessonId,
    Value<int?> positionMs = const Value.absent(),
    Value<bool?> isCompleted = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isDirty,
    int? updatedAtUs,
  }) => LocalLessonProgress(
    lessonId: lessonId ?? this.lessonId,
    positionMs: positionMs.present ? positionMs.value : this.positionMs,
    isCompleted: isCompleted.present ? isCompleted.value : this.isCompleted,
    notes: notes.present ? notes.value : this.notes,
    isDirty: isDirty ?? this.isDirty,
    updatedAtUs: updatedAtUs ?? this.updatedAtUs,
  );
  LocalLessonProgress copyWithCompanion(LessonProgressTableCompanion data) {
    return LocalLessonProgress(
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      positionMs: data.positionMs.present
          ? data.positionMs.value
          : this.positionMs,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      notes: data.notes.present ? data.notes.value : this.notes,
      isDirty: data.isDirty.present ? data.isDirty.value : this.isDirty,
      updatedAtUs: data.updatedAtUs.present
          ? data.updatedAtUs.value
          : this.updatedAtUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalLessonProgress(')
          ..write('lessonId: $lessonId, ')
          ..write('positionMs: $positionMs, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('notes: $notes, ')
          ..write('isDirty: $isDirty, ')
          ..write('updatedAtUs: $updatedAtUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    lessonId,
    positionMs,
    isCompleted,
    notes,
    isDirty,
    updatedAtUs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalLessonProgress &&
          other.lessonId == this.lessonId &&
          other.positionMs == this.positionMs &&
          other.isCompleted == this.isCompleted &&
          other.notes == this.notes &&
          other.isDirty == this.isDirty &&
          other.updatedAtUs == this.updatedAtUs);
}

class LessonProgressTableCompanion
    extends UpdateCompanion<LocalLessonProgress> {
  final Value<String> lessonId;
  final Value<int?> positionMs;
  final Value<bool?> isCompleted;
  final Value<String?> notes;
  final Value<bool> isDirty;
  final Value<int> updatedAtUs;
  final Value<int> rowid;
  const LessonProgressTableCompanion({
    this.lessonId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDirty = const Value.absent(),
    this.updatedAtUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonProgressTableCompanion.insert({
    required String lessonId,
    this.positionMs = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.notes = const Value.absent(),
    this.isDirty = const Value.absent(),
    required int updatedAtUs,
    this.rowid = const Value.absent(),
  }) : lessonId = Value(lessonId),
       updatedAtUs = Value(updatedAtUs);
  static Insertable<LocalLessonProgress> custom({
    Expression<String>? lessonId,
    Expression<int>? positionMs,
    Expression<bool>? isCompleted,
    Expression<String>? notes,
    Expression<bool>? isDirty,
    Expression<int>? updatedAtUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lessonId != null) 'lesson_id': lessonId,
      if (positionMs != null) 'position_ms': positionMs,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (notes != null) 'notes': notes,
      if (isDirty != null) 'is_dirty': isDirty,
      if (updatedAtUs != null) 'updated_at_us': updatedAtUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonProgressTableCompanion copyWith({
    Value<String>? lessonId,
    Value<int?>? positionMs,
    Value<bool?>? isCompleted,
    Value<String?>? notes,
    Value<bool>? isDirty,
    Value<int>? updatedAtUs,
    Value<int>? rowid,
  }) {
    return LessonProgressTableCompanion(
      lessonId: lessonId ?? this.lessonId,
      positionMs: positionMs ?? this.positionMs,
      isCompleted: isCompleted ?? this.isCompleted,
      notes: notes ?? this.notes,
      isDirty: isDirty ?? this.isDirty,
      updatedAtUs: updatedAtUs ?? this.updatedAtUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isDirty.present) {
      map['is_dirty'] = Variable<bool>(isDirty.value);
    }
    if (updatedAtUs.present) {
      map['updated_at_us'] = Variable<int>(updatedAtUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgressTableCompanion(')
          ..write('lessonId: $lessonId, ')
          ..write('positionMs: $positionMs, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('notes: $notes, ')
          ..write('isDirty: $isDirty, ')
          ..write('updatedAtUs: $updatedAtUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CourseFileTableTable extends CourseFileTable
    with TableInfo<$CourseFileTableTable, CourseFileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CourseFileTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadedAtUsMeta = const VerificationMeta(
    'downloadedAtUs',
  );
  @override
  late final GeneratedColumn<int> downloadedAtUs = GeneratedColumn<int>(
    'downloaded_at_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    path,
    unitId,
    sizeBytes,
    downloadedAtUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'course_file';
  @override
  VerificationContext validateIntegrity(
    Insertable<CourseFileData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('downloaded_at_us')) {
      context.handle(
        _downloadedAtUsMeta,
        downloadedAtUs.isAcceptableOrUnknown(
          data['downloaded_at_us']!,
          _downloadedAtUsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedAtUsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {path};
  @override
  CourseFileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourseFileData(
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      downloadedAtUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downloaded_at_us'],
      )!,
    );
  }

  @override
  $CourseFileTableTable createAlias(String alias) {
    return $CourseFileTableTable(attachedDatabase, alias);
  }
}

class CourseFileData extends DataClass implements Insertable<CourseFileData> {
  /// Caminho na API sem a assinatura, que muda de hora a hora (ex.: "media/{user}/{curso}/u13/…/video.mp4").
  final String path;
  final String unitId;
  final int sizeBytes;
  final int downloadedAtUs;
  const CourseFileData({
    required this.path,
    required this.unitId,
    required this.sizeBytes,
    required this.downloadedAtUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['path'] = Variable<String>(path);
    map['unit_id'] = Variable<String>(unitId);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['downloaded_at_us'] = Variable<int>(downloadedAtUs);
    return map;
  }

  CourseFileTableCompanion toCompanion(bool nullToAbsent) {
    return CourseFileTableCompanion(
      path: Value(path),
      unitId: Value(unitId),
      sizeBytes: Value(sizeBytes),
      downloadedAtUs: Value(downloadedAtUs),
    );
  }

  factory CourseFileData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourseFileData(
      path: serializer.fromJson<String>(json['path']),
      unitId: serializer.fromJson<String>(json['unitId']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      downloadedAtUs: serializer.fromJson<int>(json['downloadedAtUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'path': serializer.toJson<String>(path),
      'unitId': serializer.toJson<String>(unitId),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'downloadedAtUs': serializer.toJson<int>(downloadedAtUs),
    };
  }

  CourseFileData copyWith({
    String? path,
    String? unitId,
    int? sizeBytes,
    int? downloadedAtUs,
  }) => CourseFileData(
    path: path ?? this.path,
    unitId: unitId ?? this.unitId,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    downloadedAtUs: downloadedAtUs ?? this.downloadedAtUs,
  );
  CourseFileData copyWithCompanion(CourseFileTableCompanion data) {
    return CourseFileData(
      path: data.path.present ? data.path.value : this.path,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      downloadedAtUs: data.downloadedAtUs.present
          ? data.downloadedAtUs.value
          : this.downloadedAtUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourseFileData(')
          ..write('path: $path, ')
          ..write('unitId: $unitId, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAtUs: $downloadedAtUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(path, unitId, sizeBytes, downloadedAtUs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourseFileData &&
          other.path == this.path &&
          other.unitId == this.unitId &&
          other.sizeBytes == this.sizeBytes &&
          other.downloadedAtUs == this.downloadedAtUs);
}

class CourseFileTableCompanion extends UpdateCompanion<CourseFileData> {
  final Value<String> path;
  final Value<String> unitId;
  final Value<int> sizeBytes;
  final Value<int> downloadedAtUs;
  final Value<int> rowid;
  const CourseFileTableCompanion({
    this.path = const Value.absent(),
    this.unitId = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.downloadedAtUs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CourseFileTableCompanion.insert({
    required String path,
    required String unitId,
    required int sizeBytes,
    required int downloadedAtUs,
    this.rowid = const Value.absent(),
  }) : path = Value(path),
       unitId = Value(unitId),
       sizeBytes = Value(sizeBytes),
       downloadedAtUs = Value(downloadedAtUs);
  static Insertable<CourseFileData> custom({
    Expression<String>? path,
    Expression<String>? unitId,
    Expression<int>? sizeBytes,
    Expression<int>? downloadedAtUs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (path != null) 'path': path,
      if (unitId != null) 'unit_id': unitId,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (downloadedAtUs != null) 'downloaded_at_us': downloadedAtUs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CourseFileTableCompanion copyWith({
    Value<String>? path,
    Value<String>? unitId,
    Value<int>? sizeBytes,
    Value<int>? downloadedAtUs,
    Value<int>? rowid,
  }) {
    return CourseFileTableCompanion(
      path: path ?? this.path,
      unitId: unitId ?? this.unitId,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      downloadedAtUs: downloadedAtUs ?? this.downloadedAtUs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (downloadedAtUs.present) {
      map['downloaded_at_us'] = Variable<int>(downloadedAtUs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CourseFileTableCompanion(')
          ..write('path: $path, ')
          ..write('unitId: $unitId, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAtUs: $downloadedAtUs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DeckTableTable deckTable = $DeckTableTable(this);
  late final $CardTableTable cardTable = $CardTableTable(this);
  late final $PendingSyncTableTable pendingSyncTable = $PendingSyncTableTable(
    this,
  );
  late final $CourseCacheTableTable courseCacheTable = $CourseCacheTableTable(
    this,
  );
  late final $LessonProgressTableTable lessonProgressTable =
      $LessonProgressTableTable(this);
  late final $CourseFileTableTable courseFileTable = $CourseFileTableTable(
    this,
  );
  late final DeckDao deckDao = DeckDao(this as AppDatabase);
  late final CardDao cardDao = CardDao(this as AppDatabase);
  late final CourseDao courseDao = CourseDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    deckTable,
    cardTable,
    pendingSyncTable,
    courseCacheTable,
    lessonProgressTable,
    courseFileTable,
  ];
}

typedef $$DeckTableTableCreateCompanionBuilder =
    DeckTableCompanion Function({
      required String id,
      required String userId,
      required String name,
      Value<String?> description,
      required String language,
      required String nativeLanguage,
      Value<int> maxNewCardsPerDay,
      Value<int> maxReviewsPerDay,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> lastSyncAt,
      Value<int> rowid,
    });
typedef $$DeckTableTableUpdateCompanionBuilder =
    DeckTableCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> name,
      Value<String?> description,
      Value<String> language,
      Value<String> nativeLanguage,
      Value<int> maxNewCardsPerDay,
      Value<int> maxReviewsPerDay,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> lastSyncAt,
      Value<int> rowid,
    });

class $$DeckTableTableFilterComposer
    extends Composer<_$AppDatabase, $DeckTableTable> {
  $$DeckTableTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeLanguage => $composableBuilder(
    column: $table.nativeLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxNewCardsPerDay => $composableBuilder(
    column: $table.maxNewCardsPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxReviewsPerDay => $composableBuilder(
    column: $table.maxReviewsPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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

  ColumnFilters<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeckTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DeckTableTable> {
  $$DeckTableTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeLanguage => $composableBuilder(
    column: $table.nativeLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxNewCardsPerDay => $composableBuilder(
    column: $table.maxNewCardsPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxReviewsPerDay => $composableBuilder(
    column: $table.maxReviewsPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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

  ColumnOrderings<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeckTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeckTableTable> {
  $$DeckTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get nativeLanguage => $composableBuilder(
    column: $table.nativeLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxNewCardsPerDay => $composableBuilder(
    column: $table.maxNewCardsPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxReviewsPerDay => $composableBuilder(
    column: $table.maxReviewsPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => column,
  );
}

class $$DeckTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeckTableTable,
          DeckTableData,
          $$DeckTableTableFilterComposer,
          $$DeckTableTableOrderingComposer,
          $$DeckTableTableAnnotationComposer,
          $$DeckTableTableCreateCompanionBuilder,
          $$DeckTableTableUpdateCompanionBuilder,
          (
            DeckTableData,
            BaseReferences<_$AppDatabase, $DeckTableTable, DeckTableData>,
          ),
          DeckTableData,
          PrefetchHooks Function()
        > {
  $$DeckTableTableTableManager(_$AppDatabase db, $DeckTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeckTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeckTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeckTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> nativeLanguage = const Value.absent(),
                Value<int> maxNewCardsPerDay = const Value.absent(),
                Value<int> maxReviewsPerDay = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeckTableCompanion(
                id: id,
                userId: userId,
                name: name,
                description: description,
                language: language,
                nativeLanguage: nativeLanguage,
                maxNewCardsPerDay: maxNewCardsPerDay,
                maxReviewsPerDay: maxReviewsPerDay,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastSyncAt: lastSyncAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String name,
                Value<String?> description = const Value.absent(),
                required String language,
                required String nativeLanguage,
                Value<int> maxNewCardsPerDay = const Value.absent(),
                Value<int> maxReviewsPerDay = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> lastSyncAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeckTableCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                description: description,
                language: language,
                nativeLanguage: nativeLanguage,
                maxNewCardsPerDay: maxNewCardsPerDay,
                maxReviewsPerDay: maxReviewsPerDay,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastSyncAt: lastSyncAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeckTableTable, DeckTableData>(table),
                  BaseReferences<_$AppDatabase, $DeckTableTable, DeckTableData>(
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

typedef $$DeckTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeckTableTable,
      DeckTableData,
      $$DeckTableTableFilterComposer,
      $$DeckTableTableOrderingComposer,
      $$DeckTableTableAnnotationComposer,
      $$DeckTableTableCreateCompanionBuilder,
      $$DeckTableTableUpdateCompanionBuilder,
      (
        DeckTableData,
        BaseReferences<_$AppDatabase, $DeckTableTable, DeckTableData>,
      ),
      DeckTableData,
      PrefetchHooks Function()
    >;
typedef $$CardTableTableCreateCompanionBuilder =
    CardTableCompanion Function({
      required String id,
      required String deckId,
      required String front,
      required String back,
      Value<String?> pronunciation,
      Value<String?> audioPath,
      Value<String?> cefrLevel,
      Value<int> listeningRepetitions,
      Value<double> listeningEaseFactor,
      Value<int> listeningInterval,
      Value<DateTime?> listeningNextReview,
      Value<int> speakingRepetitions,
      Value<double> speakingEaseFactor,
      Value<int> speakingInterval,
      Value<DateTime?> speakingNextReview,
      Value<bool> isActive,
      required DateTime updatedAt,
      Value<int?> createdAtUs,
      Value<int> rowid,
    });
typedef $$CardTableTableUpdateCompanionBuilder =
    CardTableCompanion Function({
      Value<String> id,
      Value<String> deckId,
      Value<String> front,
      Value<String> back,
      Value<String?> pronunciation,
      Value<String?> audioPath,
      Value<String?> cefrLevel,
      Value<int> listeningRepetitions,
      Value<double> listeningEaseFactor,
      Value<int> listeningInterval,
      Value<DateTime?> listeningNextReview,
      Value<int> speakingRepetitions,
      Value<double> speakingEaseFactor,
      Value<int> speakingInterval,
      Value<DateTime?> speakingNextReview,
      Value<bool> isActive,
      Value<DateTime> updatedAt,
      Value<int?> createdAtUs,
      Value<int> rowid,
    });

class $$CardTableTableFilterComposer
    extends Composer<_$AppDatabase, $CardTableTable> {
  $$CardTableTableFilterComposer({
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

  ColumnFilters<String> get deckId => $composableBuilder(
    column: $table.deckId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get front => $composableBuilder(
    column: $table.front,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get back => $composableBuilder(
    column: $table.back,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pronunciation => $composableBuilder(
    column: $table.pronunciation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listeningRepetitions => $composableBuilder(
    column: $table.listeningRepetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get listeningEaseFactor => $composableBuilder(
    column: $table.listeningEaseFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listeningInterval => $composableBuilder(
    column: $table.listeningInterval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get listeningNextReview => $composableBuilder(
    column: $table.listeningNextReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get speakingRepetitions => $composableBuilder(
    column: $table.speakingRepetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speakingEaseFactor => $composableBuilder(
    column: $table.speakingEaseFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get speakingInterval => $composableBuilder(
    column: $table.speakingInterval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get speakingNextReview => $composableBuilder(
    column: $table.speakingNextReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUs => $composableBuilder(
    column: $table.createdAtUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CardTableTable> {
  $$CardTableTableOrderingComposer({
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

  ColumnOrderings<String> get deckId => $composableBuilder(
    column: $table.deckId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get front => $composableBuilder(
    column: $table.front,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get back => $composableBuilder(
    column: $table.back,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pronunciation => $composableBuilder(
    column: $table.pronunciation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPath => $composableBuilder(
    column: $table.audioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cefrLevel => $composableBuilder(
    column: $table.cefrLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listeningRepetitions => $composableBuilder(
    column: $table.listeningRepetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get listeningEaseFactor => $composableBuilder(
    column: $table.listeningEaseFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listeningInterval => $composableBuilder(
    column: $table.listeningInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get listeningNextReview => $composableBuilder(
    column: $table.listeningNextReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get speakingRepetitions => $composableBuilder(
    column: $table.speakingRepetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speakingEaseFactor => $composableBuilder(
    column: $table.speakingEaseFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get speakingInterval => $composableBuilder(
    column: $table.speakingInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get speakingNextReview => $composableBuilder(
    column: $table.speakingNextReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUs => $composableBuilder(
    column: $table.createdAtUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardTableTable> {
  $$CardTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deckId =>
      $composableBuilder(column: $table.deckId, builder: (column) => column);

  GeneratedColumn<String> get front =>
      $composableBuilder(column: $table.front, builder: (column) => column);

  GeneratedColumn<String> get back =>
      $composableBuilder(column: $table.back, builder: (column) => column);

  GeneratedColumn<String> get pronunciation => $composableBuilder(
    column: $table.pronunciation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioPath =>
      $composableBuilder(column: $table.audioPath, builder: (column) => column);

  GeneratedColumn<String> get cefrLevel =>
      $composableBuilder(column: $table.cefrLevel, builder: (column) => column);

  GeneratedColumn<int> get listeningRepetitions => $composableBuilder(
    column: $table.listeningRepetitions,
    builder: (column) => column,
  );

  GeneratedColumn<double> get listeningEaseFactor => $composableBuilder(
    column: $table.listeningEaseFactor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get listeningInterval => $composableBuilder(
    column: $table.listeningInterval,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get listeningNextReview => $composableBuilder(
    column: $table.listeningNextReview,
    builder: (column) => column,
  );

  GeneratedColumn<int> get speakingRepetitions => $composableBuilder(
    column: $table.speakingRepetitions,
    builder: (column) => column,
  );

  GeneratedColumn<double> get speakingEaseFactor => $composableBuilder(
    column: $table.speakingEaseFactor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get speakingInterval => $composableBuilder(
    column: $table.speakingInterval,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get speakingNextReview => $composableBuilder(
    column: $table.speakingNextReview,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAtUs => $composableBuilder(
    column: $table.createdAtUs,
    builder: (column) => column,
  );
}

class $$CardTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardTableTable,
          CardTableData,
          $$CardTableTableFilterComposer,
          $$CardTableTableOrderingComposer,
          $$CardTableTableAnnotationComposer,
          $$CardTableTableCreateCompanionBuilder,
          $$CardTableTableUpdateCompanionBuilder,
          (
            CardTableData,
            BaseReferences<_$AppDatabase, $CardTableTable, CardTableData>,
          ),
          CardTableData,
          PrefetchHooks Function()
        > {
  $$CardTableTableTableManager(_$AppDatabase db, $CardTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> deckId = const Value.absent(),
                Value<String> front = const Value.absent(),
                Value<String> back = const Value.absent(),
                Value<String?> pronunciation = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String?> cefrLevel = const Value.absent(),
                Value<int> listeningRepetitions = const Value.absent(),
                Value<double> listeningEaseFactor = const Value.absent(),
                Value<int> listeningInterval = const Value.absent(),
                Value<DateTime?> listeningNextReview = const Value.absent(),
                Value<int> speakingRepetitions = const Value.absent(),
                Value<double> speakingEaseFactor = const Value.absent(),
                Value<int> speakingInterval = const Value.absent(),
                Value<DateTime?> speakingNextReview = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int?> createdAtUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardTableCompanion(
                id: id,
                deckId: deckId,
                front: front,
                back: back,
                pronunciation: pronunciation,
                audioPath: audioPath,
                cefrLevel: cefrLevel,
                listeningRepetitions: listeningRepetitions,
                listeningEaseFactor: listeningEaseFactor,
                listeningInterval: listeningInterval,
                listeningNextReview: listeningNextReview,
                speakingRepetitions: speakingRepetitions,
                speakingEaseFactor: speakingEaseFactor,
                speakingInterval: speakingInterval,
                speakingNextReview: speakingNextReview,
                isActive: isActive,
                updatedAt: updatedAt,
                createdAtUs: createdAtUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String deckId,
                required String front,
                required String back,
                Value<String?> pronunciation = const Value.absent(),
                Value<String?> audioPath = const Value.absent(),
                Value<String?> cefrLevel = const Value.absent(),
                Value<int> listeningRepetitions = const Value.absent(),
                Value<double> listeningEaseFactor = const Value.absent(),
                Value<int> listeningInterval = const Value.absent(),
                Value<DateTime?> listeningNextReview = const Value.absent(),
                Value<int> speakingRepetitions = const Value.absent(),
                Value<double> speakingEaseFactor = const Value.absent(),
                Value<int> speakingInterval = const Value.absent(),
                Value<DateTime?> speakingNextReview = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime updatedAt,
                Value<int?> createdAtUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardTableCompanion.insert(
                id: id,
                deckId: deckId,
                front: front,
                back: back,
                pronunciation: pronunciation,
                audioPath: audioPath,
                cefrLevel: cefrLevel,
                listeningRepetitions: listeningRepetitions,
                listeningEaseFactor: listeningEaseFactor,
                listeningInterval: listeningInterval,
                listeningNextReview: listeningNextReview,
                speakingRepetitions: speakingRepetitions,
                speakingEaseFactor: speakingEaseFactor,
                speakingInterval: speakingInterval,
                speakingNextReview: speakingNextReview,
                isActive: isActive,
                updatedAt: updatedAt,
                createdAtUs: createdAtUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardTableTable, CardTableData>(table),
                  BaseReferences<_$AppDatabase, $CardTableTable, CardTableData>(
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

typedef $$CardTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardTableTable,
      CardTableData,
      $$CardTableTableFilterComposer,
      $$CardTableTableOrderingComposer,
      $$CardTableTableAnnotationComposer,
      $$CardTableTableCreateCompanionBuilder,
      $$CardTableTableUpdateCompanionBuilder,
      (
        CardTableData,
        BaseReferences<_$AppDatabase, $CardTableTable, CardTableData>,
      ),
      CardTableData,
      PrefetchHooks Function()
    >;
typedef $$PendingSyncTableTableCreateCompanionBuilder =
    PendingSyncTableCompanion Function({
      Value<int> id,
      required String operation,
      required String payload,
      required DateTime createdAt,
      Value<int> retryCount,
    });
typedef $$PendingSyncTableTableUpdateCompanionBuilder =
    PendingSyncTableCompanion Function({
      Value<int> id,
      Value<String> operation,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<int> retryCount,
    });

class $$PendingSyncTableTableFilterComposer
    extends Composer<_$AppDatabase, $PendingSyncTableTable> {
  $$PendingSyncTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingSyncTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingSyncTableTable> {
  $$PendingSyncTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingSyncTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingSyncTableTable> {
  $$PendingSyncTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );
}

class $$PendingSyncTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingSyncTableTable,
          PendingSyncData,
          $$PendingSyncTableTableFilterComposer,
          $$PendingSyncTableTableOrderingComposer,
          $$PendingSyncTableTableAnnotationComposer,
          $$PendingSyncTableTableCreateCompanionBuilder,
          $$PendingSyncTableTableUpdateCompanionBuilder,
          (
            PendingSyncData,
            BaseReferences<
              _$AppDatabase,
              $PendingSyncTableTable,
              PendingSyncData
            >,
          ),
          PendingSyncData,
          PrefetchHooks Function()
        > {
  $$PendingSyncTableTableTableManager(
    _$AppDatabase db,
    $PendingSyncTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingSyncTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingSyncTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingSyncTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
              }) => PendingSyncTableCompanion(
                id: id,
                operation: operation,
                payload: payload,
                createdAt: createdAt,
                retryCount: retryCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String operation,
                required String payload,
                required DateTime createdAt,
                Value<int> retryCount = const Value.absent(),
              }) => PendingSyncTableCompanion.insert(
                id: id,
                operation: operation,
                payload: payload,
                createdAt: createdAt,
                retryCount: retryCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingSyncTableTable, PendingSyncData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingSyncTableTable,
                    PendingSyncData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingSyncTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingSyncTableTable,
      PendingSyncData,
      $$PendingSyncTableTableFilterComposer,
      $$PendingSyncTableTableOrderingComposer,
      $$PendingSyncTableTableAnnotationComposer,
      $$PendingSyncTableTableCreateCompanionBuilder,
      $$PendingSyncTableTableUpdateCompanionBuilder,
      (
        PendingSyncData,
        BaseReferences<_$AppDatabase, $PendingSyncTableTable, PendingSyncData>,
      ),
      PendingSyncData,
      PrefetchHooks Function()
    >;
typedef $$CourseCacheTableTableCreateCompanionBuilder =
    CourseCacheTableCompanion Function({
      required String cacheKey,
      required String body,
      required int savedAtUs,
      Value<int> rowid,
    });
typedef $$CourseCacheTableTableUpdateCompanionBuilder =
    CourseCacheTableCompanion Function({
      Value<String> cacheKey,
      Value<String> body,
      Value<int> savedAtUs,
      Value<int> rowid,
    });

class $$CourseCacheTableTableFilterComposer
    extends Composer<_$AppDatabase, $CourseCacheTableTable> {
  $$CourseCacheTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAtUs => $composableBuilder(
    column: $table.savedAtUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CourseCacheTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CourseCacheTableTable> {
  $$CourseCacheTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAtUs => $composableBuilder(
    column: $table.savedAtUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CourseCacheTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CourseCacheTableTable> {
  $$CourseCacheTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get savedAtUs =>
      $composableBuilder(column: $table.savedAtUs, builder: (column) => column);
}

class $$CourseCacheTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CourseCacheTableTable,
          CourseCacheData,
          $$CourseCacheTableTableFilterComposer,
          $$CourseCacheTableTableOrderingComposer,
          $$CourseCacheTableTableAnnotationComposer,
          $$CourseCacheTableTableCreateCompanionBuilder,
          $$CourseCacheTableTableUpdateCompanionBuilder,
          (
            CourseCacheData,
            BaseReferences<
              _$AppDatabase,
              $CourseCacheTableTable,
              CourseCacheData
            >,
          ),
          CourseCacheData,
          PrefetchHooks Function()
        > {
  $$CourseCacheTableTableTableManager(
    _$AppDatabase db,
    $CourseCacheTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CourseCacheTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CourseCacheTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CourseCacheTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> savedAtUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CourseCacheTableCompanion(
                cacheKey: cacheKey,
                body: body,
                savedAtUs: savedAtUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String body,
                required int savedAtUs,
                Value<int> rowid = const Value.absent(),
              }) => CourseCacheTableCompanion.insert(
                cacheKey: cacheKey,
                body: body,
                savedAtUs: savedAtUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CourseCacheTableTable, CourseCacheData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CourseCacheTableTable,
                    CourseCacheData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CourseCacheTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CourseCacheTableTable,
      CourseCacheData,
      $$CourseCacheTableTableFilterComposer,
      $$CourseCacheTableTableOrderingComposer,
      $$CourseCacheTableTableAnnotationComposer,
      $$CourseCacheTableTableCreateCompanionBuilder,
      $$CourseCacheTableTableUpdateCompanionBuilder,
      (
        CourseCacheData,
        BaseReferences<_$AppDatabase, $CourseCacheTableTable, CourseCacheData>,
      ),
      CourseCacheData,
      PrefetchHooks Function()
    >;
typedef $$LessonProgressTableTableCreateCompanionBuilder =
    LessonProgressTableCompanion Function({
      required String lessonId,
      Value<int?> positionMs,
      Value<bool?> isCompleted,
      Value<String?> notes,
      Value<bool> isDirty,
      required int updatedAtUs,
      Value<int> rowid,
    });
typedef $$LessonProgressTableTableUpdateCompanionBuilder =
    LessonProgressTableCompanion Function({
      Value<String> lessonId,
      Value<int?> positionMs,
      Value<bool?> isCompleted,
      Value<String?> notes,
      Value<bool> isDirty,
      Value<int> updatedAtUs,
      Value<int> rowid,
    });

class $$LessonProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $LessonProgressTableTable> {
  $$LessonProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUs => $composableBuilder(
    column: $table.updatedAtUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LessonProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonProgressTableTable> {
  $$LessonProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDirty => $composableBuilder(
    column: $table.isDirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUs => $composableBuilder(
    column: $table.updatedAtUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonProgressTableTable> {
  $$LessonProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isDirty =>
      $composableBuilder(column: $table.isDirty, builder: (column) => column);

  GeneratedColumn<int> get updatedAtUs => $composableBuilder(
    column: $table.updatedAtUs,
    builder: (column) => column,
  );
}

class $$LessonProgressTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonProgressTableTable,
          LocalLessonProgress,
          $$LessonProgressTableTableFilterComposer,
          $$LessonProgressTableTableOrderingComposer,
          $$LessonProgressTableTableAnnotationComposer,
          $$LessonProgressTableTableCreateCompanionBuilder,
          $$LessonProgressTableTableUpdateCompanionBuilder,
          (
            LocalLessonProgress,
            BaseReferences<
              _$AppDatabase,
              $LessonProgressTableTable,
              LocalLessonProgress
            >,
          ),
          LocalLessonProgress,
          PrefetchHooks Function()
        > {
  $$LessonProgressTableTableTableManager(
    _$AppDatabase db,
    $LessonProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonProgressTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LessonProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> lessonId = const Value.absent(),
                Value<int?> positionMs = const Value.absent(),
                Value<bool?> isCompleted = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isDirty = const Value.absent(),
                Value<int> updatedAtUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressTableCompanion(
                lessonId: lessonId,
                positionMs: positionMs,
                isCompleted: isCompleted,
                notes: notes,
                isDirty: isDirty,
                updatedAtUs: updatedAtUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lessonId,
                Value<int?> positionMs = const Value.absent(),
                Value<bool?> isCompleted = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isDirty = const Value.absent(),
                required int updatedAtUs,
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressTableCompanion.insert(
                lessonId: lessonId,
                positionMs: positionMs,
                isCompleted: isCompleted,
                notes: notes,
                isDirty: isDirty,
                updatedAtUs: updatedAtUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonProgressTableTable, LocalLessonProgress>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LessonProgressTableTable,
                    LocalLessonProgress
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LessonProgressTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonProgressTableTable,
      LocalLessonProgress,
      $$LessonProgressTableTableFilterComposer,
      $$LessonProgressTableTableOrderingComposer,
      $$LessonProgressTableTableAnnotationComposer,
      $$LessonProgressTableTableCreateCompanionBuilder,
      $$LessonProgressTableTableUpdateCompanionBuilder,
      (
        LocalLessonProgress,
        BaseReferences<
          _$AppDatabase,
          $LessonProgressTableTable,
          LocalLessonProgress
        >,
      ),
      LocalLessonProgress,
      PrefetchHooks Function()
    >;
typedef $$CourseFileTableTableCreateCompanionBuilder =
    CourseFileTableCompanion Function({
      required String path,
      required String unitId,
      required int sizeBytes,
      required int downloadedAtUs,
      Value<int> rowid,
    });
typedef $$CourseFileTableTableUpdateCompanionBuilder =
    CourseFileTableCompanion Function({
      Value<String> path,
      Value<String> unitId,
      Value<int> sizeBytes,
      Value<int> downloadedAtUs,
      Value<int> rowid,
    });

class $$CourseFileTableTableFilterComposer
    extends Composer<_$AppDatabase, $CourseFileTableTable> {
  $$CourseFileTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downloadedAtUs => $composableBuilder(
    column: $table.downloadedAtUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CourseFileTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CourseFileTableTable> {
  $$CourseFileTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downloadedAtUs => $composableBuilder(
    column: $table.downloadedAtUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CourseFileTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CourseFileTableTable> {
  $$CourseFileTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get downloadedAtUs => $composableBuilder(
    column: $table.downloadedAtUs,
    builder: (column) => column,
  );
}

class $$CourseFileTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CourseFileTableTable,
          CourseFileData,
          $$CourseFileTableTableFilterComposer,
          $$CourseFileTableTableOrderingComposer,
          $$CourseFileTableTableAnnotationComposer,
          $$CourseFileTableTableCreateCompanionBuilder,
          $$CourseFileTableTableUpdateCompanionBuilder,
          (
            CourseFileData,
            BaseReferences<
              _$AppDatabase,
              $CourseFileTableTable,
              CourseFileData
            >,
          ),
          CourseFileData,
          PrefetchHooks Function()
        > {
  $$CourseFileTableTableTableManager(
    _$AppDatabase db,
    $CourseFileTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CourseFileTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CourseFileTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CourseFileTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> path = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int> downloadedAtUs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CourseFileTableCompanion(
                path: path,
                unitId: unitId,
                sizeBytes: sizeBytes,
                downloadedAtUs: downloadedAtUs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String path,
                required String unitId,
                required int sizeBytes,
                required int downloadedAtUs,
                Value<int> rowid = const Value.absent(),
              }) => CourseFileTableCompanion.insert(
                path: path,
                unitId: unitId,
                sizeBytes: sizeBytes,
                downloadedAtUs: downloadedAtUs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CourseFileTableTable, CourseFileData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CourseFileTableTable,
                    CourseFileData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CourseFileTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CourseFileTableTable,
      CourseFileData,
      $$CourseFileTableTableFilterComposer,
      $$CourseFileTableTableOrderingComposer,
      $$CourseFileTableTableAnnotationComposer,
      $$CourseFileTableTableCreateCompanionBuilder,
      $$CourseFileTableTableUpdateCompanionBuilder,
      (
        CourseFileData,
        BaseReferences<_$AppDatabase, $CourseFileTableTable, CourseFileData>,
      ),
      CourseFileData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DeckTableTableTableManager get deckTable =>
      $$DeckTableTableTableManager(_db, _db.deckTable);
  $$CardTableTableTableManager get cardTable =>
      $$CardTableTableTableManager(_db, _db.cardTable);
  $$PendingSyncTableTableTableManager get pendingSyncTable =>
      $$PendingSyncTableTableTableManager(_db, _db.pendingSyncTable);
  $$CourseCacheTableTableTableManager get courseCacheTable =>
      $$CourseCacheTableTableTableManager(_db, _db.courseCacheTable);
  $$LessonProgressTableTableTableManager get lessonProgressTable =>
      $$LessonProgressTableTableTableManager(_db, _db.lessonProgressTable);
  $$CourseFileTableTableTableManager get courseFileTable =>
      $$CourseFileTableTableTableManager(_db, _db.courseFileTable);
}

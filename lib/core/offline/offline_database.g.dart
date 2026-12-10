// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_database.dart';

// ignore_for_file: type=lint
class $PublishedResultCacheTable extends PublishedResultCache
    with TableInfo<$PublishedResultCacheTable, PublishedResultCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PublishedResultCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _resultIdMeta = const VerificationMeta(
    'resultId',
  );
  @override
  late final GeneratedColumn<String> resultId = GeneratedColumn<String>(
    'result_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseCodeMeta = const VerificationMeta(
    'courseCode',
  );
  @override
  late final GeneratedColumn<String> courseCode = GeneratedColumn<String>(
    'course_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseTitleMeta = const VerificationMeta(
    'courseTitle',
  );
  @override
  late final GeneratedColumn<String> courseTitle = GeneratedColumn<String>(
    'course_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditUnitsMeta = const VerificationMeta(
    'creditUnits',
  );
  @override
  late final GeneratedColumn<double> creditUnits = GeneratedColumn<double>(
    'credit_units',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _letterGradeMeta = const VerificationMeta(
    'letterGrade',
  );
  @override
  late final GeneratedColumn<String> letterGrade = GeneratedColumn<String>(
    'letter_grade',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradePointMeta = const VerificationMeta(
    'gradePoint',
  );
  @override
  late final GeneratedColumn<double> gradePoint = GeneratedColumn<double>(
    'grade_point',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<String> publishedAt = GeneratedColumn<String>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    resultId,
    courseCode,
    courseTitle,
    creditUnits,
    letterGrade,
    gradePoint,
    publishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'published_result_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<PublishedResultCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('result_id')) {
      context.handle(
        _resultIdMeta,
        resultId.isAcceptableOrUnknown(data['result_id']!, _resultIdMeta),
      );
    } else if (isInserting) {
      context.missing(_resultIdMeta);
    }
    if (data.containsKey('course_code')) {
      context.handle(
        _courseCodeMeta,
        courseCode.isAcceptableOrUnknown(data['course_code']!, _courseCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_courseCodeMeta);
    }
    if (data.containsKey('course_title')) {
      context.handle(
        _courseTitleMeta,
        courseTitle.isAcceptableOrUnknown(
          data['course_title']!,
          _courseTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_courseTitleMeta);
    }
    if (data.containsKey('credit_units')) {
      context.handle(
        _creditUnitsMeta,
        creditUnits.isAcceptableOrUnknown(
          data['credit_units']!,
          _creditUnitsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_creditUnitsMeta);
    }
    if (data.containsKey('letter_grade')) {
      context.handle(
        _letterGradeMeta,
        letterGrade.isAcceptableOrUnknown(
          data['letter_grade']!,
          _letterGradeMeta,
        ),
      );
    }
    if (data.containsKey('grade_point')) {
      context.handle(
        _gradePointMeta,
        gradePoint.isAcceptableOrUnknown(data['grade_point']!, _gradePointMeta),
      );
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {resultId};
  @override
  PublishedResultCacheData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PublishedResultCacheData(
      resultId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_id'],
      )!,
      courseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_code'],
      )!,
      courseTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_title'],
      )!,
      creditUnits: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}credit_units'],
      )!,
      letterGrade: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}letter_grade'],
      ),
      gradePoint: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grade_point'],
      ),
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}published_at'],
      )!,
    );
  }

  @override
  $PublishedResultCacheTable createAlias(String alias) {
    return $PublishedResultCacheTable(attachedDatabase, alias);
  }
}

class PublishedResultCacheData extends DataClass
    implements Insertable<PublishedResultCacheData> {
  final String resultId;
  final String courseCode;
  final String courseTitle;
  final double creditUnits;
  final String? letterGrade;
  final double? gradePoint;
  final String publishedAt;
  const PublishedResultCacheData({
    required this.resultId,
    required this.courseCode,
    required this.courseTitle,
    required this.creditUnits,
    this.letterGrade,
    this.gradePoint,
    required this.publishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['result_id'] = Variable<String>(resultId);
    map['course_code'] = Variable<String>(courseCode);
    map['course_title'] = Variable<String>(courseTitle);
    map['credit_units'] = Variable<double>(creditUnits);
    if (!nullToAbsent || letterGrade != null) {
      map['letter_grade'] = Variable<String>(letterGrade);
    }
    if (!nullToAbsent || gradePoint != null) {
      map['grade_point'] = Variable<double>(gradePoint);
    }
    map['published_at'] = Variable<String>(publishedAt);
    return map;
  }

  PublishedResultCacheCompanion toCompanion(bool nullToAbsent) {
    return PublishedResultCacheCompanion(
      resultId: Value(resultId),
      courseCode: Value(courseCode),
      courseTitle: Value(courseTitle),
      creditUnits: Value(creditUnits),
      letterGrade: letterGrade == null && nullToAbsent
          ? const Value.absent()
          : Value(letterGrade),
      gradePoint: gradePoint == null && nullToAbsent
          ? const Value.absent()
          : Value(gradePoint),
      publishedAt: Value(publishedAt),
    );
  }

  factory PublishedResultCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PublishedResultCacheData(
      resultId: serializer.fromJson<String>(json['resultId']),
      courseCode: serializer.fromJson<String>(json['courseCode']),
      courseTitle: serializer.fromJson<String>(json['courseTitle']),
      creditUnits: serializer.fromJson<double>(json['creditUnits']),
      letterGrade: serializer.fromJson<String?>(json['letterGrade']),
      gradePoint: serializer.fromJson<double?>(json['gradePoint']),
      publishedAt: serializer.fromJson<String>(json['publishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'resultId': serializer.toJson<String>(resultId),
      'courseCode': serializer.toJson<String>(courseCode),
      'courseTitle': serializer.toJson<String>(courseTitle),
      'creditUnits': serializer.toJson<double>(creditUnits),
      'letterGrade': serializer.toJson<String?>(letterGrade),
      'gradePoint': serializer.toJson<double?>(gradePoint),
      'publishedAt': serializer.toJson<String>(publishedAt),
    };
  }

  PublishedResultCacheData copyWith({
    String? resultId,
    String? courseCode,
    String? courseTitle,
    double? creditUnits,
    Value<String?> letterGrade = const Value.absent(),
    Value<double?> gradePoint = const Value.absent(),
    String? publishedAt,
  }) => PublishedResultCacheData(
    resultId: resultId ?? this.resultId,
    courseCode: courseCode ?? this.courseCode,
    courseTitle: courseTitle ?? this.courseTitle,
    creditUnits: creditUnits ?? this.creditUnits,
    letterGrade: letterGrade.present ? letterGrade.value : this.letterGrade,
    gradePoint: gradePoint.present ? gradePoint.value : this.gradePoint,
    publishedAt: publishedAt ?? this.publishedAt,
  );
  PublishedResultCacheData copyWithCompanion(
    PublishedResultCacheCompanion data,
  ) {
    return PublishedResultCacheData(
      resultId: data.resultId.present ? data.resultId.value : this.resultId,
      courseCode: data.courseCode.present
          ? data.courseCode.value
          : this.courseCode,
      courseTitle: data.courseTitle.present
          ? data.courseTitle.value
          : this.courseTitle,
      creditUnits: data.creditUnits.present
          ? data.creditUnits.value
          : this.creditUnits,
      letterGrade: data.letterGrade.present
          ? data.letterGrade.value
          : this.letterGrade,
      gradePoint: data.gradePoint.present
          ? data.gradePoint.value
          : this.gradePoint,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PublishedResultCacheData(')
          ..write('resultId: $resultId, ')
          ..write('courseCode: $courseCode, ')
          ..write('courseTitle: $courseTitle, ')
          ..write('creditUnits: $creditUnits, ')
          ..write('letterGrade: $letterGrade, ')
          ..write('gradePoint: $gradePoint, ')
          ..write('publishedAt: $publishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    resultId,
    courseCode,
    courseTitle,
    creditUnits,
    letterGrade,
    gradePoint,
    publishedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PublishedResultCacheData &&
          other.resultId == this.resultId &&
          other.courseCode == this.courseCode &&
          other.courseTitle == this.courseTitle &&
          other.creditUnits == this.creditUnits &&
          other.letterGrade == this.letterGrade &&
          other.gradePoint == this.gradePoint &&
          other.publishedAt == this.publishedAt);
}

class PublishedResultCacheCompanion
    extends UpdateCompanion<PublishedResultCacheData> {
  final Value<String> resultId;
  final Value<String> courseCode;
  final Value<String> courseTitle;
  final Value<double> creditUnits;
  final Value<String?> letterGrade;
  final Value<double?> gradePoint;
  final Value<String> publishedAt;
  final Value<int> rowid;
  const PublishedResultCacheCompanion({
    this.resultId = const Value.absent(),
    this.courseCode = const Value.absent(),
    this.courseTitle = const Value.absent(),
    this.creditUnits = const Value.absent(),
    this.letterGrade = const Value.absent(),
    this.gradePoint = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PublishedResultCacheCompanion.insert({
    required String resultId,
    required String courseCode,
    required String courseTitle,
    required double creditUnits,
    this.letterGrade = const Value.absent(),
    this.gradePoint = const Value.absent(),
    required String publishedAt,
    this.rowid = const Value.absent(),
  }) : resultId = Value(resultId),
       courseCode = Value(courseCode),
       courseTitle = Value(courseTitle),
       creditUnits = Value(creditUnits),
       publishedAt = Value(publishedAt);
  static Insertable<PublishedResultCacheData> custom({
    Expression<String>? resultId,
    Expression<String>? courseCode,
    Expression<String>? courseTitle,
    Expression<double>? creditUnits,
    Expression<String>? letterGrade,
    Expression<double>? gradePoint,
    Expression<String>? publishedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (resultId != null) 'result_id': resultId,
      if (courseCode != null) 'course_code': courseCode,
      if (courseTitle != null) 'course_title': courseTitle,
      if (creditUnits != null) 'credit_units': creditUnits,
      if (letterGrade != null) 'letter_grade': letterGrade,
      if (gradePoint != null) 'grade_point': gradePoint,
      if (publishedAt != null) 'published_at': publishedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PublishedResultCacheCompanion copyWith({
    Value<String>? resultId,
    Value<String>? courseCode,
    Value<String>? courseTitle,
    Value<double>? creditUnits,
    Value<String?>? letterGrade,
    Value<double?>? gradePoint,
    Value<String>? publishedAt,
    Value<int>? rowid,
  }) {
    return PublishedResultCacheCompanion(
      resultId: resultId ?? this.resultId,
      courseCode: courseCode ?? this.courseCode,
      courseTitle: courseTitle ?? this.courseTitle,
      creditUnits: creditUnits ?? this.creditUnits,
      letterGrade: letterGrade ?? this.letterGrade,
      gradePoint: gradePoint ?? this.gradePoint,
      publishedAt: publishedAt ?? this.publishedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (resultId.present) {
      map['result_id'] = Variable<String>(resultId.value);
    }
    if (courseCode.present) {
      map['course_code'] = Variable<String>(courseCode.value);
    }
    if (courseTitle.present) {
      map['course_title'] = Variable<String>(courseTitle.value);
    }
    if (creditUnits.present) {
      map['credit_units'] = Variable<double>(creditUnits.value);
    }
    if (letterGrade.present) {
      map['letter_grade'] = Variable<String>(letterGrade.value);
    }
    if (gradePoint.present) {
      map['grade_point'] = Variable<double>(gradePoint.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<String>(publishedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PublishedResultCacheCompanion(')
          ..write('resultId: $resultId, ')
          ..write('courseCode: $courseCode, ')
          ..write('courseTitle: $courseTitle, ')
          ..write('creditUnits: $creditUnits, ')
          ..write('letterGrade: $letterGrade, ')
          ..write('gradePoint: $gradePoint, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTable extends SyncMetadata
    with TableInfo<$SyncMetadataTable, SyncMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<String> lastSyncedAt = GeneratedColumn<String>(
    'last_synced_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, lastSyncedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMetadataData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSyncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_synced_at'],
      )!,
    );
  }

  @override
  $SyncMetadataTable createAlias(String alias) {
    return $SyncMetadataTable(attachedDatabase, alias);
  }
}

class SyncMetadataData extends DataClass
    implements Insertable<SyncMetadataData> {
  final int id;
  final String lastSyncedAt;
  const SyncMetadataData({required this.id, required this.lastSyncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['last_synced_at'] = Variable<String>(lastSyncedAt);
    return map;
  }

  SyncMetadataCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataCompanion(
      id: Value(id),
      lastSyncedAt: Value(lastSyncedAt),
    );
  }

  factory SyncMetadataData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataData(
      id: serializer.fromJson<int>(json['id']),
      lastSyncedAt: serializer.fromJson<String>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastSyncedAt': serializer.toJson<String>(lastSyncedAt),
    };
  }

  SyncMetadataData copyWith({int? id, String? lastSyncedAt}) =>
      SyncMetadataData(
        id: id ?? this.id,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      );
  SyncMetadataData copyWithCompanion(SyncMetadataCompanion data) {
    return SyncMetadataData(
      id: data.id.present ? data.id.value : this.id,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataData(')
          ..write('id: $id, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataData &&
          other.id == this.id &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class SyncMetadataCompanion extends UpdateCompanion<SyncMetadataData> {
  final Value<int> id;
  final Value<String> lastSyncedAt;
  const SyncMetadataCompanion({
    this.id = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
  });
  SyncMetadataCompanion.insert({
    this.id = const Value.absent(),
    required String lastSyncedAt,
  }) : lastSyncedAt = Value(lastSyncedAt);
  static Insertable<SyncMetadataData> custom({
    Expression<int>? id,
    Expression<String>? lastSyncedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
    });
  }

  SyncMetadataCompanion copyWith({
    Value<int>? id,
    Value<String>? lastSyncedAt,
  }) {
    return SyncMetadataCompanion(
      id: id ?? this.id,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataCompanion(')
          ..write('id: $id, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$OfflineDatabase extends GeneratedDatabase {
  _$OfflineDatabase(QueryExecutor e) : super(e);
  $OfflineDatabaseManager get managers => $OfflineDatabaseManager(this);
  late final $PublishedResultCacheTable publishedResultCache =
      $PublishedResultCacheTable(this);
  late final $SyncMetadataTable syncMetadata = $SyncMetadataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    publishedResultCache,
    syncMetadata,
  ];
}

typedef $$PublishedResultCacheTableCreateCompanionBuilder =
    PublishedResultCacheCompanion Function({
      required String resultId,
      required String courseCode,
      required String courseTitle,
      required double creditUnits,
      Value<String?> letterGrade,
      Value<double?> gradePoint,
      required String publishedAt,
      Value<int> rowid,
    });
typedef $$PublishedResultCacheTableUpdateCompanionBuilder =
    PublishedResultCacheCompanion Function({
      Value<String> resultId,
      Value<String> courseCode,
      Value<String> courseTitle,
      Value<double> creditUnits,
      Value<String?> letterGrade,
      Value<double?> gradePoint,
      Value<String> publishedAt,
      Value<int> rowid,
    });

class $$PublishedResultCacheTableFilterComposer
    extends Composer<_$OfflineDatabase, $PublishedResultCacheTable> {
  $$PublishedResultCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get resultId => $composableBuilder(
    column: $table.resultId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseTitle => $composableBuilder(
    column: $table.courseTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get creditUnits => $composableBuilder(
    column: $table.creditUnits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get letterGrade => $composableBuilder(
    column: $table.letterGrade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gradePoint => $composableBuilder(
    column: $table.gradePoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PublishedResultCacheTableOrderingComposer
    extends Composer<_$OfflineDatabase, $PublishedResultCacheTable> {
  $$PublishedResultCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get resultId => $composableBuilder(
    column: $table.resultId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseTitle => $composableBuilder(
    column: $table.courseTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get creditUnits => $composableBuilder(
    column: $table.creditUnits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get letterGrade => $composableBuilder(
    column: $table.letterGrade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gradePoint => $composableBuilder(
    column: $table.gradePoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PublishedResultCacheTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $PublishedResultCacheTable> {
  $$PublishedResultCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get resultId =>
      $composableBuilder(column: $table.resultId, builder: (column) => column);

  GeneratedColumn<String> get courseCode => $composableBuilder(
    column: $table.courseCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get courseTitle => $composableBuilder(
    column: $table.courseTitle,
    builder: (column) => column,
  );

  GeneratedColumn<double> get creditUnits => $composableBuilder(
    column: $table.creditUnits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get letterGrade => $composableBuilder(
    column: $table.letterGrade,
    builder: (column) => column,
  );

  GeneratedColumn<double> get gradePoint => $composableBuilder(
    column: $table.gradePoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );
}

class $$PublishedResultCacheTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $PublishedResultCacheTable,
          PublishedResultCacheData,
          $$PublishedResultCacheTableFilterComposer,
          $$PublishedResultCacheTableOrderingComposer,
          $$PublishedResultCacheTableAnnotationComposer,
          $$PublishedResultCacheTableCreateCompanionBuilder,
          $$PublishedResultCacheTableUpdateCompanionBuilder,
          (
            PublishedResultCacheData,
            BaseReferences<
              _$OfflineDatabase,
              $PublishedResultCacheTable,
              PublishedResultCacheData
            >,
          ),
          PublishedResultCacheData,
          PrefetchHooks Function()
        > {
  $$PublishedResultCacheTableTableManager(
    _$OfflineDatabase db,
    $PublishedResultCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PublishedResultCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PublishedResultCacheTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PublishedResultCacheTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> resultId = const Value.absent(),
                Value<String> courseCode = const Value.absent(),
                Value<String> courseTitle = const Value.absent(),
                Value<double> creditUnits = const Value.absent(),
                Value<String?> letterGrade = const Value.absent(),
                Value<double?> gradePoint = const Value.absent(),
                Value<String> publishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PublishedResultCacheCompanion(
                resultId: resultId,
                courseCode: courseCode,
                courseTitle: courseTitle,
                creditUnits: creditUnits,
                letterGrade: letterGrade,
                gradePoint: gradePoint,
                publishedAt: publishedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String resultId,
                required String courseCode,
                required String courseTitle,
                required double creditUnits,
                Value<String?> letterGrade = const Value.absent(),
                Value<double?> gradePoint = const Value.absent(),
                required String publishedAt,
                Value<int> rowid = const Value.absent(),
              }) => PublishedResultCacheCompanion.insert(
                resultId: resultId,
                courseCode: courseCode,
                courseTitle: courseTitle,
                creditUnits: creditUnits,
                letterGrade: letterGrade,
                gradePoint: gradePoint,
                publishedAt: publishedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PublishedResultCacheTable,
                    PublishedResultCacheData
                  >(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $PublishedResultCacheTable,
                    PublishedResultCacheData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PublishedResultCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $PublishedResultCacheTable,
      PublishedResultCacheData,
      $$PublishedResultCacheTableFilterComposer,
      $$PublishedResultCacheTableOrderingComposer,
      $$PublishedResultCacheTableAnnotationComposer,
      $$PublishedResultCacheTableCreateCompanionBuilder,
      $$PublishedResultCacheTableUpdateCompanionBuilder,
      (
        PublishedResultCacheData,
        BaseReferences<
          _$OfflineDatabase,
          $PublishedResultCacheTable,
          PublishedResultCacheData
        >,
      ),
      PublishedResultCacheData,
      PrefetchHooks Function()
    >;
typedef $$SyncMetadataTableCreateCompanionBuilder =
    SyncMetadataCompanion Function({
      Value<int> id,
      required String lastSyncedAt,
    });
typedef $$SyncMetadataTableUpdateCompanionBuilder =
    SyncMetadataCompanion Function({Value<int> id, Value<String> lastSyncedAt});

class $$SyncMetadataTableFilterComposer
    extends Composer<_$OfflineDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableFilterComposer({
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

  ColumnFilters<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMetadataTableOrderingComposer
    extends Composer<_$OfflineDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableOrderingComposer({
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

  ColumnOrderings<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMetadataTableAnnotationComposer
    extends Composer<_$OfflineDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$SyncMetadataTableTableManager
    extends
        RootTableManager<
          _$OfflineDatabase,
          $SyncMetadataTable,
          SyncMetadataData,
          $$SyncMetadataTableFilterComposer,
          $$SyncMetadataTableOrderingComposer,
          $$SyncMetadataTableAnnotationComposer,
          $$SyncMetadataTableCreateCompanionBuilder,
          $$SyncMetadataTableUpdateCompanionBuilder,
          (
            SyncMetadataData,
            BaseReferences<
              _$OfflineDatabase,
              $SyncMetadataTable,
              SyncMetadataData
            >,
          ),
          SyncMetadataData,
          PrefetchHooks Function()
        > {
  $$SyncMetadataTableTableManager(
    _$OfflineDatabase db,
    $SyncMetadataTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> lastSyncedAt = const Value.absent(),
          }) => SyncMetadataCompanion(id: id, lastSyncedAt: lastSyncedAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String lastSyncedAt,
              }) => SyncMetadataCompanion.insert(
                id: id,
                lastSyncedAt: lastSyncedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMetadataTable, SyncMetadataData>(table),
                  BaseReferences<
                    _$OfflineDatabase,
                    $SyncMetadataTable,
                    SyncMetadataData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncMetadataTableProcessedTableManager =
    ProcessedTableManager<
      _$OfflineDatabase,
      $SyncMetadataTable,
      SyncMetadataData,
      $$SyncMetadataTableFilterComposer,
      $$SyncMetadataTableOrderingComposer,
      $$SyncMetadataTableAnnotationComposer,
      $$SyncMetadataTableCreateCompanionBuilder,
      $$SyncMetadataTableUpdateCompanionBuilder,
      (
        SyncMetadataData,
        BaseReferences<_$OfflineDatabase, $SyncMetadataTable, SyncMetadataData>,
      ),
      SyncMetadataData,
      PrefetchHooks Function()
    >;

class $OfflineDatabaseManager {
  final _$OfflineDatabase _db;
  $OfflineDatabaseManager(this._db);
  $$PublishedResultCacheTableTableManager get publishedResultCache =>
      $$PublishedResultCacheTableTableManager(_db, _db.publishedResultCache);
  $$SyncMetadataTableTableManager get syncMetadata =>
      $$SyncMetadataTableTableManager(_db, _db.syncMetadata);
}

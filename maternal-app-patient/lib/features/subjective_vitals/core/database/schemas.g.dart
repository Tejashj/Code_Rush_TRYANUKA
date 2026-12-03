// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schemas_native.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetKinestheticRecordCollection on Isar {
  IsarCollection<KinestheticRecord> get kinestheticRecords => this.collection();
}

const KinestheticRecordSchema = CollectionSchema(
  name: r'KinestheticRecord',
  id: -2818137439749951358,
  properties: {
    r'fetalKickCount': PropertySchema(
      id: 0,
      name: r'fetalKickCount',
      type: IsarType.long,
    ),
    r'hiccupRhythm': PropertySchema(
      id: 1,
      name: r'hiccupRhythm',
      type: IsarType.bool,
    ),
    r'lighteningIndicator': PropertySchema(
      id: 2,
      name: r'lighteningIndicator',
      type: IsarType.bool,
    ),
    r'movementQuality': PropertySchema(
      id: 3,
      name: r'movementQuality',
      type: IsarType.byte,
      enumMap: _KinestheticRecordmovementQualityEnumValueMap,
    ),
    r'syncStatus': PropertySchema(
      id: 4,
      name: r'syncStatus',
      type: IsarType.byte,
      enumMap: _KinestheticRecordsyncStatusEnumValueMap,
    ),
    r'timestamp': PropertySchema(
      id: 5,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _kinestheticRecordEstimateSize,
  serialize: _kinestheticRecordSerialize,
  deserialize: _kinestheticRecordDeserialize,
  deserializeProp: _kinestheticRecordDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _kinestheticRecordGetId,
  getLinks: _kinestheticRecordGetLinks,
  attach: _kinestheticRecordAttach,
  version: '3.1.0+1',
);

int _kinestheticRecordEstimateSize(
  KinestheticRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _kinestheticRecordSerialize(
  KinestheticRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.fetalKickCount);
  writer.writeBool(offsets[1], object.hiccupRhythm);
  writer.writeBool(offsets[2], object.lighteningIndicator);
  writer.writeByte(offsets[3], object.movementQuality.index);
  writer.writeByte(offsets[4], object.syncStatus.index);
  writer.writeDateTime(offsets[5], object.timestamp);
}

KinestheticRecord _kinestheticRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = KinestheticRecord();
  object.fetalKickCount = reader.readLong(offsets[0]);
  object.hiccupRhythm = reader.readBool(offsets[1]);
  object.id = id;
  object.lighteningIndicator = reader.readBool(offsets[2]);
  object.movementQuality = _KinestheticRecordmovementQualityValueEnumMap[
          reader.readByteOrNull(offsets[3])] ??
      MovementQuality.sharpJabs;
  object.syncStatus = _KinestheticRecordsyncStatusValueEnumMap[
          reader.readByteOrNull(offsets[4])] ??
      SyncStatus.pending;
  object.timestamp = reader.readDateTime(offsets[5]);
  return object;
}

P _kinestheticRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (_KinestheticRecordmovementQualityValueEnumMap[
              reader.readByteOrNull(offset)] ??
          MovementQuality.sharpJabs) as P;
    case 4:
      return (_KinestheticRecordsyncStatusValueEnumMap[
              reader.readByteOrNull(offset)] ??
          SyncStatus.pending) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _KinestheticRecordmovementQualityEnumValueMap = {
  'sharpJabs': 0,
  'subtleSwishes': 1,
};
const _KinestheticRecordmovementQualityValueEnumMap = {
  0: MovementQuality.sharpJabs,
  1: MovementQuality.subtleSwishes,
};
const _KinestheticRecordsyncStatusEnumValueMap = {
  'pending': 0,
  'synced': 1,
  'error': 2,
};
const _KinestheticRecordsyncStatusValueEnumMap = {
  0: SyncStatus.pending,
  1: SyncStatus.synced,
  2: SyncStatus.error,
};

Id _kinestheticRecordGetId(KinestheticRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _kinestheticRecordGetLinks(
    KinestheticRecord object) {
  return [];
}

void _kinestheticRecordAttach(
    IsarCollection<dynamic> col, Id id, KinestheticRecord object) {
  object.id = id;
}

extension KinestheticRecordQueryWhereSort
    on QueryBuilder<KinestheticRecord, KinestheticRecord, QWhere> {
  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension KinestheticRecordQueryWhere
    on QueryBuilder<KinestheticRecord, KinestheticRecord, QWhereClause> {
  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension KinestheticRecordQueryFilter
    on QueryBuilder<KinestheticRecord, KinestheticRecord, QFilterCondition> {
  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      fetalKickCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fetalKickCount',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      fetalKickCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fetalKickCount',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      fetalKickCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fetalKickCount',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      fetalKickCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fetalKickCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      hiccupRhythmEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hiccupRhythm',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      lighteningIndicatorEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lighteningIndicator',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      movementQualityEqualTo(MovementQuality value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'movementQuality',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      movementQualityGreaterThan(
    MovementQuality value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'movementQuality',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      movementQualityLessThan(
    MovementQuality value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'movementQuality',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      movementQualityBetween(
    MovementQuality lower,
    MovementQuality upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'movementQuality',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      syncStatusEqualTo(SyncStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      syncStatusGreaterThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      syncStatusLessThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      syncStatusBetween(
    SyncStatus lower,
    SyncStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'syncStatus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterFilterCondition>
      timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension KinestheticRecordQueryObject
    on QueryBuilder<KinestheticRecord, KinestheticRecord, QFilterCondition> {}

extension KinestheticRecordQueryLinks
    on QueryBuilder<KinestheticRecord, KinestheticRecord, QFilterCondition> {}

extension KinestheticRecordQuerySortBy
    on QueryBuilder<KinestheticRecord, KinestheticRecord, QSortBy> {
  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByFetalKickCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fetalKickCount', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByFetalKickCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fetalKickCount', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByHiccupRhythm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hiccupRhythm', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByHiccupRhythmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hiccupRhythm', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByLighteningIndicator() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lighteningIndicator', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByLighteningIndicatorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lighteningIndicator', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByMovementQuality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'movementQuality', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByMovementQualityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'movementQuality', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension KinestheticRecordQuerySortThenBy
    on QueryBuilder<KinestheticRecord, KinestheticRecord, QSortThenBy> {
  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByFetalKickCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fetalKickCount', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByFetalKickCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fetalKickCount', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByHiccupRhythm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hiccupRhythm', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByHiccupRhythmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hiccupRhythm', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByLighteningIndicator() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lighteningIndicator', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByLighteningIndicatorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lighteningIndicator', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByMovementQuality() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'movementQuality', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByMovementQualityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'movementQuality', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension KinestheticRecordQueryWhereDistinct
    on QueryBuilder<KinestheticRecord, KinestheticRecord, QDistinct> {
  QueryBuilder<KinestheticRecord, KinestheticRecord, QDistinct>
      distinctByFetalKickCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fetalKickCount');
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QDistinct>
      distinctByHiccupRhythm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hiccupRhythm');
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QDistinct>
      distinctByLighteningIndicator() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lighteningIndicator');
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QDistinct>
      distinctByMovementQuality() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'movementQuality');
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QDistinct>
      distinctBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncStatus');
    });
  }

  QueryBuilder<KinestheticRecord, KinestheticRecord, QDistinct>
      distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension KinestheticRecordQueryProperty
    on QueryBuilder<KinestheticRecord, KinestheticRecord, QQueryProperty> {
  QueryBuilder<KinestheticRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<KinestheticRecord, int, QQueryOperations>
      fetalKickCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fetalKickCount');
    });
  }

  QueryBuilder<KinestheticRecord, bool, QQueryOperations>
      hiccupRhythmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hiccupRhythm');
    });
  }

  QueryBuilder<KinestheticRecord, bool, QQueryOperations>
      lighteningIndicatorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lighteningIndicator');
    });
  }

  QueryBuilder<KinestheticRecord, MovementQuality, QQueryOperations>
      movementQualityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'movementQuality');
    });
  }

  QueryBuilder<KinestheticRecord, SyncStatus, QQueryOperations>
      syncStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncStatus');
    });
  }

  QueryBuilder<KinestheticRecord, DateTime, QQueryOperations>
      timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetSensoryRecordCollection on Isar {
  IsarCollection<SensoryRecord> get sensoryRecords => this.collection();
}

const SensoryRecordSchema = CollectionSchema(
  name: r'SensoryRecord',
  id: -652105672897586298,
  properties: {
    r'airHungerScore': PropertySchema(
      id: 0,
      name: r'airHungerScore',
      type: IsarType.long,
    ),
    r'headacheLocation': PropertySchema(
      id: 1,
      name: r'headacheLocation',
      type: IsarType.byte,
      enumMap: _SensoryRecordheadacheLocationEnumValueMap,
    ),
    r'syncStatus': PropertySchema(
      id: 2,
      name: r'syncStatus',
      type: IsarType.byte,
      enumMap: _SensoryRecordsyncStatusEnumValueMap,
    ),
    r'timestamp': PropertySchema(
      id: 3,
      name: r'timestamp',
      type: IsarType.dateTime,
    ),
    r'visualField': PropertySchema(
      id: 4,
      name: r'visualField',
      type: IsarType.stringList,
    )
  },
  estimateSize: _sensoryRecordEstimateSize,
  serialize: _sensoryRecordSerialize,
  deserialize: _sensoryRecordDeserialize,
  deserializeProp: _sensoryRecordDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _sensoryRecordGetId,
  getLinks: _sensoryRecordGetLinks,
  attach: _sensoryRecordAttach,
  version: '3.1.0+1',
);

int _sensoryRecordEstimateSize(
  SensoryRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.visualField.length * 3;
  {
    for (var i = 0; i < object.visualField.length; i++) {
      final value = object.visualField[i];
      bytesCount += value.length * 3;
    }
  }
  return bytesCount;
}

void _sensoryRecordSerialize(
  SensoryRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.airHungerScore);
  writer.writeByte(offsets[1], object.headacheLocation.index);
  writer.writeByte(offsets[2], object.syncStatus.index);
  writer.writeDateTime(offsets[3], object.timestamp);
  writer.writeStringList(offsets[4], object.visualField);
}

SensoryRecord _sensoryRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SensoryRecord();
  object.airHungerScore = reader.readLong(offsets[0]);
  object.headacheLocation = _SensoryRecordheadacheLocationValueEnumMap[
          reader.readByteOrNull(offsets[1])] ??
      HeadacheLocation.forehead;
  object.id = id;
  object.syncStatus =
      _SensoryRecordsyncStatusValueEnumMap[reader.readByteOrNull(offsets[2])] ??
          SyncStatus.pending;
  object.timestamp = reader.readDateTime(offsets[3]);
  object.visualField = reader.readStringList(offsets[4]) ?? [];
  return object;
}

P _sensoryRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (_SensoryRecordheadacheLocationValueEnumMap[
              reader.readByteOrNull(offset)] ??
          HeadacheLocation.forehead) as P;
    case 2:
      return (_SensoryRecordsyncStatusValueEnumMap[
              reader.readByteOrNull(offset)] ??
          SyncStatus.pending) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readStringList(offset) ?? []) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _SensoryRecordheadacheLocationEnumValueMap = {
  'forehead': 0,
  'baseOfNeck': 1,
  'none': 2,
};
const _SensoryRecordheadacheLocationValueEnumMap = {
  0: HeadacheLocation.forehead,
  1: HeadacheLocation.baseOfNeck,
  2: HeadacheLocation.none,
};
const _SensoryRecordsyncStatusEnumValueMap = {
  'pending': 0,
  'synced': 1,
  'error': 2,
};
const _SensoryRecordsyncStatusValueEnumMap = {
  0: SyncStatus.pending,
  1: SyncStatus.synced,
  2: SyncStatus.error,
};

Id _sensoryRecordGetId(SensoryRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _sensoryRecordGetLinks(SensoryRecord object) {
  return [];
}

void _sensoryRecordAttach(
    IsarCollection<dynamic> col, Id id, SensoryRecord object) {
  object.id = id;
}

extension SensoryRecordQueryWhereSort
    on QueryBuilder<SensoryRecord, SensoryRecord, QWhere> {
  QueryBuilder<SensoryRecord, SensoryRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension SensoryRecordQueryWhere
    on QueryBuilder<SensoryRecord, SensoryRecord, QWhereClause> {
  QueryBuilder<SensoryRecord, SensoryRecord, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterWhereClause> idNotEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension SensoryRecordQueryFilter
    on QueryBuilder<SensoryRecord, SensoryRecord, QFilterCondition> {
  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      airHungerScoreEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'airHungerScore',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      airHungerScoreGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'airHungerScore',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      airHungerScoreLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'airHungerScore',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      airHungerScoreBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'airHungerScore',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      headacheLocationEqualTo(HeadacheLocation value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'headacheLocation',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      headacheLocationGreaterThan(
    HeadacheLocation value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'headacheLocation',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      headacheLocationLessThan(
    HeadacheLocation value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'headacheLocation',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      headacheLocationBetween(
    HeadacheLocation lower,
    HeadacheLocation upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'headacheLocation',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      syncStatusEqualTo(SyncStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      syncStatusGreaterThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      syncStatusLessThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      syncStatusBetween(
    SyncStatus lower,
    SyncStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'syncStatus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'visualField',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'visualField',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'visualField',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'visualField',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'visualField',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'visualField',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'visualField',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'visualField',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'visualField',
        value: '',
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'visualField',
        value: '',
      ));
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'visualField',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'visualField',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'visualField',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'visualField',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'visualField',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterFilterCondition>
      visualFieldLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'visualField',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }
}

extension SensoryRecordQueryObject
    on QueryBuilder<SensoryRecord, SensoryRecord, QFilterCondition> {}

extension SensoryRecordQueryLinks
    on QueryBuilder<SensoryRecord, SensoryRecord, QFilterCondition> {}

extension SensoryRecordQuerySortBy
    on QueryBuilder<SensoryRecord, SensoryRecord, QSortBy> {
  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      sortByAirHungerScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airHungerScore', Sort.asc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      sortByAirHungerScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airHungerScore', Sort.desc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      sortByHeadacheLocation() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'headacheLocation', Sort.asc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      sortByHeadacheLocationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'headacheLocation', Sort.desc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy> sortBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      sortBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy> sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension SensoryRecordQuerySortThenBy
    on QueryBuilder<SensoryRecord, SensoryRecord, QSortThenBy> {
  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      thenByAirHungerScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airHungerScore', Sort.asc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      thenByAirHungerScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'airHungerScore', Sort.desc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      thenByHeadacheLocation() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'headacheLocation', Sort.asc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      thenByHeadacheLocationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'headacheLocation', Sort.desc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy> thenBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      thenBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy> thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension SensoryRecordQueryWhereDistinct
    on QueryBuilder<SensoryRecord, SensoryRecord, QDistinct> {
  QueryBuilder<SensoryRecord, SensoryRecord, QDistinct>
      distinctByAirHungerScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'airHungerScore');
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QDistinct>
      distinctByHeadacheLocation() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'headacheLocation');
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QDistinct> distinctBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncStatus');
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QDistinct> distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }

  QueryBuilder<SensoryRecord, SensoryRecord, QDistinct>
      distinctByVisualField() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'visualField');
    });
  }
}

extension SensoryRecordQueryProperty
    on QueryBuilder<SensoryRecord, SensoryRecord, QQueryProperty> {
  QueryBuilder<SensoryRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SensoryRecord, int, QQueryOperations> airHungerScoreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'airHungerScore');
    });
  }

  QueryBuilder<SensoryRecord, HeadacheLocation, QQueryOperations>
      headacheLocationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'headacheLocation');
    });
  }

  QueryBuilder<SensoryRecord, SyncStatus, QQueryOperations>
      syncStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncStatus');
    });
  }

  QueryBuilder<SensoryRecord, DateTime, QQueryOperations> timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }

  QueryBuilder<SensoryRecord, List<String>, QQueryOperations>
      visualFieldProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'visualField');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetExcretoryRecordCollection on Isar {
  IsarCollection<ExcretoryRecord> get excretoryRecords => this.collection();
}

const ExcretoryRecordSchema = CollectionSchema(
  name: r'ExcretoryRecord',
  id: 3440422528797353483,
  properties: {
    r'fluidTactile': PropertySchema(
      id: 0,
      name: r'fluidTactile',
      type: IsarType.byte,
      enumMap: _ExcretoryRecordfluidTactileEnumValueMap,
    ),
    r'hydrationHue': PropertySchema(
      id: 1,
      name: r'hydrationHue',
      type: IsarType.long,
    ),
    r'syncStatus': PropertySchema(
      id: 2,
      name: r'syncStatus',
      type: IsarType.byte,
      enumMap: _ExcretoryRecordsyncStatusEnumValueMap,
    ),
    r'timestamp': PropertySchema(
      id: 3,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _excretoryRecordEstimateSize,
  serialize: _excretoryRecordSerialize,
  deserialize: _excretoryRecordDeserialize,
  deserializeProp: _excretoryRecordDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _excretoryRecordGetId,
  getLinks: _excretoryRecordGetLinks,
  attach: _excretoryRecordAttach,
  version: '3.1.0+1',
);

int _excretoryRecordEstimateSize(
  ExcretoryRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _excretoryRecordSerialize(
  ExcretoryRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeByte(offsets[0], object.fluidTactile.index);
  writer.writeLong(offsets[1], object.hydrationHue);
  writer.writeByte(offsets[2], object.syncStatus.index);
  writer.writeDateTime(offsets[3], object.timestamp);
}

ExcretoryRecord _excretoryRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ExcretoryRecord();
  object.fluidTactile = _ExcretoryRecordfluidTactileValueEnumMap[
          reader.readByteOrNull(offsets[0])] ??
      FluidTactile.stickyMucosal;
  object.hydrationHue = reader.readLong(offsets[1]);
  object.id = id;
  object.syncStatus = _ExcretoryRecordsyncStatusValueEnumMap[
          reader.readByteOrNull(offsets[2])] ??
      SyncStatus.pending;
  object.timestamp = reader.readDateTime(offsets[3]);
  return object;
}

P _excretoryRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (_ExcretoryRecordfluidTactileValueEnumMap[
              reader.readByteOrNull(offset)] ??
          FluidTactile.stickyMucosal) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (_ExcretoryRecordsyncStatusValueEnumMap[
              reader.readByteOrNull(offset)] ??
          SyncStatus.pending) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _ExcretoryRecordfluidTactileEnumValueMap = {
  'stickyMucosal': 0,
  'thinWatery': 1,
};
const _ExcretoryRecordfluidTactileValueEnumMap = {
  0: FluidTactile.stickyMucosal,
  1: FluidTactile.thinWatery,
};
const _ExcretoryRecordsyncStatusEnumValueMap = {
  'pending': 0,
  'synced': 1,
  'error': 2,
};
const _ExcretoryRecordsyncStatusValueEnumMap = {
  0: SyncStatus.pending,
  1: SyncStatus.synced,
  2: SyncStatus.error,
};

Id _excretoryRecordGetId(ExcretoryRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _excretoryRecordGetLinks(ExcretoryRecord object) {
  return [];
}

void _excretoryRecordAttach(
    IsarCollection<dynamic> col, Id id, ExcretoryRecord object) {
  object.id = id;
}

extension ExcretoryRecordQueryWhereSort
    on QueryBuilder<ExcretoryRecord, ExcretoryRecord, QWhere> {
  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ExcretoryRecordQueryWhere
    on QueryBuilder<ExcretoryRecord, ExcretoryRecord, QWhereClause> {
  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ExcretoryRecordQueryFilter
    on QueryBuilder<ExcretoryRecord, ExcretoryRecord, QFilterCondition> {
  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      fluidTactileEqualTo(FluidTactile value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'fluidTactile',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      fluidTactileGreaterThan(
    FluidTactile value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'fluidTactile',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      fluidTactileLessThan(
    FluidTactile value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'fluidTactile',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      fluidTactileBetween(
    FluidTactile lower,
    FluidTactile upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'fluidTactile',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      hydrationHueEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hydrationHue',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      hydrationHueGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'hydrationHue',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      hydrationHueLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'hydrationHue',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      hydrationHueBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'hydrationHue',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      syncStatusEqualTo(SyncStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      syncStatusGreaterThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      syncStatusLessThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      syncStatusBetween(
    SyncStatus lower,
    SyncStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'syncStatus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterFilterCondition>
      timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ExcretoryRecordQueryObject
    on QueryBuilder<ExcretoryRecord, ExcretoryRecord, QFilterCondition> {}

extension ExcretoryRecordQueryLinks
    on QueryBuilder<ExcretoryRecord, ExcretoryRecord, QFilterCondition> {}

extension ExcretoryRecordQuerySortBy
    on QueryBuilder<ExcretoryRecord, ExcretoryRecord, QSortBy> {
  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      sortByFluidTactile() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fluidTactile', Sort.asc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      sortByFluidTactileDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fluidTactile', Sort.desc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      sortByHydrationHue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hydrationHue', Sort.asc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      sortByHydrationHueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hydrationHue', Sort.desc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      sortBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      sortBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension ExcretoryRecordQuerySortThenBy
    on QueryBuilder<ExcretoryRecord, ExcretoryRecord, QSortThenBy> {
  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      thenByFluidTactile() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fluidTactile', Sort.asc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      thenByFluidTactileDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fluidTactile', Sort.desc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      thenByHydrationHue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hydrationHue', Sort.asc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      thenByHydrationHueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hydrationHue', Sort.desc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      thenBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      thenBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension ExcretoryRecordQueryWhereDistinct
    on QueryBuilder<ExcretoryRecord, ExcretoryRecord, QDistinct> {
  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QDistinct>
      distinctByFluidTactile() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fluidTactile');
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QDistinct>
      distinctByHydrationHue() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hydrationHue');
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QDistinct>
      distinctBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncStatus');
    });
  }

  QueryBuilder<ExcretoryRecord, ExcretoryRecord, QDistinct>
      distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension ExcretoryRecordQueryProperty
    on QueryBuilder<ExcretoryRecord, ExcretoryRecord, QQueryProperty> {
  QueryBuilder<ExcretoryRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ExcretoryRecord, FluidTactile, QQueryOperations>
      fluidTactileProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fluidTactile');
    });
  }

  QueryBuilder<ExcretoryRecord, int, QQueryOperations> hydrationHueProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hydrationHue');
    });
  }

  QueryBuilder<ExcretoryRecord, SyncStatus, QQueryOperations>
      syncStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncStatus');
    });
  }

  QueryBuilder<ExcretoryRecord, DateTime, QQueryOperations>
      timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPainProfileRecordCollection on Isar {
  IsarCollection<PainProfileRecord> get painProfileRecords => this.collection();
}

const PainProfileRecordSchema = CollectionSchema(
  name: r'PainProfileRecord',
  id: -1155168785883890055,
  properties: {
    r'contractionDurationMs': PropertySchema(
      id: 0,
      name: r'contractionDurationMs',
      type: IsarType.long,
    ),
    r'contractionFrequencyMs': PropertySchema(
      id: 1,
      name: r'contractionFrequencyMs',
      type: IsarType.long,
    ),
    r'painCategory': PropertySchema(
      id: 2,
      name: r'painCategory',
      type: IsarType.byte,
      enumMap: _PainProfileRecordpainCategoryEnumValueMap,
    ),
    r'syncStatus': PropertySchema(
      id: 3,
      name: r'syncStatus',
      type: IsarType.byte,
      enumMap: _PainProfileRecordsyncStatusEnumValueMap,
    ),
    r'timestamp': PropertySchema(
      id: 4,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _painProfileRecordEstimateSize,
  serialize: _painProfileRecordSerialize,
  deserialize: _painProfileRecordDeserialize,
  deserializeProp: _painProfileRecordDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _painProfileRecordGetId,
  getLinks: _painProfileRecordGetLinks,
  attach: _painProfileRecordAttach,
  version: '3.1.0+1',
);

int _painProfileRecordEstimateSize(
  PainProfileRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _painProfileRecordSerialize(
  PainProfileRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.contractionDurationMs);
  writer.writeLong(offsets[1], object.contractionFrequencyMs);
  writer.writeByte(offsets[2], object.painCategory.index);
  writer.writeByte(offsets[3], object.syncStatus.index);
  writer.writeDateTime(offsets[4], object.timestamp);
}

PainProfileRecord _painProfileRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PainProfileRecord();
  object.contractionDurationMs = reader.readLong(offsets[0]);
  object.contractionFrequencyMs = reader.readLong(offsets[1]);
  object.id = id;
  object.painCategory = _PainProfileRecordpainCategoryValueEnumMap[
          reader.readByteOrNull(offsets[2])] ??
      PainCategory.zappingLightning;
  object.syncStatus = _PainProfileRecordsyncStatusValueEnumMap[
          reader.readByteOrNull(offsets[3])] ??
      SyncStatus.pending;
  object.timestamp = reader.readDateTime(offsets[4]);
  return object;
}

P _painProfileRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (_PainProfileRecordpainCategoryValueEnumMap[
              reader.readByteOrNull(offset)] ??
          PainCategory.zappingLightning) as P;
    case 3:
      return (_PainProfileRecordsyncStatusValueEnumMap[
              reader.readByteOrNull(offset)] ??
          SyncStatus.pending) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _PainProfileRecordpainCategoryEnumValueMap = {
  'zappingLightning': 0,
  'bandLikeSqueezing': 1,
  'none': 2,
};
const _PainProfileRecordpainCategoryValueEnumMap = {
  0: PainCategory.zappingLightning,
  1: PainCategory.bandLikeSqueezing,
  2: PainCategory.none,
};
const _PainProfileRecordsyncStatusEnumValueMap = {
  'pending': 0,
  'synced': 1,
  'error': 2,
};
const _PainProfileRecordsyncStatusValueEnumMap = {
  0: SyncStatus.pending,
  1: SyncStatus.synced,
  2: SyncStatus.error,
};

Id _painProfileRecordGetId(PainProfileRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _painProfileRecordGetLinks(
    PainProfileRecord object) {
  return [];
}

void _painProfileRecordAttach(
    IsarCollection<dynamic> col, Id id, PainProfileRecord object) {
  object.id = id;
}

extension PainProfileRecordQueryWhereSort
    on QueryBuilder<PainProfileRecord, PainProfileRecord, QWhere> {
  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PainProfileRecordQueryWhere
    on QueryBuilder<PainProfileRecord, PainProfileRecord, QWhereClause> {
  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension PainProfileRecordQueryFilter
    on QueryBuilder<PainProfileRecord, PainProfileRecord, QFilterCondition> {
  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      contractionDurationMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contractionDurationMs',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      contractionDurationMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contractionDurationMs',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      contractionDurationMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contractionDurationMs',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      contractionDurationMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contractionDurationMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      contractionFrequencyMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'contractionFrequencyMs',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      contractionFrequencyMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'contractionFrequencyMs',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      contractionFrequencyMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'contractionFrequencyMs',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      contractionFrequencyMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'contractionFrequencyMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      painCategoryEqualTo(PainCategory value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'painCategory',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      painCategoryGreaterThan(
    PainCategory value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'painCategory',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      painCategoryLessThan(
    PainCategory value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'painCategory',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      painCategoryBetween(
    PainCategory lower,
    PainCategory upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'painCategory',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      syncStatusEqualTo(SyncStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      syncStatusGreaterThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      syncStatusLessThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      syncStatusBetween(
    SyncStatus lower,
    SyncStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'syncStatus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterFilterCondition>
      timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension PainProfileRecordQueryObject
    on QueryBuilder<PainProfileRecord, PainProfileRecord, QFilterCondition> {}

extension PainProfileRecordQueryLinks
    on QueryBuilder<PainProfileRecord, PainProfileRecord, QFilterCondition> {}

extension PainProfileRecordQuerySortBy
    on QueryBuilder<PainProfileRecord, PainProfileRecord, QSortBy> {
  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortByContractionDurationMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractionDurationMs', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortByContractionDurationMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractionDurationMs', Sort.desc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortByContractionFrequencyMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractionFrequencyMs', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortByContractionFrequencyMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractionFrequencyMs', Sort.desc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortByPainCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'painCategory', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortByPainCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'painCategory', Sort.desc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension PainProfileRecordQuerySortThenBy
    on QueryBuilder<PainProfileRecord, PainProfileRecord, QSortThenBy> {
  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenByContractionDurationMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractionDurationMs', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenByContractionDurationMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractionDurationMs', Sort.desc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenByContractionFrequencyMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractionFrequencyMs', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenByContractionFrequencyMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'contractionFrequencyMs', Sort.desc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenByPainCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'painCategory', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenByPainCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'painCategory', Sort.desc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension PainProfileRecordQueryWhereDistinct
    on QueryBuilder<PainProfileRecord, PainProfileRecord, QDistinct> {
  QueryBuilder<PainProfileRecord, PainProfileRecord, QDistinct>
      distinctByContractionDurationMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contractionDurationMs');
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QDistinct>
      distinctByContractionFrequencyMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contractionFrequencyMs');
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QDistinct>
      distinctByPainCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'painCategory');
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QDistinct>
      distinctBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncStatus');
    });
  }

  QueryBuilder<PainProfileRecord, PainProfileRecord, QDistinct>
      distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension PainProfileRecordQueryProperty
    on QueryBuilder<PainProfileRecord, PainProfileRecord, QQueryProperty> {
  QueryBuilder<PainProfileRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PainProfileRecord, int, QQueryOperations>
      contractionDurationMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contractionDurationMs');
    });
  }

  QueryBuilder<PainProfileRecord, int, QQueryOperations>
      contractionFrequencyMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contractionFrequencyMs');
    });
  }

  QueryBuilder<PainProfileRecord, PainCategory, QQueryOperations>
      painCategoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'painCategory');
    });
  }

  QueryBuilder<PainProfileRecord, SyncStatus, QQueryOperations>
      syncStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncStatus');
    });
  }

  QueryBuilder<PainProfileRecord, DateTime, QQueryOperations>
      timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetIntuitionRecordCollection on Isar {
  IsarCollection<IntuitionRecord> get intuitionRecords => this.collection();
}

const IntuitionRecordSchema = CollectionSchema(
  name: r'IntuitionRecord',
  id: 5511207369045198017,
  properties: {
    r'nestingSurgeScore': PropertySchema(
      id: 0,
      name: r'nestingSurgeScore',
      type: IsarType.long,
    ),
    r'senseOfWrongnessScore': PropertySchema(
      id: 1,
      name: r'senseOfWrongnessScore',
      type: IsarType.long,
    ),
    r'syncStatus': PropertySchema(
      id: 2,
      name: r'syncStatus',
      type: IsarType.byte,
      enumMap: _IntuitionRecordsyncStatusEnumValueMap,
    ),
    r'timestamp': PropertySchema(
      id: 3,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _intuitionRecordEstimateSize,
  serialize: _intuitionRecordSerialize,
  deserialize: _intuitionRecordDeserialize,
  deserializeProp: _intuitionRecordDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _intuitionRecordGetId,
  getLinks: _intuitionRecordGetLinks,
  attach: _intuitionRecordAttach,
  version: '3.1.0+1',
);

int _intuitionRecordEstimateSize(
  IntuitionRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _intuitionRecordSerialize(
  IntuitionRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.nestingSurgeScore);
  writer.writeLong(offsets[1], object.senseOfWrongnessScore);
  writer.writeByte(offsets[2], object.syncStatus.index);
  writer.writeDateTime(offsets[3], object.timestamp);
}

IntuitionRecord _intuitionRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = IntuitionRecord();
  object.id = id;
  object.nestingSurgeScore = reader.readLong(offsets[0]);
  object.senseOfWrongnessScore = reader.readLong(offsets[1]);
  object.syncStatus = _IntuitionRecordsyncStatusValueEnumMap[
          reader.readByteOrNull(offsets[2])] ??
      SyncStatus.pending;
  object.timestamp = reader.readDateTime(offsets[3]);
  return object;
}

P _intuitionRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (_IntuitionRecordsyncStatusValueEnumMap[
              reader.readByteOrNull(offset)] ??
          SyncStatus.pending) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _IntuitionRecordsyncStatusEnumValueMap = {
  'pending': 0,
  'synced': 1,
  'error': 2,
};
const _IntuitionRecordsyncStatusValueEnumMap = {
  0: SyncStatus.pending,
  1: SyncStatus.synced,
  2: SyncStatus.error,
};

Id _intuitionRecordGetId(IntuitionRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _intuitionRecordGetLinks(IntuitionRecord object) {
  return [];
}

void _intuitionRecordAttach(
    IsarCollection<dynamic> col, Id id, IntuitionRecord object) {
  object.id = id;
}

extension IntuitionRecordQueryWhereSort
    on QueryBuilder<IntuitionRecord, IntuitionRecord, QWhere> {
  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension IntuitionRecordQueryWhere
    on QueryBuilder<IntuitionRecord, IntuitionRecord, QWhereClause> {
  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension IntuitionRecordQueryFilter
    on QueryBuilder<IntuitionRecord, IntuitionRecord, QFilterCondition> {
  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      nestingSurgeScoreEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nestingSurgeScore',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      nestingSurgeScoreGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'nestingSurgeScore',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      nestingSurgeScoreLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'nestingSurgeScore',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      nestingSurgeScoreBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'nestingSurgeScore',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      senseOfWrongnessScoreEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'senseOfWrongnessScore',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      senseOfWrongnessScoreGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'senseOfWrongnessScore',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      senseOfWrongnessScoreLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'senseOfWrongnessScore',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      senseOfWrongnessScoreBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'senseOfWrongnessScore',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      syncStatusEqualTo(SyncStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      syncStatusGreaterThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      syncStatusLessThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      syncStatusBetween(
    SyncStatus lower,
    SyncStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'syncStatus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterFilterCondition>
      timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension IntuitionRecordQueryObject
    on QueryBuilder<IntuitionRecord, IntuitionRecord, QFilterCondition> {}

extension IntuitionRecordQueryLinks
    on QueryBuilder<IntuitionRecord, IntuitionRecord, QFilterCondition> {}

extension IntuitionRecordQuerySortBy
    on QueryBuilder<IntuitionRecord, IntuitionRecord, QSortBy> {
  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      sortByNestingSurgeScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nestingSurgeScore', Sort.asc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      sortByNestingSurgeScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nestingSurgeScore', Sort.desc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      sortBySenseOfWrongnessScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senseOfWrongnessScore', Sort.asc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      sortBySenseOfWrongnessScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senseOfWrongnessScore', Sort.desc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      sortBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      sortBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension IntuitionRecordQuerySortThenBy
    on QueryBuilder<IntuitionRecord, IntuitionRecord, QSortThenBy> {
  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      thenByNestingSurgeScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nestingSurgeScore', Sort.asc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      thenByNestingSurgeScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'nestingSurgeScore', Sort.desc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      thenBySenseOfWrongnessScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senseOfWrongnessScore', Sort.asc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      thenBySenseOfWrongnessScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senseOfWrongnessScore', Sort.desc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      thenBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      thenBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension IntuitionRecordQueryWhereDistinct
    on QueryBuilder<IntuitionRecord, IntuitionRecord, QDistinct> {
  QueryBuilder<IntuitionRecord, IntuitionRecord, QDistinct>
      distinctByNestingSurgeScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nestingSurgeScore');
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QDistinct>
      distinctBySenseOfWrongnessScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'senseOfWrongnessScore');
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QDistinct>
      distinctBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncStatus');
    });
  }

  QueryBuilder<IntuitionRecord, IntuitionRecord, QDistinct>
      distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension IntuitionRecordQueryProperty
    on QueryBuilder<IntuitionRecord, IntuitionRecord, QQueryProperty> {
  QueryBuilder<IntuitionRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<IntuitionRecord, int, QQueryOperations>
      nestingSurgeScoreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nestingSurgeScore');
    });
  }

  QueryBuilder<IntuitionRecord, int, QQueryOperations>
      senseOfWrongnessScoreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'senseOfWrongnessScore');
    });
  }

  QueryBuilder<IntuitionRecord, SyncStatus, QQueryOperations>
      syncStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncStatus');
    });
  }

  QueryBuilder<IntuitionRecord, DateTime, QQueryOperations>
      timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetVisionBPRecordCollection on Isar {
  IsarCollection<VisionBPRecord> get visionBPRecords => this.collection();
}

const VisionBPRecordSchema = CollectionSchema(
  name: r'VisionBPRecord',
  id: 1175216328684957599,
  properties: {
    r'blurSeverity': PropertySchema(
      id: 0,
      name: r'blurSeverity',
      type: IsarType.double,
    ),
    r'estimatedRisk': PropertySchema(
      id: 1,
      name: r'estimatedRisk',
      type: IsarType.byte,
      enumMap: _VisionBPRecordestimatedRiskEnumValueMap,
    ),
    r'hasScotoma': PropertySchema(
      id: 2,
      name: r'hasScotoma',
      type: IsarType.bool,
    ),
    r'syncStatus': PropertySchema(
      id: 3,
      name: r'syncStatus',
      type: IsarType.byte,
      enumMap: _VisionBPRecordsyncStatusEnumValueMap,
    ),
    r'timestamp': PropertySchema(
      id: 4,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _visionBPRecordEstimateSize,
  serialize: _visionBPRecordSerialize,
  deserialize: _visionBPRecordDeserialize,
  deserializeProp: _visionBPRecordDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _visionBPRecordGetId,
  getLinks: _visionBPRecordGetLinks,
  attach: _visionBPRecordAttach,
  version: '3.1.0+1',
);

int _visionBPRecordEstimateSize(
  VisionBPRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _visionBPRecordSerialize(
  VisionBPRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.blurSeverity);
  writer.writeByte(offsets[1], object.estimatedRisk.index);
  writer.writeBool(offsets[2], object.hasScotoma);
  writer.writeByte(offsets[3], object.syncStatus.index);
  writer.writeDateTime(offsets[4], object.timestamp);
}

VisionBPRecord _visionBPRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = VisionBPRecord();
  object.blurSeverity = reader.readDouble(offsets[0]);
  object.estimatedRisk = _VisionBPRecordestimatedRiskValueEnumMap[
          reader.readByteOrNull(offsets[1])] ??
      BPRiskCategory.normal;
  object.hasScotoma = reader.readBool(offsets[2]);
  object.id = id;
  object.syncStatus = _VisionBPRecordsyncStatusValueEnumMap[
          reader.readByteOrNull(offsets[3])] ??
      SyncStatus.pending;
  object.timestamp = reader.readDateTime(offsets[4]);
  return object;
}

P _visionBPRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDouble(offset)) as P;
    case 1:
      return (_VisionBPRecordestimatedRiskValueEnumMap[
              reader.readByteOrNull(offset)] ??
          BPRiskCategory.normal) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (_VisionBPRecordsyncStatusValueEnumMap[
              reader.readByteOrNull(offset)] ??
          SyncStatus.pending) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _VisionBPRecordestimatedRiskEnumValueMap = {
  'normal': 0,
  'elevated': 1,
  'critical': 2,
};
const _VisionBPRecordestimatedRiskValueEnumMap = {
  0: BPRiskCategory.normal,
  1: BPRiskCategory.elevated,
  2: BPRiskCategory.critical,
};
const _VisionBPRecordsyncStatusEnumValueMap = {
  'pending': 0,
  'synced': 1,
  'error': 2,
};
const _VisionBPRecordsyncStatusValueEnumMap = {
  0: SyncStatus.pending,
  1: SyncStatus.synced,
  2: SyncStatus.error,
};

Id _visionBPRecordGetId(VisionBPRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _visionBPRecordGetLinks(VisionBPRecord object) {
  return [];
}

void _visionBPRecordAttach(
    IsarCollection<dynamic> col, Id id, VisionBPRecord object) {
  object.id = id;
}

extension VisionBPRecordQueryWhereSort
    on QueryBuilder<VisionBPRecord, VisionBPRecord, QWhere> {
  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension VisionBPRecordQueryWhere
    on QueryBuilder<VisionBPRecord, VisionBPRecord, QWhereClause> {
  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterWhereClause> idNotEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension VisionBPRecordQueryFilter
    on QueryBuilder<VisionBPRecord, VisionBPRecord, QFilterCondition> {
  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      blurSeverityEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'blurSeverity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      blurSeverityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'blurSeverity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      blurSeverityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'blurSeverity',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      blurSeverityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'blurSeverity',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      estimatedRiskEqualTo(BPRiskCategory value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estimatedRisk',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      estimatedRiskGreaterThan(
    BPRiskCategory value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estimatedRisk',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      estimatedRiskLessThan(
    BPRiskCategory value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estimatedRisk',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      estimatedRiskBetween(
    BPRiskCategory lower,
    BPRiskCategory upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'estimatedRisk',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      hasScotomaEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hasScotoma',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      syncStatusEqualTo(SyncStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      syncStatusGreaterThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      syncStatusLessThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      syncStatusBetween(
    SyncStatus lower,
    SyncStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'syncStatus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterFilterCondition>
      timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension VisionBPRecordQueryObject
    on QueryBuilder<VisionBPRecord, VisionBPRecord, QFilterCondition> {}

extension VisionBPRecordQueryLinks
    on QueryBuilder<VisionBPRecord, VisionBPRecord, QFilterCondition> {}

extension VisionBPRecordQuerySortBy
    on QueryBuilder<VisionBPRecord, VisionBPRecord, QSortBy> {
  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      sortByBlurSeverity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurSeverity', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      sortByBlurSeverityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurSeverity', Sort.desc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      sortByEstimatedRisk() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedRisk', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      sortByEstimatedRiskDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedRisk', Sort.desc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      sortByHasScotoma() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasScotoma', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      sortByHasScotomaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasScotoma', Sort.desc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      sortBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      sortBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy> sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension VisionBPRecordQuerySortThenBy
    on QueryBuilder<VisionBPRecord, VisionBPRecord, QSortThenBy> {
  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      thenByBlurSeverity() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurSeverity', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      thenByBlurSeverityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blurSeverity', Sort.desc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      thenByEstimatedRisk() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedRisk', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      thenByEstimatedRiskDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedRisk', Sort.desc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      thenByHasScotoma() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasScotoma', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      thenByHasScotomaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hasScotoma', Sort.desc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      thenBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      thenBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy> thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension VisionBPRecordQueryWhereDistinct
    on QueryBuilder<VisionBPRecord, VisionBPRecord, QDistinct> {
  QueryBuilder<VisionBPRecord, VisionBPRecord, QDistinct>
      distinctByBlurSeverity() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'blurSeverity');
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QDistinct>
      distinctByEstimatedRisk() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'estimatedRisk');
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QDistinct>
      distinctByHasScotoma() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hasScotoma');
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QDistinct>
      distinctBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncStatus');
    });
  }

  QueryBuilder<VisionBPRecord, VisionBPRecord, QDistinct>
      distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension VisionBPRecordQueryProperty
    on QueryBuilder<VisionBPRecord, VisionBPRecord, QQueryProperty> {
  QueryBuilder<VisionBPRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<VisionBPRecord, double, QQueryOperations>
      blurSeverityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'blurSeverity');
    });
  }

  QueryBuilder<VisionBPRecord, BPRiskCategory, QQueryOperations>
      estimatedRiskProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'estimatedRisk');
    });
  }

  QueryBuilder<VisionBPRecord, bool, QQueryOperations> hasScotomaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hasScotoma');
    });
  }

  QueryBuilder<VisionBPRecord, SyncStatus, QQueryOperations>
      syncStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncStatus');
    });
  }

  QueryBuilder<VisionBPRecord, DateTime, QQueryOperations> timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetEdemaRecordCollection on Isar {
  IsarCollection<EdemaRecord> get edemaRecords => this.collection();
}

const EdemaRecordSchema = CollectionSchema(
  name: r'EdemaRecord',
  id: -2895910007652619043,
  properties: {
    r'pittingDepth': PropertySchema(
      id: 0,
      name: r'pittingDepth',
      type: IsarType.byte,
      enumMap: _EdemaRecordpittingDepthEnumValueMap,
    ),
    r'syncStatus': PropertySchema(
      id: 1,
      name: r'syncStatus',
      type: IsarType.byte,
      enumMap: _EdemaRecordsyncStatusEnumValueMap,
    ),
    r'timestamp': PropertySchema(
      id: 2,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _edemaRecordEstimateSize,
  serialize: _edemaRecordSerialize,
  deserialize: _edemaRecordDeserialize,
  deserializeProp: _edemaRecordDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _edemaRecordGetId,
  getLinks: _edemaRecordGetLinks,
  attach: _edemaRecordAttach,
  version: '3.1.0+1',
);

int _edemaRecordEstimateSize(
  EdemaRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _edemaRecordSerialize(
  EdemaRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeByte(offsets[0], object.pittingDepth.index);
  writer.writeByte(offsets[1], object.syncStatus.index);
  writer.writeDateTime(offsets[2], object.timestamp);
}

EdemaRecord _edemaRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = EdemaRecord();
  object.id = id;
  object.pittingDepth =
      _EdemaRecordpittingDepthValueEnumMap[reader.readByteOrNull(offsets[0])] ??
          PittingDepth.none;
  object.syncStatus =
      _EdemaRecordsyncStatusValueEnumMap[reader.readByteOrNull(offsets[1])] ??
          SyncStatus.pending;
  object.timestamp = reader.readDateTime(offsets[2]);
  return object;
}

P _edemaRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (_EdemaRecordpittingDepthValueEnumMap[
              reader.readByteOrNull(offset)] ??
          PittingDepth.none) as P;
    case 1:
      return (_EdemaRecordsyncStatusValueEnumMap[
              reader.readByteOrNull(offset)] ??
          SyncStatus.pending) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _EdemaRecordpittingDepthEnumValueMap = {
  'none': 0,
  'mild2mm': 1,
  'moderate4mm': 2,
  'severe8mm': 3,
};
const _EdemaRecordpittingDepthValueEnumMap = {
  0: PittingDepth.none,
  1: PittingDepth.mild2mm,
  2: PittingDepth.moderate4mm,
  3: PittingDepth.severe8mm,
};
const _EdemaRecordsyncStatusEnumValueMap = {
  'pending': 0,
  'synced': 1,
  'error': 2,
};
const _EdemaRecordsyncStatusValueEnumMap = {
  0: SyncStatus.pending,
  1: SyncStatus.synced,
  2: SyncStatus.error,
};

Id _edemaRecordGetId(EdemaRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _edemaRecordGetLinks(EdemaRecord object) {
  return [];
}

void _edemaRecordAttach(
    IsarCollection<dynamic> col, Id id, EdemaRecord object) {
  object.id = id;
}

extension EdemaRecordQueryWhereSort
    on QueryBuilder<EdemaRecord, EdemaRecord, QWhere> {
  QueryBuilder<EdemaRecord, EdemaRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension EdemaRecordQueryWhere
    on QueryBuilder<EdemaRecord, EdemaRecord, QWhereClause> {
  QueryBuilder<EdemaRecord, EdemaRecord, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterWhereClause> idNotEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension EdemaRecordQueryFilter
    on QueryBuilder<EdemaRecord, EdemaRecord, QFilterCondition> {
  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      pittingDepthEqualTo(PittingDepth value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'pittingDepth',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      pittingDepthGreaterThan(
    PittingDepth value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'pittingDepth',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      pittingDepthLessThan(
    PittingDepth value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'pittingDepth',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      pittingDepthBetween(
    PittingDepth lower,
    PittingDepth upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'pittingDepth',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      syncStatusEqualTo(SyncStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      syncStatusGreaterThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      syncStatusLessThan(
    SyncStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'syncStatus',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      syncStatusBetween(
    SyncStatus lower,
    SyncStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'syncStatus',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      timestampGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      timestampLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterFilterCondition>
      timestampBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestamp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension EdemaRecordQueryObject
    on QueryBuilder<EdemaRecord, EdemaRecord, QFilterCondition> {}

extension EdemaRecordQueryLinks
    on QueryBuilder<EdemaRecord, EdemaRecord, QFilterCondition> {}

extension EdemaRecordQuerySortBy
    on QueryBuilder<EdemaRecord, EdemaRecord, QSortBy> {
  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> sortByPittingDepth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pittingDepth', Sort.asc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy>
      sortByPittingDepthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pittingDepth', Sort.desc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> sortBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> sortBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension EdemaRecordQuerySortThenBy
    on QueryBuilder<EdemaRecord, EdemaRecord, QSortThenBy> {
  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> thenByPittingDepth() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pittingDepth', Sort.asc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy>
      thenByPittingDepthDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pittingDepth', Sort.desc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> thenBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.asc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> thenBySyncStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncStatus', Sort.desc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QAfterSortBy> thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension EdemaRecordQueryWhereDistinct
    on QueryBuilder<EdemaRecord, EdemaRecord, QDistinct> {
  QueryBuilder<EdemaRecord, EdemaRecord, QDistinct> distinctByPittingDepth() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pittingDepth');
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QDistinct> distinctBySyncStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncStatus');
    });
  }

  QueryBuilder<EdemaRecord, EdemaRecord, QDistinct> distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension EdemaRecordQueryProperty
    on QueryBuilder<EdemaRecord, EdemaRecord, QQueryProperty> {
  QueryBuilder<EdemaRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<EdemaRecord, PittingDepth, QQueryOperations>
      pittingDepthProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pittingDepth');
    });
  }

  QueryBuilder<EdemaRecord, SyncStatus, QQueryOperations> syncStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncStatus');
    });
  }

  QueryBuilder<EdemaRecord, DateTime, QQueryOperations> timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

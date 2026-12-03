// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'biometric_data_native.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetBiometricDataCollection on Isar {
  IsarCollection<BiometricData> get biometricDatas => this.collection();
}

const BiometricDataSchema = CollectionSchema(
  name: r'BiometricData',
  id: 4244318184081098256,
  properties: {
    r'heartRate': PropertySchema(
      id: 0,
      name: r'heartRate',
      type: IsarType.long,
    ),
    r'hrv': PropertySchema(
      id: 1,
      name: r'hrv',
      type: IsarType.double,
    ),
    r'spo2': PropertySchema(
      id: 2,
      name: r'spo2',
      type: IsarType.long,
    ),
    r'timestamp': PropertySchema(
      id: 3,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _biometricDataEstimateSize,
  serialize: _biometricDataSerialize,
  deserialize: _biometricDataDeserialize,
  deserializeProp: _biometricDataDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _biometricDataGetId,
  getLinks: _biometricDataGetLinks,
  attach: _biometricDataAttach,
  version: '3.1.0+1',
);

int _biometricDataEstimateSize(
  BiometricData object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _biometricDataSerialize(
  BiometricData object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.heartRate);
  writer.writeDouble(offsets[1], object.hrv);
  writer.writeLong(offsets[2], object.spo2);
  writer.writeDateTime(offsets[3], object.timestamp);
}

BiometricData _biometricDataDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = BiometricData();
  object.heartRate = reader.readLong(offsets[0]);
  object.hrv = reader.readDouble(offsets[1]);
  object.id = id;
  object.spo2 = reader.readLong(offsets[2]);
  object.timestamp = reader.readDateTime(offsets[3]);
  return object;
}

P _biometricDataDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _biometricDataGetId(BiometricData object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _biometricDataGetLinks(BiometricData object) {
  return [];
}

void _biometricDataAttach(
    IsarCollection<dynamic> col, Id id, BiometricData object) {
  object.id = id;
}

extension BiometricDataQueryWhereSort
    on QueryBuilder<BiometricData, BiometricData, QWhere> {
  QueryBuilder<BiometricData, BiometricData, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension BiometricDataQueryWhere
    on QueryBuilder<BiometricData, BiometricData, QWhereClause> {
  QueryBuilder<BiometricData, BiometricData, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<BiometricData, BiometricData, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterWhereClause> idBetween(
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

extension BiometricDataQueryFilter
    on QueryBuilder<BiometricData, BiometricData, QFilterCondition> {
  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
      heartRateEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'heartRate',
        value: value,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
      heartRateGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'heartRate',
        value: value,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
      heartRateLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'heartRate',
        value: value,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
      heartRateBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'heartRate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition> hrvEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hrv',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
      hrvGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'hrv',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition> hrvLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'hrv',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition> hrvBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'hrv',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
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

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition> idBetween(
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

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition> spo2EqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'spo2',
        value: value,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
      spo2GreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'spo2',
        value: value,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
      spo2LessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'spo2',
        value: value,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition> spo2Between(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'spo2',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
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

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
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

  QueryBuilder<BiometricData, BiometricData, QAfterFilterCondition>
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

extension BiometricDataQueryObject
    on QueryBuilder<BiometricData, BiometricData, QFilterCondition> {}

extension BiometricDataQueryLinks
    on QueryBuilder<BiometricData, BiometricData, QFilterCondition> {}

extension BiometricDataQuerySortBy
    on QueryBuilder<BiometricData, BiometricData, QSortBy> {
  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> sortByHeartRate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heartRate', Sort.asc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy>
      sortByHeartRateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heartRate', Sort.desc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> sortByHrv() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hrv', Sort.asc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> sortByHrvDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hrv', Sort.desc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> sortBySpo2() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spo2', Sort.asc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> sortBySpo2Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spo2', Sort.desc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension BiometricDataQuerySortThenBy
    on QueryBuilder<BiometricData, BiometricData, QSortThenBy> {
  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> thenByHeartRate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heartRate', Sort.asc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy>
      thenByHeartRateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'heartRate', Sort.desc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> thenByHrv() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hrv', Sort.asc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> thenByHrvDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hrv', Sort.desc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> thenBySpo2() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spo2', Sort.asc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> thenBySpo2Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spo2', Sort.desc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy> thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<BiometricData, BiometricData, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension BiometricDataQueryWhereDistinct
    on QueryBuilder<BiometricData, BiometricData, QDistinct> {
  QueryBuilder<BiometricData, BiometricData, QDistinct> distinctByHeartRate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'heartRate');
    });
  }

  QueryBuilder<BiometricData, BiometricData, QDistinct> distinctByHrv() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hrv');
    });
  }

  QueryBuilder<BiometricData, BiometricData, QDistinct> distinctBySpo2() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'spo2');
    });
  }

  QueryBuilder<BiometricData, BiometricData, QDistinct> distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension BiometricDataQueryProperty
    on QueryBuilder<BiometricData, BiometricData, QQueryProperty> {
  QueryBuilder<BiometricData, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<BiometricData, int, QQueryOperations> heartRateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'heartRate');
    });
  }

  QueryBuilder<BiometricData, double, QQueryOperations> hrvProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hrv');
    });
  }

  QueryBuilder<BiometricData, int, QQueryOperations> spo2Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'spo2');
    });
  }

  QueryBuilder<BiometricData, DateTime, QQueryOperations> timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

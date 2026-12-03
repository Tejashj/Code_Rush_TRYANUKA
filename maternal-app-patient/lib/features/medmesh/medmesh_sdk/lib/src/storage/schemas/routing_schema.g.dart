// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routing_schema.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetRoutingSchemaCollection on Isar {
  IsarCollection<RoutingSchema> get routingSchemas => this.collection();
}

const RoutingSchemaSchema = CollectionSchema(
  name: r'RoutingSchema',
  id: 703766678373855,
  properties: {
    r'deliveryPredictability': PropertySchema(
      id: 0,
      name: r'deliveryPredictability',
      type: IsarType.double,
    ),
    r'destinationDeviceId': PropertySchema(
      id: 1,
      name: r'destinationDeviceId',
      type: IsarType.string,
    ),
    r'encounterCount': PropertySchema(
      id: 2,
      name: r'encounterCount',
      type: IsarType.long,
    ),
    r'lastUpdated': PropertySchema(
      id: 3,
      name: r'lastUpdated',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _routingSchemaEstimateSize,
  serialize: _routingSchemaSerialize,
  deserialize: _routingSchemaDeserialize,
  deserializeProp: _routingSchemaDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'destinationDeviceId': IndexSchema(
      id: 561380037812383,
      name: r'destinationDeviceId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'destinationDeviceId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _routingSchemaGetId,
  getLinks: _routingSchemaGetLinks,
  attach: _routingSchemaAttach,
  version: '3.1.0+1',
);

int _routingSchemaEstimateSize(
  RoutingSchema object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.destinationDeviceId.length * 3;
  return bytesCount;
}

void _routingSchemaSerialize(
  RoutingSchema object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.deliveryPredictability);
  writer.writeString(offsets[1], object.destinationDeviceId);
  writer.writeLong(offsets[2], object.encounterCount);
  writer.writeDateTime(offsets[3], object.lastUpdated);
}

RoutingSchema _routingSchemaDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RoutingSchema();
  object.deliveryPredictability = reader.readDouble(offsets[0]);
  object.destinationDeviceId = reader.readString(offsets[1]);
  object.encounterCount = reader.readLong(offsets[2]);
  object.isarId = id;
  object.lastUpdated = reader.readDateTime(offsets[3]);
  return object;
}

P _routingSchemaDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDouble(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _routingSchemaGetId(RoutingSchema object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _routingSchemaGetLinks(RoutingSchema object) {
  return [];
}

void _routingSchemaAttach(
    IsarCollection<dynamic> col, Id id, RoutingSchema object) {
  object.isarId = id;
}

extension RoutingSchemaByIndex on IsarCollection<RoutingSchema> {
  Future<RoutingSchema?> getByDestinationDeviceId(String destinationDeviceId) {
    return getByIndex(r'destinationDeviceId', [destinationDeviceId]);
  }

  RoutingSchema? getByDestinationDeviceIdSync(String destinationDeviceId) {
    return getByIndexSync(r'destinationDeviceId', [destinationDeviceId]);
  }

  Future<bool> deleteByDestinationDeviceId(String destinationDeviceId) {
    return deleteByIndex(r'destinationDeviceId', [destinationDeviceId]);
  }

  bool deleteByDestinationDeviceIdSync(String destinationDeviceId) {
    return deleteByIndexSync(r'destinationDeviceId', [destinationDeviceId]);
  }

  Future<List<RoutingSchema?>> getAllByDestinationDeviceId(
      List<String> destinationDeviceIdValues) {
    final values = destinationDeviceIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'destinationDeviceId', values);
  }

  List<RoutingSchema?> getAllByDestinationDeviceIdSync(
      List<String> destinationDeviceIdValues) {
    final values = destinationDeviceIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'destinationDeviceId', values);
  }

  Future<int> deleteAllByDestinationDeviceId(
      List<String> destinationDeviceIdValues) {
    final values = destinationDeviceIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'destinationDeviceId', values);
  }

  int deleteAllByDestinationDeviceIdSync(
      List<String> destinationDeviceIdValues) {
    final values = destinationDeviceIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'destinationDeviceId', values);
  }

  Future<Id> putByDestinationDeviceId(RoutingSchema object) {
    return putByIndex(r'destinationDeviceId', object);
  }

  Id putByDestinationDeviceIdSync(RoutingSchema object,
      {bool saveLinks = true}) {
    return putByIndexSync(r'destinationDeviceId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByDestinationDeviceId(List<RoutingSchema> objects) {
    return putAllByIndex(r'destinationDeviceId', objects);
  }

  List<Id> putAllByDestinationDeviceIdSync(List<RoutingSchema> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'destinationDeviceId', objects,
        saveLinks: saveLinks);
  }
}

extension RoutingSchemaQueryWhereSort
    on QueryBuilder<RoutingSchema, RoutingSchema, QWhere> {
  QueryBuilder<RoutingSchema, RoutingSchema, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension RoutingSchemaQueryWhere
    on QueryBuilder<RoutingSchema, RoutingSchema, QWhereClause> {
  QueryBuilder<RoutingSchema, RoutingSchema, QAfterWhereClause> isarIdEqualTo(
      Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: isarId,
        upper: isarId,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterWhereClause>
      isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterWhereClause>
      isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterWhereClause> isarIdLessThan(
      Id isarId,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterWhereClause> isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerIsarId,
        includeLower: includeLower,
        upper: upperIsarId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterWhereClause>
      destinationDeviceIdEqualTo(String destinationDeviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'destinationDeviceId',
        value: [destinationDeviceId],
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterWhereClause>
      destinationDeviceIdNotEqualTo(String destinationDeviceId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'destinationDeviceId',
              lower: [],
              upper: [destinationDeviceId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'destinationDeviceId',
              lower: [destinationDeviceId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'destinationDeviceId',
              lower: [destinationDeviceId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'destinationDeviceId',
              lower: [],
              upper: [destinationDeviceId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension RoutingSchemaQueryFilter
    on QueryBuilder<RoutingSchema, RoutingSchema, QFilterCondition> {
  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      deliveryPredictabilityEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deliveryPredictability',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      deliveryPredictabilityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deliveryPredictability',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      deliveryPredictabilityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deliveryPredictability',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      deliveryPredictabilityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deliveryPredictability',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'destinationDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'destinationDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'destinationDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'destinationDeviceId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'destinationDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'destinationDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'destinationDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'destinationDeviceId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'destinationDeviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      destinationDeviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'destinationDeviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      encounterCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'encounterCount',
        value: value,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      encounterCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'encounterCount',
        value: value,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      encounterCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'encounterCount',
        value: value,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      encounterCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'encounterCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      isarIdGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      isarIdLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'isarId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      lastUpdatedEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastUpdated',
        value: value,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      lastUpdatedGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastUpdated',
        value: value,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      lastUpdatedLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastUpdated',
        value: value,
      ));
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterFilterCondition>
      lastUpdatedBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastUpdated',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension RoutingSchemaQueryObject
    on QueryBuilder<RoutingSchema, RoutingSchema, QFilterCondition> {}

extension RoutingSchemaQueryLinks
    on QueryBuilder<RoutingSchema, RoutingSchema, QFilterCondition> {}

extension RoutingSchemaQuerySortBy
    on QueryBuilder<RoutingSchema, RoutingSchema, QSortBy> {
  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      sortByDeliveryPredictability() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryPredictability', Sort.asc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      sortByDeliveryPredictabilityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryPredictability', Sort.desc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      sortByDestinationDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationDeviceId', Sort.asc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      sortByDestinationDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationDeviceId', Sort.desc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      sortByEncounterCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounterCount', Sort.asc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      sortByEncounterCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounterCount', Sort.desc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy> sortByLastUpdated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUpdated', Sort.asc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      sortByLastUpdatedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUpdated', Sort.desc);
    });
  }
}

extension RoutingSchemaQuerySortThenBy
    on QueryBuilder<RoutingSchema, RoutingSchema, QSortThenBy> {
  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      thenByDeliveryPredictability() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryPredictability', Sort.asc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      thenByDeliveryPredictabilityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deliveryPredictability', Sort.desc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      thenByDestinationDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationDeviceId', Sort.asc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      thenByDestinationDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationDeviceId', Sort.desc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      thenByEncounterCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounterCount', Sort.asc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      thenByEncounterCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounterCount', Sort.desc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy> thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy> thenByLastUpdated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUpdated', Sort.asc);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QAfterSortBy>
      thenByLastUpdatedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastUpdated', Sort.desc);
    });
  }
}

extension RoutingSchemaQueryWhereDistinct
    on QueryBuilder<RoutingSchema, RoutingSchema, QDistinct> {
  QueryBuilder<RoutingSchema, RoutingSchema, QDistinct>
      distinctByDeliveryPredictability() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deliveryPredictability');
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QDistinct>
      distinctByDestinationDeviceId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'destinationDeviceId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QDistinct>
      distinctByEncounterCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'encounterCount');
    });
  }

  QueryBuilder<RoutingSchema, RoutingSchema, QDistinct>
      distinctByLastUpdated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastUpdated');
    });
  }
}

extension RoutingSchemaQueryProperty
    on QueryBuilder<RoutingSchema, RoutingSchema, QQueryProperty> {
  QueryBuilder<RoutingSchema, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<RoutingSchema, double, QQueryOperations>
      deliveryPredictabilityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deliveryPredictability');
    });
  }

  QueryBuilder<RoutingSchema, String, QQueryOperations>
      destinationDeviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'destinationDeviceId');
    });
  }

  QueryBuilder<RoutingSchema, int, QQueryOperations> encounterCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'encounterCount');
    });
  }

  QueryBuilder<RoutingSchema, DateTime, QQueryOperations>
      lastUpdatedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastUpdated');
    });
  }
}

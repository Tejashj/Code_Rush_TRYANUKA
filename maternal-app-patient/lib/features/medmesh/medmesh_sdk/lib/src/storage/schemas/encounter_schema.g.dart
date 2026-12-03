// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'encounter_schema.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetEncounterSchemaCollection on Isar {
  IsarCollection<EncounterSchema> get encounterSchemas => this.collection();
}

const EncounterSchemaSchema = CollectionSchema(
  name: r'EncounterSchema',
  id: 774788826967161,
  properties: {
    r'encounteredAt': PropertySchema(
      id: 0,
      name: r'encounteredAt',
      type: IsarType.dateTime,
    ),
    r'messagesExchanged': PropertySchema(
      id: 1,
      name: r'messagesExchanged',
      type: IsarType.long,
    ),
    r'peerDeviceId': PropertySchema(
      id: 2,
      name: r'peerDeviceId',
      type: IsarType.string,
    ),
    r'rssi': PropertySchema(
      id: 3,
      name: r'rssi',
      type: IsarType.long,
    ),
    r'sessionDurationSeconds': PropertySchema(
      id: 4,
      name: r'sessionDurationSeconds',
      type: IsarType.long,
    )
  },
  estimateSize: _encounterSchemaEstimateSize,
  serialize: _encounterSchemaSerialize,
  deserialize: _encounterSchemaDeserialize,
  deserializeProp: _encounterSchemaDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'peerDeviceId': IndexSchema(
      id: -622685626025165,
      name: r'peerDeviceId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'peerDeviceId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'encounteredAt': IndexSchema(
      id: -440314369793275,
      name: r'encounteredAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'encounteredAt',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _encounterSchemaGetId,
  getLinks: _encounterSchemaGetLinks,
  attach: _encounterSchemaAttach,
  version: '3.1.0+1',
);

int _encounterSchemaEstimateSize(
  EncounterSchema object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.peerDeviceId.length * 3;
  return bytesCount;
}

void _encounterSchemaSerialize(
  EncounterSchema object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.encounteredAt);
  writer.writeLong(offsets[1], object.messagesExchanged);
  writer.writeString(offsets[2], object.peerDeviceId);
  writer.writeLong(offsets[3], object.rssi);
  writer.writeLong(offsets[4], object.sessionDurationSeconds);
}

EncounterSchema _encounterSchemaDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = EncounterSchema();
  object.encounteredAt = reader.readDateTime(offsets[0]);
  object.isarId = id;
  object.messagesExchanged = reader.readLong(offsets[1]);
  object.peerDeviceId = reader.readString(offsets[2]);
  object.rssi = reader.readLong(offsets[3]);
  object.sessionDurationSeconds = reader.readLong(offsets[4]);
  return object;
}

P _encounterSchemaDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _encounterSchemaGetId(EncounterSchema object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _encounterSchemaGetLinks(EncounterSchema object) {
  return [];
}

void _encounterSchemaAttach(
    IsarCollection<dynamic> col, Id id, EncounterSchema object) {
  object.isarId = id;
}

extension EncounterSchemaQueryWhereSort
    on QueryBuilder<EncounterSchema, EncounterSchema, QWhere> {
  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhere>
      anyEncounteredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'encounteredAt'),
      );
    });
  }
}

extension EncounterSchemaQueryWhere
    on QueryBuilder<EncounterSchema, EncounterSchema, QWhereClause> {
  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: isarId,
        upper: isarId,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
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

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      isarIdBetween(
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

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      peerDeviceIdEqualTo(String peerDeviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'peerDeviceId',
        value: [peerDeviceId],
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      peerDeviceIdNotEqualTo(String peerDeviceId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'peerDeviceId',
              lower: [],
              upper: [peerDeviceId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'peerDeviceId',
              lower: [peerDeviceId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'peerDeviceId',
              lower: [peerDeviceId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'peerDeviceId',
              lower: [],
              upper: [peerDeviceId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      encounteredAtEqualTo(DateTime encounteredAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'encounteredAt',
        value: [encounteredAt],
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      encounteredAtNotEqualTo(DateTime encounteredAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'encounteredAt',
              lower: [],
              upper: [encounteredAt],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'encounteredAt',
              lower: [encounteredAt],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'encounteredAt',
              lower: [encounteredAt],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'encounteredAt',
              lower: [],
              upper: [encounteredAt],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      encounteredAtGreaterThan(
    DateTime encounteredAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'encounteredAt',
        lower: [encounteredAt],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      encounteredAtLessThan(
    DateTime encounteredAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'encounteredAt',
        lower: [],
        upper: [encounteredAt],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterWhereClause>
      encounteredAtBetween(
    DateTime lowerEncounteredAt,
    DateTime upperEncounteredAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'encounteredAt',
        lower: [lowerEncounteredAt],
        includeLower: includeLower,
        upper: [upperEncounteredAt],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension EncounterSchemaQueryFilter
    on QueryBuilder<EncounterSchema, EncounterSchema, QFilterCondition> {
  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      encounteredAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'encounteredAt',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      encounteredAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'encounteredAt',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      encounteredAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'encounteredAt',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      encounteredAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'encounteredAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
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

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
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

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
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

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      messagesExchangedEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'messagesExchanged',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      messagesExchangedGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'messagesExchanged',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      messagesExchangedLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'messagesExchanged',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      messagesExchangedBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'messagesExchanged',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'peerDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'peerDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'peerDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'peerDeviceId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'peerDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'peerDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'peerDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'peerDeviceId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'peerDeviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      peerDeviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'peerDeviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      rssiEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rssi',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      rssiGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'rssi',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      rssiLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'rssi',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      rssiBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'rssi',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      sessionDurationSecondsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionDurationSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      sessionDurationSecondsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sessionDurationSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      sessionDurationSecondsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sessionDurationSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterFilterCondition>
      sessionDurationSecondsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sessionDurationSeconds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension EncounterSchemaQueryObject
    on QueryBuilder<EncounterSchema, EncounterSchema, QFilterCondition> {}

extension EncounterSchemaQueryLinks
    on QueryBuilder<EncounterSchema, EncounterSchema, QFilterCondition> {}

extension EncounterSchemaQuerySortBy
    on QueryBuilder<EncounterSchema, EncounterSchema, QSortBy> {
  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      sortByEncounteredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounteredAt', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      sortByEncounteredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounteredAt', Sort.desc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      sortByMessagesExchanged() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messagesExchanged', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      sortByMessagesExchangedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messagesExchanged', Sort.desc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      sortByPeerDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerDeviceId', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      sortByPeerDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerDeviceId', Sort.desc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy> sortByRssi() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rssi', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      sortByRssiDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rssi', Sort.desc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      sortBySessionDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      sortBySessionDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionDurationSeconds', Sort.desc);
    });
  }
}

extension EncounterSchemaQuerySortThenBy
    on QueryBuilder<EncounterSchema, EncounterSchema, QSortThenBy> {
  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenByEncounteredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounteredAt', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenByEncounteredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounteredAt', Sort.desc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenByMessagesExchanged() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messagesExchanged', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenByMessagesExchangedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messagesExchanged', Sort.desc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenByPeerDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerDeviceId', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenByPeerDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerDeviceId', Sort.desc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy> thenByRssi() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rssi', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenByRssiDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rssi', Sort.desc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenBySessionDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionDurationSeconds', Sort.asc);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QAfterSortBy>
      thenBySessionDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionDurationSeconds', Sort.desc);
    });
  }
}

extension EncounterSchemaQueryWhereDistinct
    on QueryBuilder<EncounterSchema, EncounterSchema, QDistinct> {
  QueryBuilder<EncounterSchema, EncounterSchema, QDistinct>
      distinctByEncounteredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'encounteredAt');
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QDistinct>
      distinctByMessagesExchanged() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'messagesExchanged');
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QDistinct>
      distinctByPeerDeviceId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'peerDeviceId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QDistinct> distinctByRssi() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rssi');
    });
  }

  QueryBuilder<EncounterSchema, EncounterSchema, QDistinct>
      distinctBySessionDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sessionDurationSeconds');
    });
  }
}

extension EncounterSchemaQueryProperty
    on QueryBuilder<EncounterSchema, EncounterSchema, QQueryProperty> {
  QueryBuilder<EncounterSchema, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<EncounterSchema, DateTime, QQueryOperations>
      encounteredAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'encounteredAt');
    });
  }

  QueryBuilder<EncounterSchema, int, QQueryOperations>
      messagesExchangedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'messagesExchanged');
    });
  }

  QueryBuilder<EncounterSchema, String, QQueryOperations>
      peerDeviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'peerDeviceId');
    });
  }

  QueryBuilder<EncounterSchema, int, QQueryOperations> rssiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rssi');
    });
  }

  QueryBuilder<EncounterSchema, int, QQueryOperations>
      sessionDurationSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sessionDurationSeconds');
    });
  }
}

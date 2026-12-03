// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'peer_schema.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPeerSchemaCollection on Isar {
  IsarCollection<PeerSchema> get peerSchemas => this.collection();
}

const PeerSchemaSchema = CollectionSchema(
  name: r'PeerSchema',
  id: -242537199085705,
  properties: {
    r'batteryLevel': PropertySchema(
      id: 0,
      name: r'batteryLevel',
      type: IsarType.long,
    ),
    r'deviceId': PropertySchema(
      id: 1,
      name: r'deviceId',
      type: IsarType.string,
    ),
    r'encounterCount': PropertySchema(
      id: 2,
      name: r'encounterCount',
      type: IsarType.long,
    ),
    r'knownMessageIds': PropertySchema(
      id: 3,
      name: r'knownMessageIds',
      type: IsarType.stringList,
    ),
    r'lastSeen': PropertySchema(
      id: 4,
      name: r'lastSeen',
      type: IsarType.dateTime,
    ),
    r'locationHint': PropertySchema(
      id: 5,
      name: r'locationHint',
      type: IsarType.string,
    ),
    r'protocolVersion': PropertySchema(
      id: 6,
      name: r'protocolVersion',
      type: IsarType.long,
    ),
    r'publicKey': PropertySchema(
      id: 7,
      name: r'publicKey',
      type: IsarType.byteList,
    ),
    r'roleName': PropertySchema(
      id: 8,
      name: r'roleName',
      type: IsarType.string,
    ),
    r'rssi': PropertySchema(
      id: 9,
      name: r'rssi',
      type: IsarType.long,
    )
  },
  estimateSize: _peerSchemaEstimateSize,
  serialize: _peerSchemaSerialize,
  deserialize: _peerSchemaDeserialize,
  deserializeProp: _peerSchemaDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'deviceId': IndexSchema(
      id: 444281407236713,
      name: r'deviceId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'deviceId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'lastSeen': IndexSchema(
      id: -400227166773476,
      name: r'lastSeen',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'lastSeen',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _peerSchemaGetId,
  getLinks: _peerSchemaGetLinks,
  attach: _peerSchemaAttach,
  version: '3.1.0+1',
);

int _peerSchemaEstimateSize(
  PeerSchema object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.deviceId.length * 3;
  bytesCount += 3 + object.knownMessageIds.length * 3;
  {
    for (var i = 0; i < object.knownMessageIds.length; i++) {
      final value = object.knownMessageIds[i];
      bytesCount += value.length * 3;
    }
  }
  {
    final value = object.locationHint;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.publicKey.length;
  bytesCount += 3 + object.roleName.length * 3;
  return bytesCount;
}

void _peerSchemaSerialize(
  PeerSchema object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.batteryLevel);
  writer.writeString(offsets[1], object.deviceId);
  writer.writeLong(offsets[2], object.encounterCount);
  writer.writeStringList(offsets[3], object.knownMessageIds);
  writer.writeDateTime(offsets[4], object.lastSeen);
  writer.writeString(offsets[5], object.locationHint);
  writer.writeLong(offsets[6], object.protocolVersion);
  writer.writeByteList(offsets[7], object.publicKey);
  writer.writeString(offsets[8], object.roleName);
  writer.writeLong(offsets[9], object.rssi);
}

PeerSchema _peerSchemaDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PeerSchema();
  object.batteryLevel = reader.readLongOrNull(offsets[0]);
  object.deviceId = reader.readString(offsets[1]);
  object.encounterCount = reader.readLong(offsets[2]);
  object.isarId = id;
  object.knownMessageIds = reader.readStringList(offsets[3]) ?? [];
  object.lastSeen = reader.readDateTime(offsets[4]);
  object.locationHint = reader.readStringOrNull(offsets[5]);
  object.protocolVersion = reader.readLong(offsets[6]);
  object.publicKey = reader.readByteList(offsets[7]) ?? [];
  object.roleName = reader.readString(offsets[8]);
  object.rssi = reader.readLongOrNull(offsets[9]);
  return object;
}

P _peerSchemaDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readStringList(offset) ?? []) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    case 7:
      return (reader.readByteList(offset) ?? []) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _peerSchemaGetId(PeerSchema object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _peerSchemaGetLinks(PeerSchema object) {
  return [];
}

void _peerSchemaAttach(IsarCollection<dynamic> col, Id id, PeerSchema object) {
  object.isarId = id;
}

extension PeerSchemaByIndex on IsarCollection<PeerSchema> {
  Future<PeerSchema?> getByDeviceId(String deviceId) {
    return getByIndex(r'deviceId', [deviceId]);
  }

  PeerSchema? getByDeviceIdSync(String deviceId) {
    return getByIndexSync(r'deviceId', [deviceId]);
  }

  Future<bool> deleteByDeviceId(String deviceId) {
    return deleteByIndex(r'deviceId', [deviceId]);
  }

  bool deleteByDeviceIdSync(String deviceId) {
    return deleteByIndexSync(r'deviceId', [deviceId]);
  }

  Future<List<PeerSchema?>> getAllByDeviceId(List<String> deviceIdValues) {
    final values = deviceIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'deviceId', values);
  }

  List<PeerSchema?> getAllByDeviceIdSync(List<String> deviceIdValues) {
    final values = deviceIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'deviceId', values);
  }

  Future<int> deleteAllByDeviceId(List<String> deviceIdValues) {
    final values = deviceIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'deviceId', values);
  }

  int deleteAllByDeviceIdSync(List<String> deviceIdValues) {
    final values = deviceIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'deviceId', values);
  }

  Future<Id> putByDeviceId(PeerSchema object) {
    return putByIndex(r'deviceId', object);
  }

  Id putByDeviceIdSync(PeerSchema object, {bool saveLinks = true}) {
    return putByIndexSync(r'deviceId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByDeviceId(List<PeerSchema> objects) {
    return putAllByIndex(r'deviceId', objects);
  }

  List<Id> putAllByDeviceIdSync(List<PeerSchema> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'deviceId', objects, saveLinks: saveLinks);
  }
}

extension PeerSchemaQueryWhereSort
    on QueryBuilder<PeerSchema, PeerSchema, QWhere> {
  QueryBuilder<PeerSchema, PeerSchema, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhere> anyLastSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'lastSeen'),
      );
    });
  }
}

extension PeerSchemaQueryWhere
    on QueryBuilder<PeerSchema, PeerSchema, QWhereClause> {
  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> isarIdEqualTo(
      Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: isarId,
        upper: isarId,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> isarIdNotEqualTo(
      Id isarId) {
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> isarIdGreaterThan(
      Id isarId,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> isarIdLessThan(
      Id isarId,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> isarIdBetween(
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> deviceIdEqualTo(
      String deviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'deviceId',
        value: [deviceId],
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> deviceIdNotEqualTo(
      String deviceId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deviceId',
              lower: [],
              upper: [deviceId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deviceId',
              lower: [deviceId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deviceId',
              lower: [deviceId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'deviceId',
              lower: [],
              upper: [deviceId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> lastSeenEqualTo(
      DateTime lastSeen) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'lastSeen',
        value: [lastSeen],
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> lastSeenNotEqualTo(
      DateTime lastSeen) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'lastSeen',
              lower: [],
              upper: [lastSeen],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'lastSeen',
              lower: [lastSeen],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'lastSeen',
              lower: [lastSeen],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'lastSeen',
              lower: [],
              upper: [lastSeen],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> lastSeenGreaterThan(
    DateTime lastSeen, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'lastSeen',
        lower: [lastSeen],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> lastSeenLessThan(
    DateTime lastSeen, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'lastSeen',
        lower: [],
        upper: [lastSeen],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterWhereClause> lastSeenBetween(
    DateTime lowerLastSeen,
    DateTime upperLastSeen, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'lastSeen',
        lower: [lowerLastSeen],
        includeLower: includeLower,
        upper: [upperLastSeen],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension PeerSchemaQueryFilter
    on QueryBuilder<PeerSchema, PeerSchema, QFilterCondition> {
  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      batteryLevelIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'batteryLevel',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      batteryLevelIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'batteryLevel',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      batteryLevelEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'batteryLevel',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      batteryLevelGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'batteryLevel',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      batteryLevelLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'batteryLevel',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      batteryLevelBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'batteryLevel',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> deviceIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      deviceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> deviceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> deviceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deviceId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      deviceIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> deviceIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> deviceIdContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> deviceIdMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deviceId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      deviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      deviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      encounterCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'encounterCount',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> isarIdEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> isarIdGreaterThan(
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> isarIdLessThan(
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> isarIdBetween(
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'knownMessageIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'knownMessageIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'knownMessageIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'knownMessageIds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'knownMessageIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'knownMessageIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'knownMessageIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'knownMessageIds',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'knownMessageIds',
        value: '',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'knownMessageIds',
        value: '',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'knownMessageIds',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'knownMessageIds',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'knownMessageIds',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'knownMessageIds',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'knownMessageIds',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      knownMessageIdsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'knownMessageIds',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> lastSeenEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastSeen',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      lastSeenGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastSeen',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> lastSeenLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastSeen',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> lastSeenBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastSeen',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'locationHint',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'locationHint',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'locationHint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'locationHint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'locationHint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'locationHint',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'locationHint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'locationHint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'locationHint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'locationHint',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'locationHint',
        value: '',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      locationHintIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'locationHint',
        value: '',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      protocolVersionEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'protocolVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      protocolVersionGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'protocolVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      protocolVersionLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'protocolVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      protocolVersionBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'protocolVersion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'publicKey',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'publicKey',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'publicKey',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'publicKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'publicKey',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'publicKey',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'publicKey',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'publicKey',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'publicKey',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      publicKeyLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'publicKey',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> roleNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roleName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      roleNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'roleName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> roleNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'roleName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> roleNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'roleName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      roleNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'roleName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> roleNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'roleName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> roleNameContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'roleName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> roleNameMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'roleName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      roleNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roleName',
        value: '',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition>
      roleNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'roleName',
        value: '',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> rssiIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'rssi',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> rssiIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'rssi',
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> rssiEqualTo(
      int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rssi',
        value: value,
      ));
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> rssiGreaterThan(
    int? value, {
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> rssiLessThan(
    int? value, {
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

  QueryBuilder<PeerSchema, PeerSchema, QAfterFilterCondition> rssiBetween(
    int? lower,
    int? upper, {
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
}

extension PeerSchemaQueryObject
    on QueryBuilder<PeerSchema, PeerSchema, QFilterCondition> {}

extension PeerSchemaQueryLinks
    on QueryBuilder<PeerSchema, PeerSchema, QFilterCondition> {}

extension PeerSchemaQuerySortBy
    on QueryBuilder<PeerSchema, PeerSchema, QSortBy> {
  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByBatteryLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'batteryLevel', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByBatteryLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'batteryLevel', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByEncounterCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounterCount', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy>
      sortByEncounterCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounterCount', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByLastSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSeen', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByLastSeenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSeen', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByLocationHint() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'locationHint', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByLocationHintDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'locationHint', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByProtocolVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'protocolVersion', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy>
      sortByProtocolVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'protocolVersion', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByRoleName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roleName', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByRoleNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roleName', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByRssi() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rssi', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> sortByRssiDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rssi', Sort.desc);
    });
  }
}

extension PeerSchemaQuerySortThenBy
    on QueryBuilder<PeerSchema, PeerSchema, QSortThenBy> {
  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByBatteryLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'batteryLevel', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByBatteryLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'batteryLevel', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByEncounterCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounterCount', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy>
      thenByEncounterCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'encounterCount', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByLastSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSeen', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByLastSeenDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSeen', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByLocationHint() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'locationHint', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByLocationHintDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'locationHint', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByProtocolVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'protocolVersion', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy>
      thenByProtocolVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'protocolVersion', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByRoleName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roleName', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByRoleNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roleName', Sort.desc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByRssi() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rssi', Sort.asc);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QAfterSortBy> thenByRssiDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rssi', Sort.desc);
    });
  }
}

extension PeerSchemaQueryWhereDistinct
    on QueryBuilder<PeerSchema, PeerSchema, QDistinct> {
  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByBatteryLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'batteryLevel');
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByDeviceId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByEncounterCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'encounterCount');
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByKnownMessageIds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'knownMessageIds');
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByLastSeen() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastSeen');
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByLocationHint(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'locationHint', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByProtocolVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'protocolVersion');
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByPublicKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'publicKey');
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByRoleName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'roleName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PeerSchema, PeerSchema, QDistinct> distinctByRssi() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rssi');
    });
  }
}

extension PeerSchemaQueryProperty
    on QueryBuilder<PeerSchema, PeerSchema, QQueryProperty> {
  QueryBuilder<PeerSchema, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<PeerSchema, int?, QQueryOperations> batteryLevelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'batteryLevel');
    });
  }

  QueryBuilder<PeerSchema, String, QQueryOperations> deviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceId');
    });
  }

  QueryBuilder<PeerSchema, int, QQueryOperations> encounterCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'encounterCount');
    });
  }

  QueryBuilder<PeerSchema, List<String>, QQueryOperations>
      knownMessageIdsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'knownMessageIds');
    });
  }

  QueryBuilder<PeerSchema, DateTime, QQueryOperations> lastSeenProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastSeen');
    });
  }

  QueryBuilder<PeerSchema, String?, QQueryOperations> locationHintProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'locationHint');
    });
  }

  QueryBuilder<PeerSchema, int, QQueryOperations> protocolVersionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'protocolVersion');
    });
  }

  QueryBuilder<PeerSchema, List<int>, QQueryOperations> publicKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'publicKey');
    });
  }

  QueryBuilder<PeerSchema, String, QQueryOperations> roleNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roleName');
    });
  }

  QueryBuilder<PeerSchema, int?, QQueryOperations> rssiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rssi');
    });
  }
}

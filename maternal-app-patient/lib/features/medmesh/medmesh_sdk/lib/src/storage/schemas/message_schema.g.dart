// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_schema.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetMessageSchemaCollection on Isar {
  IsarCollection<MessageSchema> get messageSchemas => this.collection();
}

const MessageSchemaSchema = CollectionSchema(
  name: r'MessageSchema',
  id: 822150954342081,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'deliveredTo': PropertySchema(
      id: 1,
      name: r'deliveredTo',
      type: IsarType.stringList,
    ),
    r'destinationDeviceId': PropertySchema(
      id: 2,
      name: r'destinationDeviceId',
      type: IsarType.string,
    ),
    r'encryptedPayload': PropertySchema(
      id: 3,
      name: r'encryptedPayload',
      type: IsarType.byteList,
    ),
    r'ephemeralPublicKey': PropertySchema(
      id: 4,
      name: r'ephemeralPublicKey',
      type: IsarType.byteList,
    ),
    r'expiresAt': PropertySchema(
      id: 5,
      name: r'expiresAt',
      type: IsarType.dateTime,
    ),
    r'hopCount': PropertySchema(
      id: 6,
      name: r'hopCount',
      type: IsarType.long,
    ),
    r'id': PropertySchema(
      id: 7,
      name: r'id',
      type: IsarType.string,
    ),
    r'locationHint': PropertySchema(
      id: 8,
      name: r'locationHint',
      type: IsarType.string,
    ),
    r'maxHops': PropertySchema(
      id: 9,
      name: r'maxHops',
      type: IsarType.long,
    ),
    r'nonce': PropertySchema(
      id: 10,
      name: r'nonce',
      type: IsarType.byteList,
    ),
    r'payloadChecksum': PropertySchema(
      id: 11,
      name: r'payloadChecksum',
      type: IsarType.string,
    ),
    r'priorityName': PropertySchema(
      id: 12,
      name: r'priorityName',
      type: IsarType.string,
    ),
    r'protocolVersion': PropertySchema(
      id: 13,
      name: r'protocolVersion',
      type: IsarType.long,
    ),
    r'replicationCount': PropertySchema(
      id: 14,
      name: r'replicationCount',
      type: IsarType.long,
    ),
    r'sequenceNumber': PropertySchema(
      id: 15,
      name: r'sequenceNumber',
      type: IsarType.long,
    ),
    r'signature': PropertySchema(
      id: 16,
      name: r'signature',
      type: IsarType.byteList,
    ),
    r'sourceDeviceId': PropertySchema(
      id: 17,
      name: r'sourceDeviceId',
      type: IsarType.string,
    ),
    r'stateName': PropertySchema(
      id: 18,
      name: r'stateName',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 19,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _messageSchemaEstimateSize,
  serialize: _messageSchemaSerialize,
  deserialize: _messageSchemaDeserialize,
  deserializeProp: _messageSchemaDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'id': IndexSchema(
      id: -326840167399347,
      name: r'id',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'id',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'priorityName': IndexSchema(
      id: 435608982131296,
      name: r'priorityName',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'priorityName',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'stateName': IndexSchema(
      id: -438629444052835,
      name: r'stateName',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'stateName',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'createdAt': IndexSchema(
      id: -343353548398730,
      name: r'createdAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'createdAt',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'expiresAt': IndexSchema(
      id: 499490195323566,
      name: r'expiresAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'expiresAt',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _messageSchemaGetId,
  getLinks: _messageSchemaGetLinks,
  attach: _messageSchemaAttach,
  version: '3.1.0+1',
);

int _messageSchemaEstimateSize(
  MessageSchema object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.deliveredTo.length * 3;
  {
    for (var i = 0; i < object.deliveredTo.length; i++) {
      final value = object.deliveredTo[i];
      bytesCount += value.length * 3;
    }
  }
  bytesCount += 3 + object.destinationDeviceId.length * 3;
  bytesCount += 3 + object.encryptedPayload.length;
  bytesCount += 3 + object.ephemeralPublicKey.length;
  bytesCount += 3 + object.id.length * 3;
  {
    final value = object.locationHint;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.nonce.length;
  bytesCount += 3 + object.payloadChecksum.length * 3;
  bytesCount += 3 + object.priorityName.length * 3;
  bytesCount += 3 + object.signature.length;
  bytesCount += 3 + object.sourceDeviceId.length * 3;
  bytesCount += 3 + object.stateName.length * 3;
  return bytesCount;
}

void _messageSchemaSerialize(
  MessageSchema object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeStringList(offsets[1], object.deliveredTo);
  writer.writeString(offsets[2], object.destinationDeviceId);
  writer.writeByteList(offsets[3], object.encryptedPayload);
  writer.writeByteList(offsets[4], object.ephemeralPublicKey);
  writer.writeDateTime(offsets[5], object.expiresAt);
  writer.writeLong(offsets[6], object.hopCount);
  writer.writeString(offsets[7], object.id);
  writer.writeString(offsets[8], object.locationHint);
  writer.writeLong(offsets[9], object.maxHops);
  writer.writeByteList(offsets[10], object.nonce);
  writer.writeString(offsets[11], object.payloadChecksum);
  writer.writeString(offsets[12], object.priorityName);
  writer.writeLong(offsets[13], object.protocolVersion);
  writer.writeLong(offsets[14], object.replicationCount);
  writer.writeLong(offsets[15], object.sequenceNumber);
  writer.writeByteList(offsets[16], object.signature);
  writer.writeString(offsets[17], object.sourceDeviceId);
  writer.writeString(offsets[18], object.stateName);
  writer.writeDateTime(offsets[19], object.updatedAt);
}

MessageSchema _messageSchemaDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = MessageSchema();
  object.createdAt = reader.readDateTime(offsets[0]);
  object.deliveredTo = reader.readStringList(offsets[1]) ?? [];
  object.destinationDeviceId = reader.readString(offsets[2]);
  object.encryptedPayload = reader.readByteList(offsets[3]) ?? [];
  object.ephemeralPublicKey = reader.readByteList(offsets[4]) ?? [];
  object.expiresAt = reader.readDateTime(offsets[5]);
  object.hopCount = reader.readLong(offsets[6]);
  object.id = reader.readString(offsets[7]);
  object.isarId = id;
  object.locationHint = reader.readStringOrNull(offsets[8]);
  object.maxHops = reader.readLong(offsets[9]);
  object.nonce = reader.readByteList(offsets[10]) ?? [];
  object.payloadChecksum = reader.readString(offsets[11]);
  object.priorityName = reader.readString(offsets[12]);
  object.protocolVersion = reader.readLong(offsets[13]);
  object.replicationCount = reader.readLong(offsets[14]);
  object.sequenceNumber = reader.readLong(offsets[15]);
  object.signature = reader.readByteList(offsets[16]) ?? [];
  object.sourceDeviceId = reader.readString(offsets[17]);
  object.stateName = reader.readString(offsets[18]);
  object.updatedAt = reader.readDateTime(offsets[19]);
  return object;
}

P _messageSchemaDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readStringList(offset) ?? []) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readByteList(offset) ?? []) as P;
    case 4:
      return (reader.readByteList(offset) ?? []) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readByteList(offset) ?? []) as P;
    case 11:
      return (reader.readString(offset)) as P;
    case 12:
      return (reader.readString(offset)) as P;
    case 13:
      return (reader.readLong(offset)) as P;
    case 14:
      return (reader.readLong(offset)) as P;
    case 15:
      return (reader.readLong(offset)) as P;
    case 16:
      return (reader.readByteList(offset) ?? []) as P;
    case 17:
      return (reader.readString(offset)) as P;
    case 18:
      return (reader.readString(offset)) as P;
    case 19:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _messageSchemaGetId(MessageSchema object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _messageSchemaGetLinks(MessageSchema object) {
  return [];
}

void _messageSchemaAttach(
    IsarCollection<dynamic> col, Id id, MessageSchema object) {
  object.isarId = id;
}

extension MessageSchemaByIndex on IsarCollection<MessageSchema> {
  Future<MessageSchema?> getById(String id) {
    return getByIndex(r'id', [id]);
  }

  MessageSchema? getByIdSync(String id) {
    return getByIndexSync(r'id', [id]);
  }

  Future<bool> deleteById(String id) {
    return deleteByIndex(r'id', [id]);
  }

  bool deleteByIdSync(String id) {
    return deleteByIndexSync(r'id', [id]);
  }

  Future<List<MessageSchema?>> getAllById(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return getAllByIndex(r'id', values);
  }

  List<MessageSchema?> getAllByIdSync(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'id', values);
  }

  Future<int> deleteAllById(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'id', values);
  }

  int deleteAllByIdSync(List<String> idValues) {
    final values = idValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'id', values);
  }

  Future<Id> putById(MessageSchema object) {
    return putByIndex(r'id', object);
  }

  Id putByIdSync(MessageSchema object, {bool saveLinks = true}) {
    return putByIndexSync(r'id', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllById(List<MessageSchema> objects) {
    return putAllByIndex(r'id', objects);
  }

  List<Id> putAllByIdSync(List<MessageSchema> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'id', objects, saveLinks: saveLinks);
  }
}

extension MessageSchemaQueryWhereSort
    on QueryBuilder<MessageSchema, MessageSchema, QWhere> {
  QueryBuilder<MessageSchema, MessageSchema, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhere> anyCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'createdAt'),
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhere> anyExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'expiresAt'),
      );
    });
  }
}

extension MessageSchemaQueryWhere
    on QueryBuilder<MessageSchema, MessageSchema, QWhereClause> {
  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause> isarIdEqualTo(
      Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: isarId,
        upper: isarId,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause> isarIdLessThan(
      Id isarId,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause> isarIdBetween(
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause> idEqualTo(
      String id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'id',
        value: [id],
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause> idNotEqualTo(
      String id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'id',
              lower: [],
              upper: [id],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'id',
              lower: [id],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'id',
              lower: [id],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'id',
              lower: [],
              upper: [id],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      priorityNameEqualTo(String priorityName) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'priorityName',
        value: [priorityName],
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      priorityNameNotEqualTo(String priorityName) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'priorityName',
              lower: [],
              upper: [priorityName],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'priorityName',
              lower: [priorityName],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'priorityName',
              lower: [priorityName],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'priorityName',
              lower: [],
              upper: [priorityName],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      stateNameEqualTo(String stateName) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'stateName',
        value: [stateName],
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      stateNameNotEqualTo(String stateName) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stateName',
              lower: [],
              upper: [stateName],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stateName',
              lower: [stateName],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stateName',
              lower: [stateName],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stateName',
              lower: [],
              upper: [stateName],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      createdAtEqualTo(DateTime createdAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'createdAt',
        value: [createdAt],
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      createdAtNotEqualTo(DateTime createdAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'createdAt',
              lower: [],
              upper: [createdAt],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'createdAt',
              lower: [createdAt],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'createdAt',
              lower: [createdAt],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'createdAt',
              lower: [],
              upper: [createdAt],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      createdAtGreaterThan(
    DateTime createdAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'createdAt',
        lower: [createdAt],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      createdAtLessThan(
    DateTime createdAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'createdAt',
        lower: [],
        upper: [createdAt],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      createdAtBetween(
    DateTime lowerCreatedAt,
    DateTime upperCreatedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'createdAt',
        lower: [lowerCreatedAt],
        includeLower: includeLower,
        upper: [upperCreatedAt],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      expiresAtEqualTo(DateTime expiresAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'expiresAt',
        value: [expiresAt],
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      expiresAtNotEqualTo(DateTime expiresAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'expiresAt',
              lower: [],
              upper: [expiresAt],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'expiresAt',
              lower: [expiresAt],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'expiresAt',
              lower: [expiresAt],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'expiresAt',
              lower: [],
              upper: [expiresAt],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      expiresAtGreaterThan(
    DateTime expiresAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'expiresAt',
        lower: [expiresAt],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      expiresAtLessThan(
    DateTime expiresAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'expiresAt',
        lower: [],
        upper: [expiresAt],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterWhereClause>
      expiresAtBetween(
    DateTime lowerExpiresAt,
    DateTime upperExpiresAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'expiresAt',
        lower: [lowerExpiresAt],
        includeLower: includeLower,
        upper: [upperExpiresAt],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension MessageSchemaQueryFilter
    on QueryBuilder<MessageSchema, MessageSchema, QFilterCondition> {
  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deliveredTo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deliveredTo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deliveredTo',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deliveredTo',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deliveredTo',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'deliveredTo',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'deliveredTo',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'deliveredTo',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'deliveredTo',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'deliveredTo',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      deliveredToLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'deliveredTo',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      destinationDeviceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'destinationDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      destinationDeviceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'destinationDeviceId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      destinationDeviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'destinationDeviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      destinationDeviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'destinationDeviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'encryptedPayload',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'encryptedPayload',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'encryptedPayload',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'encryptedPayload',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'encryptedPayload',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'encryptedPayload',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'encryptedPayload',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'encryptedPayload',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'encryptedPayload',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      encryptedPayloadLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'encryptedPayload',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ephemeralPublicKey',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ephemeralPublicKey',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ephemeralPublicKey',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ephemeralPublicKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ephemeralPublicKey',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ephemeralPublicKey',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ephemeralPublicKey',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ephemeralPublicKey',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ephemeralPublicKey',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      ephemeralPublicKeyLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ephemeralPublicKey',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      expiresAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'expiresAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      expiresAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'expiresAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      expiresAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'expiresAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      expiresAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'expiresAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      hopCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'hopCount',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      hopCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'hopCount',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      hopCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'hopCount',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      hopCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'hopCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition> idEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      idGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition> idLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition> idBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      idStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition> idEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition> idContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'id',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition> idMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'id',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      idIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      idIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'id',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      locationHintIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'locationHint',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      locationHintIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'locationHint',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      locationHintContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'locationHint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      locationHintMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'locationHint',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      locationHintIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'locationHint',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      locationHintIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'locationHint',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      maxHopsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'maxHops',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      maxHopsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'maxHops',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      maxHopsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'maxHops',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      maxHopsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'maxHops',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nonce',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'nonce',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'nonce',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'nonce',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nonce',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nonce',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nonce',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nonce',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nonce',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      nonceLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nonce',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'payloadChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'payloadChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'payloadChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'payloadChecksum',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'payloadChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'payloadChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'payloadChecksum',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'payloadChecksum',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'payloadChecksum',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      payloadChecksumIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'payloadChecksum',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'priorityName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'priorityName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'priorityName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'priorityName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'priorityName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'priorityName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'priorityName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'priorityName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'priorityName',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      priorityNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'priorityName',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      protocolVersionEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'protocolVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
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

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      replicationCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'replicationCount',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      replicationCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'replicationCount',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      replicationCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'replicationCount',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      replicationCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'replicationCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sequenceNumberEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sequenceNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sequenceNumberGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sequenceNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sequenceNumberLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sequenceNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sequenceNumberBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sequenceNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'signature',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'signature',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'signature',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'signature',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'signature',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'signature',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'signature',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'signature',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'signature',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      signatureLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'signature',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceDeviceId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceDeviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceDeviceId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceDeviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      sourceDeviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceDeviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'stateName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'stateName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'stateName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'stateName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'stateName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'stateName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'stateName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'stateName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'stateName',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      stateNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'stateName',
        value: '',
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      updatedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterFilterCondition>
      updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension MessageSchemaQueryObject
    on QueryBuilder<MessageSchema, MessageSchema, QFilterCondition> {}

extension MessageSchemaQueryLinks
    on QueryBuilder<MessageSchema, MessageSchema, QFilterCondition> {}

extension MessageSchemaQuerySortBy
    on QueryBuilder<MessageSchema, MessageSchema, QSortBy> {
  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByDestinationDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationDeviceId', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByDestinationDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationDeviceId', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> sortByExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByExpiresAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> sortByHopCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hopCount', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByHopCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hopCount', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> sortById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> sortByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByLocationHint() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'locationHint', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByLocationHintDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'locationHint', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> sortByMaxHops() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxHops', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> sortByMaxHopsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxHops', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByPayloadChecksum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payloadChecksum', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByPayloadChecksumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payloadChecksum', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByPriorityName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priorityName', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByPriorityNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priorityName', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByProtocolVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'protocolVersion', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByProtocolVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'protocolVersion', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByReplicationCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replicationCount', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByReplicationCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replicationCount', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortBySequenceNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sequenceNumber', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortBySequenceNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sequenceNumber', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortBySourceDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceDeviceId', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortBySourceDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceDeviceId', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> sortByStateName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stateName', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByStateNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stateName', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension MessageSchemaQuerySortThenBy
    on QueryBuilder<MessageSchema, MessageSchema, QSortThenBy> {
  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByDestinationDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationDeviceId', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByDestinationDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'destinationDeviceId', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByExpiresAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByHopCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hopCount', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByHopCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hopCount', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByLocationHint() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'locationHint', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByLocationHintDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'locationHint', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByMaxHops() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxHops', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByMaxHopsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxHops', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByPayloadChecksum() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payloadChecksum', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByPayloadChecksumDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'payloadChecksum', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByPriorityName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priorityName', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByPriorityNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'priorityName', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByProtocolVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'protocolVersion', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByProtocolVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'protocolVersion', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByReplicationCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replicationCount', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByReplicationCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replicationCount', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenBySequenceNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sequenceNumber', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenBySequenceNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sequenceNumber', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenBySourceDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceDeviceId', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenBySourceDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceDeviceId', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByStateName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stateName', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByStateNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stateName', Sort.desc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension MessageSchemaQueryWhereDistinct
    on QueryBuilder<MessageSchema, MessageSchema, QDistinct> {
  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct>
      distinctByDeliveredTo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deliveredTo');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct>
      distinctByDestinationDeviceId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'destinationDeviceId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct>
      distinctByEncryptedPayload() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'encryptedPayload');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct>
      distinctByEphemeralPublicKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ephemeralPublicKey');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctByExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'expiresAt');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctByHopCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hopCount');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctById(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'id', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctByLocationHint(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'locationHint', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctByMaxHops() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'maxHops');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctByNonce() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'nonce');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct>
      distinctByPayloadChecksum({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'payloadChecksum',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctByPriorityName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'priorityName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct>
      distinctByProtocolVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'protocolVersion');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct>
      distinctByReplicationCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'replicationCount');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct>
      distinctBySequenceNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sequenceNumber');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctBySignature() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'signature');
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct>
      distinctBySourceDeviceId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceDeviceId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctByStateName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stateName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MessageSchema, MessageSchema, QDistinct> distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension MessageSchemaQueryProperty
    on QueryBuilder<MessageSchema, MessageSchema, QQueryProperty> {
  QueryBuilder<MessageSchema, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<MessageSchema, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<MessageSchema, List<String>, QQueryOperations>
      deliveredToProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deliveredTo');
    });
  }

  QueryBuilder<MessageSchema, String, QQueryOperations>
      destinationDeviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'destinationDeviceId');
    });
  }

  QueryBuilder<MessageSchema, List<int>, QQueryOperations>
      encryptedPayloadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'encryptedPayload');
    });
  }

  QueryBuilder<MessageSchema, List<int>, QQueryOperations>
      ephemeralPublicKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ephemeralPublicKey');
    });
  }

  QueryBuilder<MessageSchema, DateTime, QQueryOperations> expiresAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'expiresAt');
    });
  }

  QueryBuilder<MessageSchema, int, QQueryOperations> hopCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hopCount');
    });
  }

  QueryBuilder<MessageSchema, String, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<MessageSchema, String?, QQueryOperations>
      locationHintProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'locationHint');
    });
  }

  QueryBuilder<MessageSchema, int, QQueryOperations> maxHopsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'maxHops');
    });
  }

  QueryBuilder<MessageSchema, List<int>, QQueryOperations> nonceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nonce');
    });
  }

  QueryBuilder<MessageSchema, String, QQueryOperations>
      payloadChecksumProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'payloadChecksum');
    });
  }

  QueryBuilder<MessageSchema, String, QQueryOperations> priorityNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'priorityName');
    });
  }

  QueryBuilder<MessageSchema, int, QQueryOperations> protocolVersionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'protocolVersion');
    });
  }

  QueryBuilder<MessageSchema, int, QQueryOperations>
      replicationCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'replicationCount');
    });
  }

  QueryBuilder<MessageSchema, int, QQueryOperations> sequenceNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sequenceNumber');
    });
  }

  QueryBuilder<MessageSchema, List<int>, QQueryOperations> signatureProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'signature');
    });
  }

  QueryBuilder<MessageSchema, String, QQueryOperations>
      sourceDeviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceDeviceId');
    });
  }

  QueryBuilder<MessageSchema, String, QQueryOperations> stateNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stateName');
    });
  }

  QueryBuilder<MessageSchema, DateTime, QQueryOperations> updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}

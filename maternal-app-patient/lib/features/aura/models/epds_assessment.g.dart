// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'epds_assessment_native.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetEPDSAssessmentCollection on Isar {
  IsarCollection<EPDSAssessment> get ePDSAssessments => this.collection();
}

const EPDSAssessmentSchema = CollectionSchema(
  name: r'EPDSAssessment',
  id: 4982477691126563972,
  properties: {
    r'answers': PropertySchema(
      id: 0,
      name: r'answers',
      type: IsarType.longList,
    ),
    r'date': PropertySchema(
      id: 1,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'isEmergencyLocked': PropertySchema(
      id: 2,
      name: r'isEmergencyLocked',
      type: IsarType.bool,
    ),
    r'totalScore': PropertySchema(
      id: 3,
      name: r'totalScore',
      type: IsarType.long,
    )
  },
  estimateSize: _ePDSAssessmentEstimateSize,
  serialize: _ePDSAssessmentSerialize,
  deserialize: _ePDSAssessmentDeserialize,
  deserializeProp: _ePDSAssessmentDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _ePDSAssessmentGetId,
  getLinks: _ePDSAssessmentGetLinks,
  attach: _ePDSAssessmentAttach,
  version: '3.1.0+1',
);

int _ePDSAssessmentEstimateSize(
  EPDSAssessment object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.answers.length * 8;
  return bytesCount;
}

void _ePDSAssessmentSerialize(
  EPDSAssessment object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLongList(offsets[0], object.answers);
  writer.writeDateTime(offsets[1], object.date);
  writer.writeBool(offsets[2], object.isEmergencyLocked);
  writer.writeLong(offsets[3], object.totalScore);
}

EPDSAssessment _ePDSAssessmentDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = EPDSAssessment();
  object.answers = reader.readLongList(offsets[0]) ?? [];
  object.date = reader.readDateTime(offsets[1]);
  object.id = id;
  object.isEmergencyLocked = reader.readBool(offsets[2]);
  object.totalScore = reader.readLong(offsets[3]);
  return object;
}

P _ePDSAssessmentDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongList(offset) ?? []) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _ePDSAssessmentGetId(EPDSAssessment object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _ePDSAssessmentGetLinks(EPDSAssessment object) {
  return [];
}

void _ePDSAssessmentAttach(
    IsarCollection<dynamic> col, Id id, EPDSAssessment object) {
  object.id = id;
}

extension EPDSAssessmentQueryWhereSort
    on QueryBuilder<EPDSAssessment, EPDSAssessment, QWhere> {
  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension EPDSAssessmentQueryWhere
    on QueryBuilder<EPDSAssessment, EPDSAssessment, QWhereClause> {
  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterWhereClause> idBetween(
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

extension EPDSAssessmentQueryFilter
    on QueryBuilder<EPDSAssessment, EPDSAssessment, QFilterCondition> {
  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'answers',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'answers',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'answers',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'answers',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'answers',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'answers',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'answers',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'answers',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'answers',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      answersLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'answers',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      dateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      dateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'date',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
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

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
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

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition> idBetween(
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

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      isEmergencyLockedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isEmergencyLocked',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      totalScoreEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalScore',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      totalScoreGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalScore',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      totalScoreLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalScore',
        value: value,
      ));
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterFilterCondition>
      totalScoreBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalScore',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension EPDSAssessmentQueryObject
    on QueryBuilder<EPDSAssessment, EPDSAssessment, QFilterCondition> {}

extension EPDSAssessmentQueryLinks
    on QueryBuilder<EPDSAssessment, EPDSAssessment, QFilterCondition> {}

extension EPDSAssessmentQuerySortBy
    on QueryBuilder<EPDSAssessment, EPDSAssessment, QSortBy> {
  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy> sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy> sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy>
      sortByIsEmergencyLocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEmergencyLocked', Sort.asc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy>
      sortByIsEmergencyLockedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEmergencyLocked', Sort.desc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy>
      sortByTotalScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalScore', Sort.asc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy>
      sortByTotalScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalScore', Sort.desc);
    });
  }
}

extension EPDSAssessmentQuerySortThenBy
    on QueryBuilder<EPDSAssessment, EPDSAssessment, QSortThenBy> {
  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy> thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy> thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy>
      thenByIsEmergencyLocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEmergencyLocked', Sort.asc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy>
      thenByIsEmergencyLockedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isEmergencyLocked', Sort.desc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy>
      thenByTotalScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalScore', Sort.asc);
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QAfterSortBy>
      thenByTotalScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalScore', Sort.desc);
    });
  }
}

extension EPDSAssessmentQueryWhereDistinct
    on QueryBuilder<EPDSAssessment, EPDSAssessment, QDistinct> {
  QueryBuilder<EPDSAssessment, EPDSAssessment, QDistinct> distinctByAnswers() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'answers');
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QDistinct> distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QDistinct>
      distinctByIsEmergencyLocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isEmergencyLocked');
    });
  }

  QueryBuilder<EPDSAssessment, EPDSAssessment, QDistinct>
      distinctByTotalScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalScore');
    });
  }
}

extension EPDSAssessmentQueryProperty
    on QueryBuilder<EPDSAssessment, EPDSAssessment, QQueryProperty> {
  QueryBuilder<EPDSAssessment, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<EPDSAssessment, List<int>, QQueryOperations> answersProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'answers');
    });
  }

  QueryBuilder<EPDSAssessment, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<EPDSAssessment, bool, QQueryOperations>
      isEmergencyLockedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isEmergencyLocked');
    });
  }

  QueryBuilder<EPDSAssessment, int, QQueryOperations> totalScoreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalScore');
    });
  }
}

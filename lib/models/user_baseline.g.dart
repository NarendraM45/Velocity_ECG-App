// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_baseline.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetUserBaselineCollection on Isar {
  IsarCollection<UserBaseline> get userBaselines => this.collection();
}

const UserBaselineSchema = CollectionSchema(
  name: r'UserBaseline',
  id: -3108088225939162678,
  properties: {
    r'calibrationEndDate': PropertySchema(
      id: 0,
      name: r'calibrationEndDate',
      type: IsarType.dateTime,
    ),
    r'calibrationStartDate': PropertySchema(
      id: 1,
      name: r'calibrationStartDate',
      type: IsarType.dateTime,
    ),
    r'isCalibrated': PropertySchema(
      id: 2,
      name: r'isCalibrated',
      type: IsarType.bool,
    ),
    r'restingHR': PropertySchema(
      id: 3,
      name: r'restingHR',
      type: IsarType.double,
    ),
    r'rmssdBaseline': PropertySchema(
      id: 4,
      name: r'rmssdBaseline',
      type: IsarType.double,
    ),
    r'sdnnBaseline': PropertySchema(
      id: 5,
      name: r'sdnnBaseline',
      type: IsarType.double,
    ),
    r'sessionCount': PropertySchema(
      id: 6,
      name: r'sessionCount',
      type: IsarType.long,
    )
  },
  estimateSize: _userBaselineEstimateSize,
  serialize: _userBaselineSerialize,
  deserialize: _userBaselineDeserialize,
  deserializeProp: _userBaselineDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _userBaselineGetId,
  getLinks: _userBaselineGetLinks,
  attach: _userBaselineAttach,
  version: '3.1.0+1',
);

int _userBaselineEstimateSize(
  UserBaseline object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _userBaselineSerialize(
  UserBaseline object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.calibrationEndDate);
  writer.writeDateTime(offsets[1], object.calibrationStartDate);
  writer.writeBool(offsets[2], object.isCalibrated);
  writer.writeDouble(offsets[3], object.restingHR);
  writer.writeDouble(offsets[4], object.rmssdBaseline);
  writer.writeDouble(offsets[5], object.sdnnBaseline);
  writer.writeLong(offsets[6], object.sessionCount);
}

UserBaseline _userBaselineDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = UserBaseline();
  object.calibrationEndDate = reader.readDateTime(offsets[0]);
  object.calibrationStartDate = reader.readDateTime(offsets[1]);
  object.id = id;
  object.isCalibrated = reader.readBool(offsets[2]);
  object.restingHR = reader.readDouble(offsets[3]);
  object.rmssdBaseline = reader.readDouble(offsets[4]);
  object.sdnnBaseline = reader.readDouble(offsets[5]);
  object.sessionCount = reader.readLong(offsets[6]);
  return object;
}

P _userBaselineDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    case 4:
      return (reader.readDouble(offset)) as P;
    case 5:
      return (reader.readDouble(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _userBaselineGetId(UserBaseline object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _userBaselineGetLinks(UserBaseline object) {
  return [];
}

void _userBaselineAttach(
    IsarCollection<dynamic> col, Id id, UserBaseline object) {
  object.id = id;
}

extension UserBaselineQueryWhereSort
    on QueryBuilder<UserBaseline, UserBaseline, QWhere> {
  QueryBuilder<UserBaseline, UserBaseline, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension UserBaselineQueryWhere
    on QueryBuilder<UserBaseline, UserBaseline, QWhereClause> {
  QueryBuilder<UserBaseline, UserBaseline, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<UserBaseline, UserBaseline, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterWhereClause> idBetween(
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

extension UserBaselineQueryFilter
    on QueryBuilder<UserBaseline, UserBaseline, QFilterCondition> {
  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      calibrationEndDateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'calibrationEndDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      calibrationEndDateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'calibrationEndDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      calibrationEndDateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'calibrationEndDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      calibrationEndDateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'calibrationEndDate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      calibrationStartDateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'calibrationStartDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      calibrationStartDateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'calibrationStartDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      calibrationStartDateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'calibrationStartDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      calibrationStartDateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'calibrationStartDate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition> idBetween(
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

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      isCalibratedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isCalibrated',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      restingHREqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'restingHR',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      restingHRGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'restingHR',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      restingHRLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'restingHR',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      restingHRBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'restingHR',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      rmssdBaselineEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rmssdBaseline',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      rmssdBaselineGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'rmssdBaseline',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      rmssdBaselineLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'rmssdBaseline',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      rmssdBaselineBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'rmssdBaseline',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      sdnnBaselineEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sdnnBaseline',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      sdnnBaselineGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sdnnBaseline',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      sdnnBaselineLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sdnnBaseline',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      sdnnBaselineBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sdnnBaseline',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      sessionCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionCount',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      sessionCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sessionCount',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      sessionCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sessionCount',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterFilterCondition>
      sessionCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sessionCount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension UserBaselineQueryObject
    on QueryBuilder<UserBaseline, UserBaseline, QFilterCondition> {}

extension UserBaselineQueryLinks
    on QueryBuilder<UserBaseline, UserBaseline, QFilterCondition> {}

extension UserBaselineQuerySortBy
    on QueryBuilder<UserBaseline, UserBaseline, QSortBy> {
  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      sortByCalibrationEndDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calibrationEndDate', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      sortByCalibrationEndDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calibrationEndDate', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      sortByCalibrationStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calibrationStartDate', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      sortByCalibrationStartDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calibrationStartDate', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> sortByIsCalibrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCalibrated', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      sortByIsCalibratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCalibrated', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> sortByRestingHR() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restingHR', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> sortByRestingHRDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restingHR', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> sortByRmssdBaseline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rmssdBaseline', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      sortByRmssdBaselineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rmssdBaseline', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> sortBySdnnBaseline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sdnnBaseline', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      sortBySdnnBaselineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sdnnBaseline', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> sortBySessionCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionCount', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      sortBySessionCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionCount', Sort.desc);
    });
  }
}

extension UserBaselineQuerySortThenBy
    on QueryBuilder<UserBaseline, UserBaseline, QSortThenBy> {
  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      thenByCalibrationEndDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calibrationEndDate', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      thenByCalibrationEndDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calibrationEndDate', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      thenByCalibrationStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calibrationStartDate', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      thenByCalibrationStartDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calibrationStartDate', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> thenByIsCalibrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCalibrated', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      thenByIsCalibratedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isCalibrated', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> thenByRestingHR() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restingHR', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> thenByRestingHRDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restingHR', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> thenByRmssdBaseline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rmssdBaseline', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      thenByRmssdBaselineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rmssdBaseline', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> thenBySdnnBaseline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sdnnBaseline', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      thenBySdnnBaselineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sdnnBaseline', Sort.desc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy> thenBySessionCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionCount', Sort.asc);
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QAfterSortBy>
      thenBySessionCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionCount', Sort.desc);
    });
  }
}

extension UserBaselineQueryWhereDistinct
    on QueryBuilder<UserBaseline, UserBaseline, QDistinct> {
  QueryBuilder<UserBaseline, UserBaseline, QDistinct>
      distinctByCalibrationEndDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'calibrationEndDate');
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QDistinct>
      distinctByCalibrationStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'calibrationStartDate');
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QDistinct> distinctByIsCalibrated() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isCalibrated');
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QDistinct> distinctByRestingHR() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'restingHR');
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QDistinct>
      distinctByRmssdBaseline() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rmssdBaseline');
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QDistinct> distinctBySdnnBaseline() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sdnnBaseline');
    });
  }

  QueryBuilder<UserBaseline, UserBaseline, QDistinct> distinctBySessionCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sessionCount');
    });
  }
}

extension UserBaselineQueryProperty
    on QueryBuilder<UserBaseline, UserBaseline, QQueryProperty> {
  QueryBuilder<UserBaseline, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<UserBaseline, DateTime, QQueryOperations>
      calibrationEndDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'calibrationEndDate');
    });
  }

  QueryBuilder<UserBaseline, DateTime, QQueryOperations>
      calibrationStartDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'calibrationStartDate');
    });
  }

  QueryBuilder<UserBaseline, bool, QQueryOperations> isCalibratedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isCalibrated');
    });
  }

  QueryBuilder<UserBaseline, double, QQueryOperations> restingHRProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'restingHR');
    });
  }

  QueryBuilder<UserBaseline, double, QQueryOperations> rmssdBaselineProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rmssdBaseline');
    });
  }

  QueryBuilder<UserBaseline, double, QQueryOperations> sdnnBaselineProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sdnnBaseline');
    });
  }

  QueryBuilder<UserBaseline, int, QQueryOperations> sessionCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sessionCount');
    });
  }
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'breathing_session.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetBreathingSessionCollection on Isar {
  IsarCollection<BreathingSession> get breathingSessions => this.collection();
}

const BreathingSessionSchema = CollectionSchema(
  name: r'BreathingSession',
  id: -3763888514970639129,
  properties: {
    r'averageCoherence': PropertySchema(
      id: 0,
      name: r'averageCoherence',
      type: IsarType.double,
    ),
    r'coherenceTrend': PropertySchema(
      id: 1,
      name: r'coherenceTrend',
      type: IsarType.doubleList,
    ),
    r'durationSeconds': PropertySchema(
      id: 2,
      name: r'durationSeconds',
      type: IsarType.long,
    ),
    r'endingCoherence': PropertySchema(
      id: 3,
      name: r'endingCoherence',
      type: IsarType.double,
    ),
    r'startingCoherence': PropertySchema(
      id: 4,
      name: r'startingCoherence',
      type: IsarType.double,
    ),
    r'timestamp': PropertySchema(
      id: 5,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _breathingSessionEstimateSize,
  serialize: _breathingSessionSerialize,
  deserialize: _breathingSessionDeserialize,
  deserializeProp: _breathingSessionDeserializeProp,
  idName: r'id',
  indexes: {
    r'timestamp': IndexSchema(
      id: 1852253767416892198,
      name: r'timestamp',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'timestamp',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _breathingSessionGetId,
  getLinks: _breathingSessionGetLinks,
  attach: _breathingSessionAttach,
  version: '3.1.0+1',
);

int _breathingSessionEstimateSize(
  BreathingSession object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.coherenceTrend.length * 8;
  return bytesCount;
}

void _breathingSessionSerialize(
  BreathingSession object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.averageCoherence);
  writer.writeDoubleList(offsets[1], object.coherenceTrend);
  writer.writeLong(offsets[2], object.durationSeconds);
  writer.writeDouble(offsets[3], object.endingCoherence);
  writer.writeDouble(offsets[4], object.startingCoherence);
  writer.writeDateTime(offsets[5], object.timestamp);
}

BreathingSession _breathingSessionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = BreathingSession();
  object.averageCoherence = reader.readDouble(offsets[0]);
  object.coherenceTrend = reader.readDoubleList(offsets[1]) ?? [];
  object.durationSeconds = reader.readLong(offsets[2]);
  object.endingCoherence = reader.readDouble(offsets[3]);
  object.id = id;
  object.startingCoherence = reader.readDouble(offsets[4]);
  object.timestamp = reader.readDateTime(offsets[5]);
  return object;
}

P _breathingSessionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDouble(offset)) as P;
    case 1:
      return (reader.readDoubleList(offset) ?? []) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    case 4:
      return (reader.readDouble(offset)) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _breathingSessionGetId(BreathingSession object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _breathingSessionGetLinks(BreathingSession object) {
  return [];
}

void _breathingSessionAttach(
    IsarCollection<dynamic> col, Id id, BreathingSession object) {
  object.id = id;
}

extension BreathingSessionQueryWhereSort
    on QueryBuilder<BreathingSession, BreathingSession, QWhere> {
  QueryBuilder<BreathingSession, BreathingSession, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhere> anyTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'timestamp'),
      );
    });
  }
}

extension BreathingSessionQueryWhere
    on QueryBuilder<BreathingSession, BreathingSession, QWhereClause> {
  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause>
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

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause> idBetween(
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

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause>
      timestampEqualTo(DateTime timestamp) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'timestamp',
        value: [timestamp],
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause>
      timestampNotEqualTo(DateTime timestamp) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestamp',
              lower: [],
              upper: [timestamp],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestamp',
              lower: [timestamp],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestamp',
              lower: [timestamp],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestamp',
              lower: [],
              upper: [timestamp],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause>
      timestampGreaterThan(
    DateTime timestamp, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timestamp',
        lower: [timestamp],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause>
      timestampLessThan(
    DateTime timestamp, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timestamp',
        lower: [],
        upper: [timestamp],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterWhereClause>
      timestampBetween(
    DateTime lowerTimestamp,
    DateTime upperTimestamp, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timestamp',
        lower: [lowerTimestamp],
        includeLower: includeLower,
        upper: [upperTimestamp],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension BreathingSessionQueryFilter
    on QueryBuilder<BreathingSession, BreathingSession, QFilterCondition> {
  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      averageCoherenceEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'averageCoherence',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      averageCoherenceGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'averageCoherence',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      averageCoherenceLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'averageCoherence',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      averageCoherenceBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'averageCoherence',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendElementEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'coherenceTrend',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendElementGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'coherenceTrend',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendElementLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'coherenceTrend',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendElementBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'coherenceTrend',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'coherenceTrend',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'coherenceTrend',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'coherenceTrend',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'coherenceTrend',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'coherenceTrend',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      coherenceTrendLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'coherenceTrend',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      durationSecondsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'durationSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      durationSecondsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'durationSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      durationSecondsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'durationSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      durationSecondsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'durationSeconds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      endingCoherenceEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'endingCoherence',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      endingCoherenceGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'endingCoherence',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      endingCoherenceLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'endingCoherence',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      endingCoherenceBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'endingCoherence',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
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

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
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

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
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

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      startingCoherenceEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startingCoherence',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      startingCoherenceGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'startingCoherence',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      startingCoherenceLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'startingCoherence',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      startingCoherenceBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'startingCoherence',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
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

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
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

  QueryBuilder<BreathingSession, BreathingSession, QAfterFilterCondition>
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

extension BreathingSessionQueryObject
    on QueryBuilder<BreathingSession, BreathingSession, QFilterCondition> {}

extension BreathingSessionQueryLinks
    on QueryBuilder<BreathingSession, BreathingSession, QFilterCondition> {}

extension BreathingSessionQuerySortBy
    on QueryBuilder<BreathingSession, BreathingSession, QSortBy> {
  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByAverageCoherence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageCoherence', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByAverageCoherenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageCoherence', Sort.desc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.desc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByEndingCoherence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endingCoherence', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByEndingCoherenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endingCoherence', Sort.desc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByStartingCoherence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startingCoherence', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByStartingCoherenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startingCoherence', Sort.desc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension BreathingSessionQuerySortThenBy
    on QueryBuilder<BreathingSession, BreathingSession, QSortThenBy> {
  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByAverageCoherence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageCoherence', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByAverageCoherenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageCoherence', Sort.desc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByDurationSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationSeconds', Sort.desc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByEndingCoherence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endingCoherence', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByEndingCoherenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endingCoherence', Sort.desc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByStartingCoherence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startingCoherence', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByStartingCoherenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startingCoherence', Sort.desc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension BreathingSessionQueryWhereDistinct
    on QueryBuilder<BreathingSession, BreathingSession, QDistinct> {
  QueryBuilder<BreathingSession, BreathingSession, QDistinct>
      distinctByAverageCoherence() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'averageCoherence');
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QDistinct>
      distinctByCoherenceTrend() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'coherenceTrend');
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QDistinct>
      distinctByDurationSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'durationSeconds');
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QDistinct>
      distinctByEndingCoherence() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'endingCoherence');
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QDistinct>
      distinctByStartingCoherence() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startingCoherence');
    });
  }

  QueryBuilder<BreathingSession, BreathingSession, QDistinct>
      distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension BreathingSessionQueryProperty
    on QueryBuilder<BreathingSession, BreathingSession, QQueryProperty> {
  QueryBuilder<BreathingSession, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<BreathingSession, double, QQueryOperations>
      averageCoherenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'averageCoherence');
    });
  }

  QueryBuilder<BreathingSession, List<double>, QQueryOperations>
      coherenceTrendProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'coherenceTrend');
    });
  }

  QueryBuilder<BreathingSession, int, QQueryOperations>
      durationSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'durationSeconds');
    });
  }

  QueryBuilder<BreathingSession, double, QQueryOperations>
      endingCoherenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'endingCoherence');
    });
  }

  QueryBuilder<BreathingSession, double, QQueryOperations>
      startingCoherenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startingCoherence');
    });
  }

  QueryBuilder<BreathingSession, DateTime, QQueryOperations>
      timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

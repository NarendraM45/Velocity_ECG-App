// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connection_quality_log.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetConnectionQualityLogCollection on Isar {
  IsarCollection<ConnectionQualityLog> get connectionQualityLogs =>
      this.collection();
}

const ConnectionQualityLogSchema = CollectionSchema(
  name: r'ConnectionQualityLog',
  id: 4049655035459676566,
  properties: {
    r'jitterMs': PropertySchema(
      id: 0,
      name: r'jitterMs',
      type: IsarType.double,
    ),
    r'latencyMs': PropertySchema(
      id: 1,
      name: r'latencyMs',
      type: IsarType.double,
    ),
    r'packetLossPercent': PropertySchema(
      id: 2,
      name: r'packetLossPercent',
      type: IsarType.double,
    ),
    r'qualityScore': PropertySchema(
      id: 3,
      name: r'qualityScore',
      type: IsarType.double,
    ),
    r'throughputPerSecond': PropertySchema(
      id: 4,
      name: r'throughputPerSecond',
      type: IsarType.double,
    ),
    r'timestamp': PropertySchema(
      id: 5,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _connectionQualityLogEstimateSize,
  serialize: _connectionQualityLogSerialize,
  deserialize: _connectionQualityLogDeserialize,
  deserializeProp: _connectionQualityLogDeserializeProp,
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
  getId: _connectionQualityLogGetId,
  getLinks: _connectionQualityLogGetLinks,
  attach: _connectionQualityLogAttach,
  version: '3.1.0+1',
);

int _connectionQualityLogEstimateSize(
  ConnectionQualityLog object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _connectionQualityLogSerialize(
  ConnectionQualityLog object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.jitterMs);
  writer.writeDouble(offsets[1], object.latencyMs);
  writer.writeDouble(offsets[2], object.packetLossPercent);
  writer.writeDouble(offsets[3], object.qualityScore);
  writer.writeDouble(offsets[4], object.throughputPerSecond);
  writer.writeDateTime(offsets[5], object.timestamp);
}

ConnectionQualityLog _connectionQualityLogDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ConnectionQualityLog();
  object.id = id;
  object.jitterMs = reader.readDouble(offsets[0]);
  object.latencyMs = reader.readDouble(offsets[1]);
  object.packetLossPercent = reader.readDouble(offsets[2]);
  object.qualityScore = reader.readDouble(offsets[3]);
  object.throughputPerSecond = reader.readDouble(offsets[4]);
  object.timestamp = reader.readDateTime(offsets[5]);
  return object;
}

P _connectionQualityLogDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDouble(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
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

Id _connectionQualityLogGetId(ConnectionQualityLog object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _connectionQualityLogGetLinks(
    ConnectionQualityLog object) {
  return [];
}

void _connectionQualityLogAttach(
    IsarCollection<dynamic> col, Id id, ConnectionQualityLog object) {
  object.id = id;
}

extension ConnectionQualityLogQueryWhereSort
    on QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QWhere> {
  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhere>
      anyTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'timestamp'),
      );
    });
  }
}

extension ConnectionQualityLogQueryWhere
    on QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QWhereClause> {
  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
      timestampEqualTo(DateTime timestamp) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'timestamp',
        value: [timestamp],
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterWhereClause>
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

extension ConnectionQualityLogQueryFilter on QueryBuilder<ConnectionQualityLog,
    ConnectionQualityLog, QFilterCondition> {
  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> idLessThan(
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> idBetween(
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> jitterMsEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'jitterMs',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> jitterMsGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'jitterMs',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> jitterMsLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'jitterMs',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> jitterMsBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'jitterMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> latencyMsEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'latencyMs',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> latencyMsGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'latencyMs',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> latencyMsLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'latencyMs',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> latencyMsBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'latencyMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> packetLossPercentEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'packetLossPercent',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> packetLossPercentGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'packetLossPercent',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> packetLossPercentLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'packetLossPercent',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> packetLossPercentBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'packetLossPercent',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> qualityScoreEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'qualityScore',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> qualityScoreGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'qualityScore',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> qualityScoreLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'qualityScore',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> qualityScoreBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'qualityScore',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> throughputPerSecondEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'throughputPerSecond',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> throughputPerSecondGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'throughputPerSecond',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> throughputPerSecondLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'throughputPerSecond',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> throughputPerSecondBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'throughputPerSecond',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> timestampGreaterThan(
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> timestampLessThan(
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

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog,
      QAfterFilterCondition> timestampBetween(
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

extension ConnectionQualityLogQueryObject on QueryBuilder<ConnectionQualityLog,
    ConnectionQualityLog, QFilterCondition> {}

extension ConnectionQualityLogQueryLinks on QueryBuilder<ConnectionQualityLog,
    ConnectionQualityLog, QFilterCondition> {}

extension ConnectionQualityLogQuerySortBy
    on QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QSortBy> {
  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByJitterMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jitterMs', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByJitterMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jitterMs', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByLatencyMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'latencyMs', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByLatencyMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'latencyMs', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByPacketLossPercent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packetLossPercent', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByPacketLossPercentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packetLossPercent', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByQualityScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityScore', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByQualityScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityScore', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByThroughputPerSecond() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'throughputPerSecond', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByThroughputPerSecondDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'throughputPerSecond', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension ConnectionQualityLogQuerySortThenBy
    on QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QSortThenBy> {
  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByJitterMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jitterMs', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByJitterMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jitterMs', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByLatencyMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'latencyMs', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByLatencyMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'latencyMs', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByPacketLossPercent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packetLossPercent', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByPacketLossPercentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packetLossPercent', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByQualityScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityScore', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByQualityScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'qualityScore', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByThroughputPerSecond() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'throughputPerSecond', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByThroughputPerSecondDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'throughputPerSecond', Sort.desc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QAfterSortBy>
      thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension ConnectionQualityLogQueryWhereDistinct
    on QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QDistinct> {
  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QDistinct>
      distinctByJitterMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'jitterMs');
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QDistinct>
      distinctByLatencyMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'latencyMs');
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QDistinct>
      distinctByPacketLossPercent() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'packetLossPercent');
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QDistinct>
      distinctByQualityScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'qualityScore');
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QDistinct>
      distinctByThroughputPerSecond() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'throughputPerSecond');
    });
  }

  QueryBuilder<ConnectionQualityLog, ConnectionQualityLog, QDistinct>
      distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension ConnectionQualityLogQueryProperty on QueryBuilder<
    ConnectionQualityLog, ConnectionQualityLog, QQueryProperty> {
  QueryBuilder<ConnectionQualityLog, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ConnectionQualityLog, double, QQueryOperations>
      jitterMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'jitterMs');
    });
  }

  QueryBuilder<ConnectionQualityLog, double, QQueryOperations>
      latencyMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'latencyMs');
    });
  }

  QueryBuilder<ConnectionQualityLog, double, QQueryOperations>
      packetLossPercentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'packetLossPercent');
    });
  }

  QueryBuilder<ConnectionQualityLog, double, QQueryOperations>
      qualityScoreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'qualityScore');
    });
  }

  QueryBuilder<ConnectionQualityLog, double, QQueryOperations>
      throughputPerSecondProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'throughputPerSecond');
    });
  }

  QueryBuilder<ConnectionQualityLog, DateTime, QQueryOperations>
      timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

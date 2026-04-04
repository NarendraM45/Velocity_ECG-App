// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_buffer_frame.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetOfflineBufferFrameCollection on Isar {
  IsarCollection<OfflineBufferFrame> get offlineBufferFrames =>
      this.collection();
}

const OfflineBufferFrameSchema = CollectionSchema(
  name: r'OfflineBufferFrame',
  id: 2039455083736932768,
  properties: {
    r'bpm': PropertySchema(
      id: 0,
      name: r'bpm',
      type: IsarType.long,
    ),
    r'rawPoints': PropertySchema(
      id: 1,
      name: r'rawPoints',
      type: IsarType.doubleList,
    ),
    r'sessionId': PropertySchema(
      id: 2,
      name: r'sessionId',
      type: IsarType.string,
    ),
    r'synced': PropertySchema(
      id: 3,
      name: r'synced',
      type: IsarType.bool,
    ),
    r'timestampMs': PropertySchema(
      id: 4,
      name: r'timestampMs',
      type: IsarType.long,
    )
  },
  estimateSize: _offlineBufferFrameEstimateSize,
  serialize: _offlineBufferFrameSerialize,
  deserialize: _offlineBufferFrameDeserialize,
  deserializeProp: _offlineBufferFrameDeserializeProp,
  idName: r'id',
  indexes: {
    r'sessionId': IndexSchema(
      id: 6949518585047923839,
      name: r'sessionId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'sessionId',
          type: IndexType.value,
          caseSensitive: true,
        )
      ],
    ),
    r'timestampMs': IndexSchema(
      id: -1672631967678536377,
      name: r'timestampMs',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'timestampMs',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _offlineBufferFrameGetId,
  getLinks: _offlineBufferFrameGetLinks,
  attach: _offlineBufferFrameAttach,
  version: '3.1.0+1',
);

int _offlineBufferFrameEstimateSize(
  OfflineBufferFrame object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.rawPoints.length * 8;
  bytesCount += 3 + object.sessionId.length * 3;
  return bytesCount;
}

void _offlineBufferFrameSerialize(
  OfflineBufferFrame object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.bpm);
  writer.writeDoubleList(offsets[1], object.rawPoints);
  writer.writeString(offsets[2], object.sessionId);
  writer.writeBool(offsets[3], object.synced);
  writer.writeLong(offsets[4], object.timestampMs);
}

OfflineBufferFrame _offlineBufferFrameDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = OfflineBufferFrame();
  object.bpm = reader.readLong(offsets[0]);
  object.id = id;
  object.rawPoints = reader.readDoubleList(offsets[1]) ?? [];
  object.sessionId = reader.readString(offsets[2]);
  object.synced = reader.readBool(offsets[3]);
  object.timestampMs = reader.readLong(offsets[4]);
  return object;
}

P _offlineBufferFrameDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readDoubleList(offset) ?? []) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _offlineBufferFrameGetId(OfflineBufferFrame object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _offlineBufferFrameGetLinks(
    OfflineBufferFrame object) {
  return [];
}

void _offlineBufferFrameAttach(
    IsarCollection<dynamic> col, Id id, OfflineBufferFrame object) {
  object.id = id;
}

extension OfflineBufferFrameQueryWhereSort
    on QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QWhere> {
  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhere>
      anySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'sessionId'),
      );
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhere>
      anyTimestampMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'timestampMs'),
      );
    });
  }
}

extension OfflineBufferFrameQueryWhere
    on QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QWhereClause> {
  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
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

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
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

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      sessionIdEqualTo(String sessionId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sessionId',
        value: [sessionId],
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      sessionIdNotEqualTo(String sessionId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [],
              upper: [sessionId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [sessionId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [sessionId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [],
              upper: [sessionId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      sessionIdGreaterThan(
    String sessionId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'sessionId',
        lower: [sessionId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      sessionIdLessThan(
    String sessionId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'sessionId',
        lower: [],
        upper: [sessionId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      sessionIdBetween(
    String lowerSessionId,
    String upperSessionId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'sessionId',
        lower: [lowerSessionId],
        includeLower: includeLower,
        upper: [upperSessionId],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      sessionIdStartsWith(String SessionIdPrefix) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'sessionId',
        lower: [SessionIdPrefix],
        upper: ['$SessionIdPrefix\u{FFFFF}'],
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      sessionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sessionId',
        value: [''],
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      sessionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.lessThan(
              indexName: r'sessionId',
              upper: [''],
            ))
            .addWhereClause(IndexWhereClause.greaterThan(
              indexName: r'sessionId',
              lower: [''],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.greaterThan(
              indexName: r'sessionId',
              lower: [''],
            ))
            .addWhereClause(IndexWhereClause.lessThan(
              indexName: r'sessionId',
              upper: [''],
            ));
      }
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      timestampMsEqualTo(int timestampMs) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'timestampMs',
        value: [timestampMs],
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      timestampMsNotEqualTo(int timestampMs) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestampMs',
              lower: [],
              upper: [timestampMs],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestampMs',
              lower: [timestampMs],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestampMs',
              lower: [timestampMs],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'timestampMs',
              lower: [],
              upper: [timestampMs],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      timestampMsGreaterThan(
    int timestampMs, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timestampMs',
        lower: [timestampMs],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      timestampMsLessThan(
    int timestampMs, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timestampMs',
        lower: [],
        upper: [timestampMs],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterWhereClause>
      timestampMsBetween(
    int lowerTimestampMs,
    int upperTimestampMs, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'timestampMs',
        lower: [lowerTimestampMs],
        includeLower: includeLower,
        upper: [upperTimestampMs],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension OfflineBufferFrameQueryFilter
    on QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QFilterCondition> {
  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      bpmEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'bpm',
        value: value,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      bpmGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'bpm',
        value: value,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      bpmLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'bpm',
        value: value,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      bpmBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'bpm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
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

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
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

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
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

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsElementEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'rawPoints',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsElementGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'rawPoints',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsElementLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'rawPoints',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsElementBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'rawPoints',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawPoints',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawPoints',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawPoints',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawPoints',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawPoints',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      rawPointsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'rawPoints',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sessionId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sessionId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      sessionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      syncedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'synced',
        value: value,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      timestampMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestampMs',
        value: value,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      timestampMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'timestampMs',
        value: value,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      timestampMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'timestampMs',
        value: value,
      ));
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterFilterCondition>
      timestampMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'timestampMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension OfflineBufferFrameQueryObject
    on QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QFilterCondition> {}

extension OfflineBufferFrameQueryLinks
    on QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QFilterCondition> {}

extension OfflineBufferFrameQuerySortBy
    on QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QSortBy> {
  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      sortByBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bpm', Sort.asc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      sortByBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bpm', Sort.desc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      sortBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      sortBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      sortBySynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'synced', Sort.asc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      sortBySyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'synced', Sort.desc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      sortByTimestampMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestampMs', Sort.asc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      sortByTimestampMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestampMs', Sort.desc);
    });
  }
}

extension OfflineBufferFrameQuerySortThenBy
    on QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QSortThenBy> {
  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenByBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bpm', Sort.asc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenByBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bpm', Sort.desc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenBySynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'synced', Sort.asc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenBySyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'synced', Sort.desc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenByTimestampMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestampMs', Sort.asc);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QAfterSortBy>
      thenByTimestampMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestampMs', Sort.desc);
    });
  }
}

extension OfflineBufferFrameQueryWhereDistinct
    on QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QDistinct> {
  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QDistinct>
      distinctByBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bpm');
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QDistinct>
      distinctByRawPoints() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rawPoints');
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QDistinct>
      distinctBySessionId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sessionId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QDistinct>
      distinctBySynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'synced');
    });
  }

  QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QDistinct>
      distinctByTimestampMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestampMs');
    });
  }
}

extension OfflineBufferFrameQueryProperty
    on QueryBuilder<OfflineBufferFrame, OfflineBufferFrame, QQueryProperty> {
  QueryBuilder<OfflineBufferFrame, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<OfflineBufferFrame, int, QQueryOperations> bpmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bpm');
    });
  }

  QueryBuilder<OfflineBufferFrame, List<double>, QQueryOperations>
      rawPointsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rawPoints');
    });
  }

  QueryBuilder<OfflineBufferFrame, String, QQueryOperations>
      sessionIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sessionId');
    });
  }

  QueryBuilder<OfflineBufferFrame, bool, QQueryOperations> syncedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'synced');
    });
  }

  QueryBuilder<OfflineBufferFrame, int, QQueryOperations>
      timestampMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestampMs');
    });
  }
}

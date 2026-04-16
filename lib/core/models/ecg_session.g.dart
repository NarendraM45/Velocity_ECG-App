// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ecg_session.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetEcgSessionCollection on Isar {
  IsarCollection<EcgSession> get ecgSessions => this.collection();
}

const EcgSessionSchema = CollectionSchema(
  name: r'EcgSession',
  id: -8181943603846587583,
  properties: {
    r'averageConnectionQualityScore': PropertySchema(
      id: 0,
      name: r'averageConnectionQualityScore',
      type: IsarType.double,
    ),
    r'avgBpm': PropertySchema(
      id: 1,
      name: r'avgBpm',
      type: IsarType.double,
    ),
    r'avgRmssd': PropertySchema(
      id: 2,
      name: r'avgRmssd',
      type: IsarType.double,
    ),
    r'avgSdnn': PropertySchema(
      id: 3,
      name: r'avgSdnn',
      type: IsarType.double,
    ),
    r'avgStressIndex': PropertySchema(
      id: 4,
      name: r'avgStressIndex',
      type: IsarType.double,
    ),
    r'clinicalNotes': PropertySchema(
      id: 5,
      name: r'clinicalNotes',
      type: IsarType.string,
    ),
    r'deviceId': PropertySchema(
      id: 6,
      name: r'deviceId',
      type: IsarType.string,
    ),
    r'dominantArrhythmia': PropertySchema(
      id: 7,
      name: r'dominantArrhythmia',
      type: IsarType.string,
    ),
    r'endTime': PropertySchema(
      id: 8,
      name: r'endTime',
      type: IsarType.dateTime,
    ),
    r'framesProcessed': PropertySchema(
      id: 9,
      name: r'framesProcessed',
      type: IsarType.long,
    ),
    r'maxBpm': PropertySchema(
      id: 10,
      name: r'maxBpm',
      type: IsarType.double,
    ),
    r'minBpm': PropertySchema(
      id: 11,
      name: r'minBpm',
      type: IsarType.double,
    ),
    r'sampleWaveform': PropertySchema(
      id: 12,
      name: r'sampleWaveform',
      type: IsarType.longList,
    ),
    r'securityCompromised': PropertySchema(
      id: 13,
      name: r'securityCompromised',
      type: IsarType.bool,
    ),
    r'startTime': PropertySchema(
      id: 14,
      name: r'startTime',
      type: IsarType.dateTime,
    ),
    r'totalAnomalies': PropertySchema(
      id: 15,
      name: r'totalAnomalies',
      type: IsarType.long,
    ),
    r'trendlineData': PropertySchema(
      id: 16,
      name: r'trendlineData',
      type: IsarType.doubleList,
    )
  },
  estimateSize: _ecgSessionEstimateSize,
  serialize: _ecgSessionSerialize,
  deserialize: _ecgSessionDeserialize,
  deserializeProp: _ecgSessionDeserializeProp,
  idName: r'id',
  indexes: {
    r'startTime': IndexSchema(
      id: -3870335341264752872,
      name: r'startTime',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'startTime',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _ecgSessionGetId,
  getLinks: _ecgSessionGetLinks,
  attach: _ecgSessionAttach,
  version: '3.1.0+1',
);

int _ecgSessionEstimateSize(
  EcgSession object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.clinicalNotes;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.deviceId.length * 3;
  bytesCount += 3 + object.dominantArrhythmia.length * 3;
  bytesCount += 3 + object.sampleWaveform.length * 8;
  bytesCount += 3 + object.trendlineData.length * 8;
  return bytesCount;
}

void _ecgSessionSerialize(
  EcgSession object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDouble(offsets[0], object.averageConnectionQualityScore);
  writer.writeDouble(offsets[1], object.avgBpm);
  writer.writeDouble(offsets[2], object.avgRmssd);
  writer.writeDouble(offsets[3], object.avgSdnn);
  writer.writeDouble(offsets[4], object.avgStressIndex);
  writer.writeString(offsets[5], object.clinicalNotes);
  writer.writeString(offsets[6], object.deviceId);
  writer.writeString(offsets[7], object.dominantArrhythmia);
  writer.writeDateTime(offsets[8], object.endTime);
  writer.writeLong(offsets[9], object.framesProcessed);
  writer.writeDouble(offsets[10], object.maxBpm);
  writer.writeDouble(offsets[11], object.minBpm);
  writer.writeLongList(offsets[12], object.sampleWaveform);
  writer.writeBool(offsets[13], object.securityCompromised);
  writer.writeDateTime(offsets[14], object.startTime);
  writer.writeLong(offsets[15], object.totalAnomalies);
  writer.writeDoubleList(offsets[16], object.trendlineData);
}

EcgSession _ecgSessionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = EcgSession();
  object.averageConnectionQualityScore = reader.readDouble(offsets[0]);
  object.avgBpm = reader.readDouble(offsets[1]);
  object.avgRmssd = reader.readDouble(offsets[2]);
  object.avgSdnn = reader.readDouble(offsets[3]);
  object.avgStressIndex = reader.readDouble(offsets[4]);
  object.clinicalNotes = reader.readStringOrNull(offsets[5]);
  object.deviceId = reader.readString(offsets[6]);
  object.dominantArrhythmia = reader.readString(offsets[7]);
  object.endTime = reader.readDateTimeOrNull(offsets[8]);
  object.framesProcessed = reader.readLong(offsets[9]);
  object.id = id;
  object.maxBpm = reader.readDouble(offsets[10]);
  object.minBpm = reader.readDouble(offsets[11]);
  object.sampleWaveform = reader.readLongList(offsets[12]) ?? [];
  object.securityCompromised = reader.readBool(offsets[13]);
  object.startTime = reader.readDateTime(offsets[14]);
  object.totalAnomalies = reader.readLong(offsets[15]);
  object.trendlineData = reader.readDoubleList(offsets[16]) ?? [];
  return object;
}

P _ecgSessionDeserializeProp<P>(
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
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    case 8:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readDouble(offset)) as P;
    case 11:
      return (reader.readDouble(offset)) as P;
    case 12:
      return (reader.readLongList(offset) ?? []) as P;
    case 13:
      return (reader.readBool(offset)) as P;
    case 14:
      return (reader.readDateTime(offset)) as P;
    case 15:
      return (reader.readLong(offset)) as P;
    case 16:
      return (reader.readDoubleList(offset) ?? []) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _ecgSessionGetId(EcgSession object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _ecgSessionGetLinks(EcgSession object) {
  return [];
}

void _ecgSessionAttach(IsarCollection<dynamic> col, Id id, EcgSession object) {
  object.id = id;
}

extension EcgSessionQueryWhereSort
    on QueryBuilder<EcgSession, EcgSession, QWhere> {
  QueryBuilder<EcgSession, EcgSession, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterWhere> anyStartTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'startTime'),
      );
    });
  }
}

extension EcgSessionQueryWhere
    on QueryBuilder<EcgSession, EcgSession, QWhereClause> {
  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> idBetween(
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

  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> startTimeEqualTo(
      DateTime startTime) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'startTime',
        value: [startTime],
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> startTimeNotEqualTo(
      DateTime startTime) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'startTime',
              lower: [],
              upper: [startTime],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'startTime',
              lower: [startTime],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'startTime',
              lower: [startTime],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'startTime',
              lower: [],
              upper: [startTime],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> startTimeGreaterThan(
    DateTime startTime, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'startTime',
        lower: [startTime],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> startTimeLessThan(
    DateTime startTime, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'startTime',
        lower: [],
        upper: [startTime],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterWhereClause> startTimeBetween(
    DateTime lowerStartTime,
    DateTime upperStartTime, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'startTime',
        lower: [lowerStartTime],
        includeLower: includeLower,
        upper: [upperStartTime],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension EcgSessionQueryFilter
    on QueryBuilder<EcgSession, EcgSession, QFilterCondition> {
  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      averageConnectionQualityScoreEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'averageConnectionQualityScore',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      averageConnectionQualityScoreGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'averageConnectionQualityScore',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      averageConnectionQualityScoreLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'averageConnectionQualityScore',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      averageConnectionQualityScoreBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'averageConnectionQualityScore',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgBpmEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'avgBpm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgBpmGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'avgBpm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgBpmLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'avgBpm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgBpmBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'avgBpm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgRmssdEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'avgRmssd',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      avgRmssdGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'avgRmssd',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgRmssdLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'avgRmssd',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgRmssdBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'avgRmssd',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgSdnnEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'avgSdnn',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      avgSdnnGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'avgSdnn',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgSdnnLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'avgSdnn',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> avgSdnnBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'avgSdnn',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      avgStressIndexEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'avgStressIndex',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      avgStressIndexGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'avgStressIndex',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      avgStressIndexLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'avgStressIndex',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      avgStressIndexBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'avgStressIndex',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'clinicalNotes',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'clinicalNotes',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clinicalNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'clinicalNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'clinicalNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'clinicalNotes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'clinicalNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'clinicalNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'clinicalNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'clinicalNotes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clinicalNotes',
        value: '',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      clinicalNotesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'clinicalNotes',
        value: '',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> deviceIdEqualTo(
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> deviceIdLessThan(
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> deviceIdBetween(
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> deviceIdEndsWith(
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> deviceIdContains(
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> deviceIdMatches(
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      deviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      deviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dominantArrhythmia',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dominantArrhythmia',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dominantArrhythmia',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dominantArrhythmia',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'dominantArrhythmia',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'dominantArrhythmia',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'dominantArrhythmia',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'dominantArrhythmia',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dominantArrhythmia',
        value: '',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      dominantArrhythmiaIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'dominantArrhythmia',
        value: '',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> endTimeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'endTime',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      endTimeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'endTime',
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> endTimeEqualTo(
      DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'endTime',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      endTimeGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'endTime',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> endTimeLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'endTime',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> endTimeBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'endTime',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      framesProcessedEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'framesProcessed',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      framesProcessedGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'framesProcessed',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      framesProcessedLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'framesProcessed',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      framesProcessedBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'framesProcessed',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> idBetween(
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

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> maxBpmEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'maxBpm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> maxBpmGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'maxBpm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> maxBpmLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'maxBpm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> maxBpmBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'maxBpm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> minBpmEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'minBpm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> minBpmGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'minBpm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> minBpmLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'minBpm',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> minBpmBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'minBpm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sampleWaveform',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sampleWaveform',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sampleWaveform',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sampleWaveform',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleWaveform',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleWaveform',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleWaveform',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleWaveform',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleWaveform',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      sampleWaveformLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'sampleWaveform',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      securityCompromisedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'securityCompromised',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> startTimeEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startTime',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      startTimeGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'startTime',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> startTimeLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'startTime',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition> startTimeBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'startTime',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      totalAnomaliesEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalAnomalies',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      totalAnomaliesGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalAnomalies',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      totalAnomaliesLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalAnomalies',
        value: value,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      totalAnomaliesBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalAnomalies',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataElementEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'trendlineData',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataElementGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'trendlineData',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataElementLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'trendlineData',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataElementBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'trendlineData',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'trendlineData',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'trendlineData',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'trendlineData',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'trendlineData',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'trendlineData',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterFilterCondition>
      trendlineDataLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'trendlineData',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }
}

extension EcgSessionQueryObject
    on QueryBuilder<EcgSession, EcgSession, QFilterCondition> {}

extension EcgSessionQueryLinks
    on QueryBuilder<EcgSession, EcgSession, QFilterCondition> {}

extension EcgSessionQuerySortBy
    on QueryBuilder<EcgSession, EcgSession, QSortBy> {
  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      sortByAverageConnectionQualityScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageConnectionQualityScore', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      sortByAverageConnectionQualityScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageConnectionQualityScore', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByAvgBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgBpm', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByAvgBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgBpm', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByAvgRmssd() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgRmssd', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByAvgRmssdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgRmssd', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByAvgSdnn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgSdnn', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByAvgSdnnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgSdnn', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByAvgStressIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgStressIndex', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      sortByAvgStressIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgStressIndex', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByClinicalNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clinicalNotes', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByClinicalNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clinicalNotes', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      sortByDominantArrhythmia() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dominantArrhythmia', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      sortByDominantArrhythmiaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dominantArrhythmia', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByEndTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTime', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByEndTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTime', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByFramesProcessed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'framesProcessed', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      sortByFramesProcessedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'framesProcessed', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByMaxBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxBpm', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByMaxBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxBpm', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByMinBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minBpm', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByMinBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minBpm', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      sortBySecurityCompromised() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'securityCompromised', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      sortBySecurityCompromisedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'securityCompromised', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByStartTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTime', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByStartTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTime', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> sortByTotalAnomalies() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAnomalies', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      sortByTotalAnomaliesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAnomalies', Sort.desc);
    });
  }
}

extension EcgSessionQuerySortThenBy
    on QueryBuilder<EcgSession, EcgSession, QSortThenBy> {
  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      thenByAverageConnectionQualityScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageConnectionQualityScore', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      thenByAverageConnectionQualityScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'averageConnectionQualityScore', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByAvgBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgBpm', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByAvgBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgBpm', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByAvgRmssd() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgRmssd', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByAvgRmssdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgRmssd', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByAvgSdnn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgSdnn', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByAvgSdnnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgSdnn', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByAvgStressIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgStressIndex', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      thenByAvgStressIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'avgStressIndex', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByClinicalNotes() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clinicalNotes', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByClinicalNotesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clinicalNotes', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      thenByDominantArrhythmia() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dominantArrhythmia', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      thenByDominantArrhythmiaDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dominantArrhythmia', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByEndTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTime', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByEndTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTime', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByFramesProcessed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'framesProcessed', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      thenByFramesProcessedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'framesProcessed', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByMaxBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxBpm', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByMaxBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'maxBpm', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByMinBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minBpm', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByMinBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'minBpm', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      thenBySecurityCompromised() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'securityCompromised', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      thenBySecurityCompromisedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'securityCompromised', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByStartTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTime', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByStartTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startTime', Sort.desc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy> thenByTotalAnomalies() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAnomalies', Sort.asc);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QAfterSortBy>
      thenByTotalAnomaliesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAnomalies', Sort.desc);
    });
  }
}

extension EcgSessionQueryWhereDistinct
    on QueryBuilder<EcgSession, EcgSession, QDistinct> {
  QueryBuilder<EcgSession, EcgSession, QDistinct>
      distinctByAverageConnectionQualityScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'averageConnectionQualityScore');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByAvgBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'avgBpm');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByAvgRmssd() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'avgRmssd');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByAvgSdnn() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'avgSdnn');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByAvgStressIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'avgStressIndex');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByClinicalNotes(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'clinicalNotes',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByDeviceId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByDominantArrhythmia(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dominantArrhythmia',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByEndTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'endTime');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByFramesProcessed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'framesProcessed');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByMaxBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'maxBpm');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByMinBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'minBpm');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctBySampleWaveform() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sampleWaveform');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct>
      distinctBySecurityCompromised() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'securityCompromised');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByStartTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startTime');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByTotalAnomalies() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalAnomalies');
    });
  }

  QueryBuilder<EcgSession, EcgSession, QDistinct> distinctByTrendlineData() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'trendlineData');
    });
  }
}

extension EcgSessionQueryProperty
    on QueryBuilder<EcgSession, EcgSession, QQueryProperty> {
  QueryBuilder<EcgSession, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<EcgSession, double, QQueryOperations>
      averageConnectionQualityScoreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'averageConnectionQualityScore');
    });
  }

  QueryBuilder<EcgSession, double, QQueryOperations> avgBpmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'avgBpm');
    });
  }

  QueryBuilder<EcgSession, double, QQueryOperations> avgRmssdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'avgRmssd');
    });
  }

  QueryBuilder<EcgSession, double, QQueryOperations> avgSdnnProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'avgSdnn');
    });
  }

  QueryBuilder<EcgSession, double, QQueryOperations> avgStressIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'avgStressIndex');
    });
  }

  QueryBuilder<EcgSession, String?, QQueryOperations> clinicalNotesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'clinicalNotes');
    });
  }

  QueryBuilder<EcgSession, String, QQueryOperations> deviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceId');
    });
  }

  QueryBuilder<EcgSession, String, QQueryOperations>
      dominantArrhythmiaProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dominantArrhythmia');
    });
  }

  QueryBuilder<EcgSession, DateTime?, QQueryOperations> endTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'endTime');
    });
  }

  QueryBuilder<EcgSession, int, QQueryOperations> framesProcessedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'framesProcessed');
    });
  }

  QueryBuilder<EcgSession, double, QQueryOperations> maxBpmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'maxBpm');
    });
  }

  QueryBuilder<EcgSession, double, QQueryOperations> minBpmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'minBpm');
    });
  }

  QueryBuilder<EcgSession, List<int>, QQueryOperations>
      sampleWaveformProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sampleWaveform');
    });
  }

  QueryBuilder<EcgSession, bool, QQueryOperations>
      securityCompromisedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'securityCompromised');
    });
  }

  QueryBuilder<EcgSession, DateTime, QQueryOperations> startTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startTime');
    });
  }

  QueryBuilder<EcgSession, int, QQueryOperations> totalAnomaliesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalAnomalies');
    });
  }

  QueryBuilder<EcgSession, List<double>, QQueryOperations>
      trendlineDataProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'trendlineData');
    });
  }
}

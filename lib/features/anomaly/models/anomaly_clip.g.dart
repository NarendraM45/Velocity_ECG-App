// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anomaly_clip.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetAnomalyClipCollection on Isar {
  IsarCollection<AnomalyClip> get anomalyClips => this.collection();
}

const AnomalyClipSchema = CollectionSchema(
  name: r'AnomalyClip',
  id: -6030179631847032773,
  properties: {
    r'anomalyType': PropertySchema(
      id: 0,
      name: r'anomalyType',
      type: IsarType.string,
    ),
    r'ecgData': PropertySchema(
      id: 1,
      name: r'ecgData',
      type: IsarType.doubleList,
    ),
    r'peakBpm': PropertySchema(
      id: 2,
      name: r'peakBpm',
      type: IsarType.long,
    ),
    r'timestamp': PropertySchema(
      id: 3,
      name: r'timestamp',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _anomalyClipEstimateSize,
  serialize: _anomalyClipSerialize,
  deserialize: _anomalyClipDeserialize,
  deserializeProp: _anomalyClipDeserializeProp,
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
  getId: _anomalyClipGetId,
  getLinks: _anomalyClipGetLinks,
  attach: _anomalyClipAttach,
  version: '3.1.0+1',
);

int _anomalyClipEstimateSize(
  AnomalyClip object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.anomalyType.length * 3;
  bytesCount += 3 + object.ecgData.length * 8;
  return bytesCount;
}

void _anomalyClipSerialize(
  AnomalyClip object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.anomalyType);
  writer.writeDoubleList(offsets[1], object.ecgData);
  writer.writeLong(offsets[2], object.peakBpm);
  writer.writeDateTime(offsets[3], object.timestamp);
}

AnomalyClip _anomalyClipDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = AnomalyClip();
  object.anomalyType = reader.readString(offsets[0]);
  object.ecgData = reader.readDoubleList(offsets[1]) ?? [];
  object.id = id;
  object.peakBpm = reader.readLong(offsets[2]);
  object.timestamp = reader.readDateTime(offsets[3]);
  return object;
}

P _anomalyClipDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDoubleList(offset) ?? []) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _anomalyClipGetId(AnomalyClip object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _anomalyClipGetLinks(AnomalyClip object) {
  return [];
}

void _anomalyClipAttach(
    IsarCollection<dynamic> col, Id id, AnomalyClip object) {
  object.id = id;
}

extension AnomalyClipQueryWhereSort
    on QueryBuilder<AnomalyClip, AnomalyClip, QWhere> {
  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhere> anyTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'timestamp'),
      );
    });
  }
}

extension AnomalyClipQueryWhere
    on QueryBuilder<AnomalyClip, AnomalyClip, QWhereClause> {
  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause> idBetween(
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause> timestampEqualTo(
      DateTime timestamp) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'timestamp',
        value: [timestamp],
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause> timestampNotEqualTo(
      DateTime timestamp) {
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause>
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause> timestampLessThan(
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterWhereClause> timestampBetween(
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

extension AnomalyClipQueryFilter
    on QueryBuilder<AnomalyClip, AnomalyClip, QFilterCondition> {
  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'anomalyType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'anomalyType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'anomalyType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'anomalyType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'anomalyType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'anomalyType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'anomalyType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'anomalyType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'anomalyType',
        value: '',
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      anomalyTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'anomalyType',
        value: '',
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataElementEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'ecgData',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataElementGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'ecgData',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataElementLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'ecgData',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataElementBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'ecgData',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ecgData',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ecgData',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ecgData',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ecgData',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ecgData',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      ecgDataLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'ecgData',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition> idBetween(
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition> peakBpmEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'peakBpm',
        value: value,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      peakBpmGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'peakBpm',
        value: value,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition> peakBpmLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'peakBpm',
        value: value,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition> peakBpmBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'peakBpm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
      timestampEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'timestamp',
        value: value,
      ));
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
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

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterFilterCondition>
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

extension AnomalyClipQueryObject
    on QueryBuilder<AnomalyClip, AnomalyClip, QFilterCondition> {}

extension AnomalyClipQueryLinks
    on QueryBuilder<AnomalyClip, AnomalyClip, QFilterCondition> {}

extension AnomalyClipQuerySortBy
    on QueryBuilder<AnomalyClip, AnomalyClip, QSortBy> {
  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> sortByAnomalyType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anomalyType', Sort.asc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> sortByAnomalyTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anomalyType', Sort.desc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> sortByPeakBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peakBpm', Sort.asc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> sortByPeakBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peakBpm', Sort.desc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> sortByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> sortByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension AnomalyClipQuerySortThenBy
    on QueryBuilder<AnomalyClip, AnomalyClip, QSortThenBy> {
  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> thenByAnomalyType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anomalyType', Sort.asc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> thenByAnomalyTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'anomalyType', Sort.desc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> thenByPeakBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peakBpm', Sort.asc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> thenByPeakBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peakBpm', Sort.desc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> thenByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.asc);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QAfterSortBy> thenByTimestampDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'timestamp', Sort.desc);
    });
  }
}

extension AnomalyClipQueryWhereDistinct
    on QueryBuilder<AnomalyClip, AnomalyClip, QDistinct> {
  QueryBuilder<AnomalyClip, AnomalyClip, QDistinct> distinctByAnomalyType(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'anomalyType', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QDistinct> distinctByEcgData() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ecgData');
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QDistinct> distinctByPeakBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'peakBpm');
    });
  }

  QueryBuilder<AnomalyClip, AnomalyClip, QDistinct> distinctByTimestamp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'timestamp');
    });
  }
}

extension AnomalyClipQueryProperty
    on QueryBuilder<AnomalyClip, AnomalyClip, QQueryProperty> {
  QueryBuilder<AnomalyClip, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<AnomalyClip, String, QQueryOperations> anomalyTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'anomalyType');
    });
  }

  QueryBuilder<AnomalyClip, List<double>, QQueryOperations> ecgDataProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ecgData');
    });
  }

  QueryBuilder<AnomalyClip, int, QQueryOperations> peakBpmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'peakBpm');
    });
  }

  QueryBuilder<AnomalyClip, DateTime, QQueryOperations> timestampProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'timestamp');
    });
  }
}

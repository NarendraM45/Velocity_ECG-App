// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_threshold_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetAlertThresholdModelCollection on Isar {
  IsarCollection<AlertThresholdModel> get alertThresholdModels =>
      this.collection();
}

const AlertThresholdModelSchema = CollectionSchema(
  name: r'AlertThresholdModel',
  id: 935239334861943096,
  properties: {
    r'lowerBpm': PropertySchema(
      id: 0,
      name: r'lowerBpm',
      type: IsarType.long,
    ),
    r'notificationsEnabled': PropertySchema(
      id: 1,
      name: r'notificationsEnabled',
      type: IsarType.bool,
    ),
    r'upperBpm': PropertySchema(
      id: 2,
      name: r'upperBpm',
      type: IsarType.long,
    ),
    r'vibrationEnabled': PropertySchema(
      id: 3,
      name: r'vibrationEnabled',
      type: IsarType.bool,
    )
  },
  estimateSize: _alertThresholdModelEstimateSize,
  serialize: _alertThresholdModelSerialize,
  deserialize: _alertThresholdModelDeserialize,
  deserializeProp: _alertThresholdModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _alertThresholdModelGetId,
  getLinks: _alertThresholdModelGetLinks,
  attach: _alertThresholdModelAttach,
  version: '3.1.0+1',
);

int _alertThresholdModelEstimateSize(
  AlertThresholdModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _alertThresholdModelSerialize(
  AlertThresholdModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.lowerBpm);
  writer.writeBool(offsets[1], object.notificationsEnabled);
  writer.writeLong(offsets[2], object.upperBpm);
  writer.writeBool(offsets[3], object.vibrationEnabled);
}

AlertThresholdModel _alertThresholdModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = AlertThresholdModel(
    lowerBpm: reader.readLongOrNull(offsets[0]) ?? 40,
    notificationsEnabled: reader.readBoolOrNull(offsets[1]) ?? true,
    upperBpm: reader.readLongOrNull(offsets[2]) ?? 120,
    vibrationEnabled: reader.readBoolOrNull(offsets[3]) ?? true,
  );
  object.id = id;
  return object;
}

P _alertThresholdModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 40) as P;
    case 1:
      return (reader.readBoolOrNull(offset) ?? true) as P;
    case 2:
      return (reader.readLongOrNull(offset) ?? 120) as P;
    case 3:
      return (reader.readBoolOrNull(offset) ?? true) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _alertThresholdModelGetId(AlertThresholdModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _alertThresholdModelGetLinks(
    AlertThresholdModel object) {
  return [];
}

void _alertThresholdModelAttach(
    IsarCollection<dynamic> col, Id id, AlertThresholdModel object) {
  object.id = id;
}

extension AlertThresholdModelQueryWhereSort
    on QueryBuilder<AlertThresholdModel, AlertThresholdModel, QWhere> {
  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension AlertThresholdModelQueryWhere
    on QueryBuilder<AlertThresholdModel, AlertThresholdModel, QWhereClause> {
  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterWhereClause>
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

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterWhereClause>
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
}

extension AlertThresholdModelQueryFilter on QueryBuilder<AlertThresholdModel,
    AlertThresholdModel, QFilterCondition> {
  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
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

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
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

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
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

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      lowerBpmEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lowerBpm',
        value: value,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      lowerBpmGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lowerBpm',
        value: value,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      lowerBpmLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lowerBpm',
        value: value,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      lowerBpmBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lowerBpm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      notificationsEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'notificationsEnabled',
        value: value,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      upperBpmEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'upperBpm',
        value: value,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      upperBpmGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'upperBpm',
        value: value,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      upperBpmLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'upperBpm',
        value: value,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      upperBpmBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'upperBpm',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterFilterCondition>
      vibrationEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'vibrationEnabled',
        value: value,
      ));
    });
  }
}

extension AlertThresholdModelQueryObject on QueryBuilder<AlertThresholdModel,
    AlertThresholdModel, QFilterCondition> {}

extension AlertThresholdModelQueryLinks on QueryBuilder<AlertThresholdModel,
    AlertThresholdModel, QFilterCondition> {}

extension AlertThresholdModelQuerySortBy
    on QueryBuilder<AlertThresholdModel, AlertThresholdModel, QSortBy> {
  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      sortByLowerBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lowerBpm', Sort.asc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      sortByLowerBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lowerBpm', Sort.desc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      sortByNotificationsEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notificationsEnabled', Sort.asc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      sortByNotificationsEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notificationsEnabled', Sort.desc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      sortByUpperBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'upperBpm', Sort.asc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      sortByUpperBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'upperBpm', Sort.desc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      sortByVibrationEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vibrationEnabled', Sort.asc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      sortByVibrationEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vibrationEnabled', Sort.desc);
    });
  }
}

extension AlertThresholdModelQuerySortThenBy
    on QueryBuilder<AlertThresholdModel, AlertThresholdModel, QSortThenBy> {
  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenByLowerBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lowerBpm', Sort.asc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenByLowerBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lowerBpm', Sort.desc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenByNotificationsEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notificationsEnabled', Sort.asc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenByNotificationsEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notificationsEnabled', Sort.desc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenByUpperBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'upperBpm', Sort.asc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenByUpperBpmDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'upperBpm', Sort.desc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenByVibrationEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vibrationEnabled', Sort.asc);
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QAfterSortBy>
      thenByVibrationEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vibrationEnabled', Sort.desc);
    });
  }
}

extension AlertThresholdModelQueryWhereDistinct
    on QueryBuilder<AlertThresholdModel, AlertThresholdModel, QDistinct> {
  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QDistinct>
      distinctByLowerBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lowerBpm');
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QDistinct>
      distinctByNotificationsEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notificationsEnabled');
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QDistinct>
      distinctByUpperBpm() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'upperBpm');
    });
  }

  QueryBuilder<AlertThresholdModel, AlertThresholdModel, QDistinct>
      distinctByVibrationEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'vibrationEnabled');
    });
  }
}

extension AlertThresholdModelQueryProperty
    on QueryBuilder<AlertThresholdModel, AlertThresholdModel, QQueryProperty> {
  QueryBuilder<AlertThresholdModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<AlertThresholdModel, int, QQueryOperations> lowerBpmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lowerBpm');
    });
  }

  QueryBuilder<AlertThresholdModel, bool, QQueryOperations>
      notificationsEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notificationsEnabled');
    });
  }

  QueryBuilder<AlertThresholdModel, int, QQueryOperations> upperBpmProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'upperBpm');
    });
  }

  QueryBuilder<AlertThresholdModel, bool, QQueryOperations>
      vibrationEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'vibrationEnabled');
    });
  }
}

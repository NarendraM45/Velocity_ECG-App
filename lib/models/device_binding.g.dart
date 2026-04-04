// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_binding.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetDeviceBindingCollection on Isar {
  IsarCollection<DeviceBinding> get deviceBindings => this.collection();
}

const DeviceBindingSchema = CollectionSchema(
  name: r'DeviceBinding',
  id: -5157506968581947344,
  properties: {
    r'attestationSecretBase64': PropertySchema(
      id: 0,
      name: r'attestationSecretBase64',
      type: IsarType.string,
    ),
    r'deviceId': PropertySchema(
      id: 1,
      name: r'deviceId',
      type: IsarType.string,
    ),
    r'displayName': PropertySchema(
      id: 2,
      name: r'displayName',
      type: IsarType.string,
    ),
    r'isProductionEfuseProvisioned': PropertySchema(
      id: 3,
      name: r'isProductionEfuseProvisioned',
      type: IsarType.bool,
    ),
    r'lastAttestedAt': PropertySchema(
      id: 4,
      name: r'lastAttestedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _deviceBindingEstimateSize,
  serialize: _deviceBindingSerialize,
  deserialize: _deviceBindingDeserialize,
  deserializeProp: _deviceBindingDeserializeProp,
  idName: r'id',
  indexes: {
    r'deviceId': IndexSchema(
      id: 4442814072367132509,
      name: r'deviceId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'deviceId',
          type: IndexType.value,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _deviceBindingGetId,
  getLinks: _deviceBindingGetLinks,
  attach: _deviceBindingAttach,
  version: '3.1.0+1',
);

int _deviceBindingEstimateSize(
  DeviceBinding object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.attestationSecretBase64.length * 3;
  bytesCount += 3 + object.deviceId.length * 3;
  bytesCount += 3 + object.displayName.length * 3;
  return bytesCount;
}

void _deviceBindingSerialize(
  DeviceBinding object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.attestationSecretBase64);
  writer.writeString(offsets[1], object.deviceId);
  writer.writeString(offsets[2], object.displayName);
  writer.writeBool(offsets[3], object.isProductionEfuseProvisioned);
  writer.writeDateTime(offsets[4], object.lastAttestedAt);
}

DeviceBinding _deviceBindingDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = DeviceBinding();
  object.attestationSecretBase64 = reader.readString(offsets[0]);
  object.deviceId = reader.readString(offsets[1]);
  object.displayName = reader.readString(offsets[2]);
  object.id = id;
  object.isProductionEfuseProvisioned = reader.readBool(offsets[3]);
  object.lastAttestedAt = reader.readDateTimeOrNull(offsets[4]);
  return object;
}

P _deviceBindingDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _deviceBindingGetId(DeviceBinding object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _deviceBindingGetLinks(DeviceBinding object) {
  return [];
}

void _deviceBindingAttach(
    IsarCollection<dynamic> col, Id id, DeviceBinding object) {
  object.id = id;
}

extension DeviceBindingByIndex on IsarCollection<DeviceBinding> {
  Future<DeviceBinding?> getByDeviceId(String deviceId) {
    return getByIndex(r'deviceId', [deviceId]);
  }

  DeviceBinding? getByDeviceIdSync(String deviceId) {
    return getByIndexSync(r'deviceId', [deviceId]);
  }

  Future<bool> deleteByDeviceId(String deviceId) {
    return deleteByIndex(r'deviceId', [deviceId]);
  }

  bool deleteByDeviceIdSync(String deviceId) {
    return deleteByIndexSync(r'deviceId', [deviceId]);
  }

  Future<List<DeviceBinding?>> getAllByDeviceId(List<String> deviceIdValues) {
    final values = deviceIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'deviceId', values);
  }

  List<DeviceBinding?> getAllByDeviceIdSync(List<String> deviceIdValues) {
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

  Future<Id> putByDeviceId(DeviceBinding object) {
    return putByIndex(r'deviceId', object);
  }

  Id putByDeviceIdSync(DeviceBinding object, {bool saveLinks = true}) {
    return putByIndexSync(r'deviceId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByDeviceId(List<DeviceBinding> objects) {
    return putAllByIndex(r'deviceId', objects);
  }

  List<Id> putAllByDeviceIdSync(List<DeviceBinding> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'deviceId', objects, saveLinks: saveLinks);
  }
}

extension DeviceBindingQueryWhereSort
    on QueryBuilder<DeviceBinding, DeviceBinding, QWhere> {
  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhere> anyDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'deviceId'),
      );
    });
  }
}

extension DeviceBindingQueryWhere
    on QueryBuilder<DeviceBinding, DeviceBinding, QWhereClause> {
  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause> idBetween(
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause> deviceIdEqualTo(
      String deviceId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'deviceId',
        value: [deviceId],
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause>
      deviceIdNotEqualTo(String deviceId) {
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause>
      deviceIdGreaterThan(
    String deviceId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'deviceId',
        lower: [deviceId],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause>
      deviceIdLessThan(
    String deviceId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'deviceId',
        lower: [],
        upper: [deviceId],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause> deviceIdBetween(
    String lowerDeviceId,
    String upperDeviceId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'deviceId',
        lower: [lowerDeviceId],
        includeLower: includeLower,
        upper: [upperDeviceId],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause>
      deviceIdStartsWith(String DeviceIdPrefix) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'deviceId',
        lower: [DeviceIdPrefix],
        upper: ['$DeviceIdPrefix\u{FFFFF}'],
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause>
      deviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'deviceId',
        value: [''],
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterWhereClause>
      deviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.lessThan(
              indexName: r'deviceId',
              upper: [''],
            ))
            .addWhereClause(IndexWhereClause.greaterThan(
              indexName: r'deviceId',
              lower: [''],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.greaterThan(
              indexName: r'deviceId',
              lower: [''],
            ))
            .addWhereClause(IndexWhereClause.lessThan(
              indexName: r'deviceId',
              upper: [''],
            ));
      }
    });
  }
}

extension DeviceBindingQueryFilter
    on QueryBuilder<DeviceBinding, DeviceBinding, QFilterCondition> {
  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64EqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'attestationSecretBase64',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64GreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'attestationSecretBase64',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64LessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'attestationSecretBase64',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64Between(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'attestationSecretBase64',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64StartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'attestationSecretBase64',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64EndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'attestationSecretBase64',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64Contains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'attestationSecretBase64',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64Matches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'attestationSecretBase64',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64IsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'attestationSecretBase64',
        value: '',
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      attestationSecretBase64IsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'attestationSecretBase64',
        value: '',
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      deviceIdEqualTo(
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      deviceIdLessThan(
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      deviceIdBetween(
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      deviceIdEndsWith(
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      deviceIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deviceId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      deviceIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deviceId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      deviceIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      deviceIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deviceId',
        value: '',
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'displayName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'displayName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'displayName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'displayName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'displayName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'displayName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'displayName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'displayName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'displayName',
        value: '',
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      displayNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'displayName',
        value: '',
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition> idBetween(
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

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      isProductionEfuseProvisionedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isProductionEfuseProvisioned',
        value: value,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      lastAttestedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastAttestedAt',
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      lastAttestedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastAttestedAt',
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      lastAttestedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastAttestedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      lastAttestedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastAttestedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      lastAttestedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastAttestedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterFilterCondition>
      lastAttestedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastAttestedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension DeviceBindingQueryObject
    on QueryBuilder<DeviceBinding, DeviceBinding, QFilterCondition> {}

extension DeviceBindingQueryLinks
    on QueryBuilder<DeviceBinding, DeviceBinding, QFilterCondition> {}

extension DeviceBindingQuerySortBy
    on QueryBuilder<DeviceBinding, DeviceBinding, QSortBy> {
  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      sortByAttestationSecretBase64() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attestationSecretBase64', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      sortByAttestationSecretBase64Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attestationSecretBase64', Sort.desc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy> sortByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      sortByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy> sortByDisplayName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'displayName', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      sortByDisplayNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'displayName', Sort.desc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      sortByIsProductionEfuseProvisioned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isProductionEfuseProvisioned', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      sortByIsProductionEfuseProvisionedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isProductionEfuseProvisioned', Sort.desc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      sortByLastAttestedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastAttestedAt', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      sortByLastAttestedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastAttestedAt', Sort.desc);
    });
  }
}

extension DeviceBindingQuerySortThenBy
    on QueryBuilder<DeviceBinding, DeviceBinding, QSortThenBy> {
  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      thenByAttestationSecretBase64() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attestationSecretBase64', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      thenByAttestationSecretBase64Desc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'attestationSecretBase64', Sort.desc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy> thenByDeviceId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      thenByDeviceIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceId', Sort.desc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy> thenByDisplayName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'displayName', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      thenByDisplayNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'displayName', Sort.desc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      thenByIsProductionEfuseProvisioned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isProductionEfuseProvisioned', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      thenByIsProductionEfuseProvisionedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isProductionEfuseProvisioned', Sort.desc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      thenByLastAttestedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastAttestedAt', Sort.asc);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QAfterSortBy>
      thenByLastAttestedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastAttestedAt', Sort.desc);
    });
  }
}

extension DeviceBindingQueryWhereDistinct
    on QueryBuilder<DeviceBinding, DeviceBinding, QDistinct> {
  QueryBuilder<DeviceBinding, DeviceBinding, QDistinct>
      distinctByAttestationSecretBase64({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'attestationSecretBase64',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QDistinct> distinctByDeviceId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QDistinct> distinctByDisplayName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'displayName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QDistinct>
      distinctByIsProductionEfuseProvisioned() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isProductionEfuseProvisioned');
    });
  }

  QueryBuilder<DeviceBinding, DeviceBinding, QDistinct>
      distinctByLastAttestedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastAttestedAt');
    });
  }
}

extension DeviceBindingQueryProperty
    on QueryBuilder<DeviceBinding, DeviceBinding, QQueryProperty> {
  QueryBuilder<DeviceBinding, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<DeviceBinding, String, QQueryOperations>
      attestationSecretBase64Property() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'attestationSecretBase64');
    });
  }

  QueryBuilder<DeviceBinding, String, QQueryOperations> deviceIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceId');
    });
  }

  QueryBuilder<DeviceBinding, String, QQueryOperations> displayNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'displayName');
    });
  }

  QueryBuilder<DeviceBinding, bool, QQueryOperations>
      isProductionEfuseProvisionedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isProductionEfuseProvisioned');
    });
  }

  QueryBuilder<DeviceBinding, DateTime?, QQueryOperations>
      lastAttestedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastAttestedAt');
    });
  }
}

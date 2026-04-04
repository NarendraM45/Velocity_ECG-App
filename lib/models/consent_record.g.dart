// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'consent_record.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetConsentRecordCollection on Isar {
  IsarCollection<ConsentRecord> get consentRecords => this.collection();
}

const ConsentRecordSchema = CollectionSchema(
  name: r'ConsentRecord',
  id: 6375593322555024416,
  properties: {
    r'consentGivenAt': PropertySchema(
      id: 0,
      name: r'consentGivenAt',
      type: IsarType.dateTime,
    ),
    r'consentVersion': PropertySchema(
      id: 1,
      name: r'consentVersion',
      type: IsarType.string,
    ),
    r'dataUsageAgreed': PropertySchema(
      id: 2,
      name: r'dataUsageAgreed',
      type: IsarType.bool,
    ),
    r'researchSharingAgreed': PropertySchema(
      id: 3,
      name: r'researchSharingAgreed',
      type: IsarType.bool,
    ),
    r'userPhone': PropertySchema(
      id: 4,
      name: r'userPhone',
      type: IsarType.string,
    )
  },
  estimateSize: _consentRecordEstimateSize,
  serialize: _consentRecordSerialize,
  deserialize: _consentRecordDeserialize,
  deserializeProp: _consentRecordDeserializeProp,
  idName: r'id',
  indexes: {
    r'consentGivenAt': IndexSchema(
      id: 1087317577810023400,
      name: r'consentGivenAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'consentGivenAt',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _consentRecordGetId,
  getLinks: _consentRecordGetLinks,
  attach: _consentRecordAttach,
  version: '3.1.0+1',
);

int _consentRecordEstimateSize(
  ConsentRecord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.consentVersion.length * 3;
  bytesCount += 3 + object.userPhone.length * 3;
  return bytesCount;
}

void _consentRecordSerialize(
  ConsentRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.consentGivenAt);
  writer.writeString(offsets[1], object.consentVersion);
  writer.writeBool(offsets[2], object.dataUsageAgreed);
  writer.writeBool(offsets[3], object.researchSharingAgreed);
  writer.writeString(offsets[4], object.userPhone);
}

ConsentRecord _consentRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ConsentRecord();
  object.consentGivenAt = reader.readDateTime(offsets[0]);
  object.consentVersion = reader.readString(offsets[1]);
  object.dataUsageAgreed = reader.readBool(offsets[2]);
  object.id = id;
  object.researchSharingAgreed = reader.readBool(offsets[3]);
  object.userPhone = reader.readString(offsets[4]);
  return object;
}

P _consentRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _consentRecordGetId(ConsentRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _consentRecordGetLinks(ConsentRecord object) {
  return [];
}

void _consentRecordAttach(
    IsarCollection<dynamic> col, Id id, ConsentRecord object) {
  object.id = id;
}

extension ConsentRecordQueryWhereSort
    on QueryBuilder<ConsentRecord, ConsentRecord, QWhere> {
  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhere> anyConsentGivenAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'consentGivenAt'),
      );
    });
  }
}

extension ConsentRecordQueryWhere
    on QueryBuilder<ConsentRecord, ConsentRecord, QWhereClause> {
  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause> idBetween(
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

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause>
      consentGivenAtEqualTo(DateTime consentGivenAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'consentGivenAt',
        value: [consentGivenAt],
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause>
      consentGivenAtNotEqualTo(DateTime consentGivenAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'consentGivenAt',
              lower: [],
              upper: [consentGivenAt],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'consentGivenAt',
              lower: [consentGivenAt],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'consentGivenAt',
              lower: [consentGivenAt],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'consentGivenAt',
              lower: [],
              upper: [consentGivenAt],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause>
      consentGivenAtGreaterThan(
    DateTime consentGivenAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'consentGivenAt',
        lower: [consentGivenAt],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause>
      consentGivenAtLessThan(
    DateTime consentGivenAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'consentGivenAt',
        lower: [],
        upper: [consentGivenAt],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterWhereClause>
      consentGivenAtBetween(
    DateTime lowerConsentGivenAt,
    DateTime upperConsentGivenAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'consentGivenAt',
        lower: [lowerConsentGivenAt],
        includeLower: includeLower,
        upper: [upperConsentGivenAt],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ConsentRecordQueryFilter
    on QueryBuilder<ConsentRecord, ConsentRecord, QFilterCondition> {
  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentGivenAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'consentGivenAt',
        value: value,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentGivenAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'consentGivenAt',
        value: value,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentGivenAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'consentGivenAt',
        value: value,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentGivenAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'consentGivenAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'consentVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'consentVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'consentVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'consentVersion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'consentVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'consentVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'consentVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'consentVersion',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'consentVersion',
        value: '',
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      consentVersionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'consentVersion',
        value: '',
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      dataUsageAgreedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dataUsageAgreed',
        value: value,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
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

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition> idBetween(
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

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      researchSharingAgreedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'researchSharingAgreed',
        value: value,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'userPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'userPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'userPhone',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'userPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'userPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'userPhone',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'userPhone',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userPhone',
        value: '',
      ));
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterFilterCondition>
      userPhoneIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'userPhone',
        value: '',
      ));
    });
  }
}

extension ConsentRecordQueryObject
    on QueryBuilder<ConsentRecord, ConsentRecord, QFilterCondition> {}

extension ConsentRecordQueryLinks
    on QueryBuilder<ConsentRecord, ConsentRecord, QFilterCondition> {}

extension ConsentRecordQuerySortBy
    on QueryBuilder<ConsentRecord, ConsentRecord, QSortBy> {
  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      sortByConsentGivenAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consentGivenAt', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      sortByConsentGivenAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consentGivenAt', Sort.desc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      sortByConsentVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consentVersion', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      sortByConsentVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consentVersion', Sort.desc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      sortByDataUsageAgreed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataUsageAgreed', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      sortByDataUsageAgreedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataUsageAgreed', Sort.desc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      sortByResearchSharingAgreed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'researchSharingAgreed', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      sortByResearchSharingAgreedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'researchSharingAgreed', Sort.desc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy> sortByUserPhone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userPhone', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      sortByUserPhoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userPhone', Sort.desc);
    });
  }
}

extension ConsentRecordQuerySortThenBy
    on QueryBuilder<ConsentRecord, ConsentRecord, QSortThenBy> {
  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      thenByConsentGivenAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consentGivenAt', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      thenByConsentGivenAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consentGivenAt', Sort.desc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      thenByConsentVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consentVersion', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      thenByConsentVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'consentVersion', Sort.desc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      thenByDataUsageAgreed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataUsageAgreed', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      thenByDataUsageAgreedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dataUsageAgreed', Sort.desc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      thenByResearchSharingAgreed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'researchSharingAgreed', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      thenByResearchSharingAgreedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'researchSharingAgreed', Sort.desc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy> thenByUserPhone() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userPhone', Sort.asc);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QAfterSortBy>
      thenByUserPhoneDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userPhone', Sort.desc);
    });
  }
}

extension ConsentRecordQueryWhereDistinct
    on QueryBuilder<ConsentRecord, ConsentRecord, QDistinct> {
  QueryBuilder<ConsentRecord, ConsentRecord, QDistinct>
      distinctByConsentGivenAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'consentGivenAt');
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QDistinct>
      distinctByConsentVersion({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'consentVersion',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QDistinct>
      distinctByDataUsageAgreed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dataUsageAgreed');
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QDistinct>
      distinctByResearchSharingAgreed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'researchSharingAgreed');
    });
  }

  QueryBuilder<ConsentRecord, ConsentRecord, QDistinct> distinctByUserPhone(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userPhone', caseSensitive: caseSensitive);
    });
  }
}

extension ConsentRecordQueryProperty
    on QueryBuilder<ConsentRecord, ConsentRecord, QQueryProperty> {
  QueryBuilder<ConsentRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ConsentRecord, DateTime, QQueryOperations>
      consentGivenAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'consentGivenAt');
    });
  }

  QueryBuilder<ConsentRecord, String, QQueryOperations>
      consentVersionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'consentVersion');
    });
  }

  QueryBuilder<ConsentRecord, bool, QQueryOperations>
      dataUsageAgreedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dataUsageAgreed');
    });
  }

  QueryBuilder<ConsentRecord, bool, QQueryOperations>
      researchSharingAgreedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'researchSharingAgreed');
    });
  }

  QueryBuilder<ConsentRecord, String, QQueryOperations> userPhoneProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userPhone');
    });
  }
}

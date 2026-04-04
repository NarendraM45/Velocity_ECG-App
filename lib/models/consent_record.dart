import 'package:isar/isar.dart';

part 'consent_record.g.dart';

@collection
class ConsentRecord {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late DateTime consentGivenAt;

  late String consentVersion;
  late String userPhone;
  bool dataUsageAgreed = false;
  bool researchSharingAgreed = false;
}

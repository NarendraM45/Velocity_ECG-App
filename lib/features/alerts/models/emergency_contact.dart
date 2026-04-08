// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'emergency_contact.g.dart';

@collection
class EmergencyContact {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String name;

  @Index(type: IndexType.value)
  late String phone;

  @Index(type: IndexType.value)
  late DateTime createdAt;

  bool isPrimary = false;
}


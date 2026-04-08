// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:isar/isar.dart';

part 'security_audit_log.g.dart';

enum SecuritySeverity { info, warn, critical }

@collection
class SecurityAuditLog {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late DateTime timestamp;

  @Index(type: IndexType.value)
  late String eventType;

  @enumerated
  late SecuritySeverity severity;
  late String description;
  String metadata = '{}';
}

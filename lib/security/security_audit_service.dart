// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/storage_service.dart';
import '../models/security_audit_log.dart';

class SecurityAuditService {
  SecurityAuditService(this.ref);

  final Ref ref;

  Future<void> log({
    required String eventType,
    required SecuritySeverity severity,
    required String description,
    Map<String, dynamic>? metadata,
  }) {
    final entry = SecurityAuditLog()
      ..timestamp = DateTime.now().toUtc()
      ..eventType = eventType
      ..severity = severity
      ..description = description
      ..metadata = jsonEncode(metadata ?? <String, dynamic>{});
    return ref.read(storageServiceProvider).saveSecurityAuditLog(entry);
  }
}

final securityAuditServiceProvider = Provider<SecurityAuditService>((ref) {
  return SecurityAuditService(ref);
});

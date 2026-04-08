// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../models/ecg_session.dart';
import '../../features/anomaly/models/anomaly_clip.dart';
import '../../models/connection_quality_log.dart';
import '../../models/consent_record.dart';
import '../../models/device_binding.dart';
import '../../models/offline_buffer_frame.dart';
import '../../models/security_audit_log.dart';
import '../../models/user_baseline.dart';

// 1. The root database instance provider. Initialized synchronously in main.dart
final isarProvider = Provider<Isar>(
  (ref) => throw UnimplementedError("isar initialized in main.dart"),
);

// 2. The service wrapper for clean architecture
class StorageService {
  final Isar isar;

  StorageService(this.isar);

  Future<void> saveSession(EcgSession session) async {
    await isar.writeTxn(() async {
      await isar.ecgSessions.put(session);
    });
  }

  Future<void> deleteSession(Id id) async {
    await isar.writeTxn(() async {
      await isar.ecgSessions.delete(id);
    });
  }

  Future<EcgSession?> getSessionById(Id id) {
    return isar.ecgSessions.get(id);
  }

  Future<List<EcgSession>> getAllSessions() async {
    return isar.ecgSessions.where().sortByStartTimeDesc().findAll();
  }

  Future<List<EcgSession>> getSessionsInRange(DateTime from, DateTime to) {
    return isar.ecgSessions
        .filter()
        .startTimeBetween(from, to)
        .sortByStartTime()
        .findAll();
  }

  Future<int> getSessionCount() {
    return isar.ecgSessions.count();
  }

  Future<List<AnomalyClip>> getAllAnomalyClips() async {
    return isar.anomalyClips.where().sortByTimestampDesc().findAll();
  }

  Future<void> saveSecurityAuditLog(SecurityAuditLog log) async {
    await isar.writeTxn(() async {
      await isar.securityAuditLogs.put(log);
    });
  }

  Future<List<SecurityAuditLog>> getSecurityAuditLogs({
    SecuritySeverity? severity,
    String? eventType,
  }) async {
    final logs = await isar.securityAuditLogs
        .where()
        .sortByTimestampDesc()
        .findAll();
    return logs.where((log) {
      final severityMatches = severity == null || log.severity == severity;
      final eventMatches =
          eventType == null || eventType.isEmpty || log.eventType == eventType;
      return severityMatches && eventMatches;
    }).toList();
  }

  Future<void> saveConnectionQualityLog(ConnectionQualityLog log) async {
    await isar.writeTxn(() async {
      await isar.connectionQualityLogs.put(log);
    });
  }

  Future<List<ConnectionQualityLog>> getConnectionQualityLogsInRange(
    DateTime from,
    DateTime to,
  ) {
    return isar.connectionQualityLogs
        .filter()
        .timestampBetween(from, to)
        .sortByTimestamp()
        .findAll();
  }

  Future<UserBaseline?> getUserBaseline() {
    return isar.userBaselines.where().findFirst();
  }

  Future<void> saveUserBaseline(UserBaseline baseline) async {
    await isar.writeTxn(() async {
      await isar.userBaselines.clear();
      await isar.userBaselines.put(baseline);
    });
  }

  Future<void> clearUserBaseline() async {
    await isar.writeTxn(() async {
      await isar.userBaselines.clear();
    });
  }

  Future<ConsentRecord?> getConsentRecord() {
    return isar.consentRecords.where().sortByConsentGivenAtDesc().findFirst();
  }

  Future<void> saveConsentRecord(ConsentRecord record) async {
    await isar.writeTxn(() async {
      await isar.consentRecords.put(record);
    });
  }

  Future<DeviceBinding?> getDeviceBinding({String? deviceId}) async {
    final bindings = await isar.deviceBindings.where().findAll();
    if (deviceId != null) {
      for (final binding in bindings) {
        if (binding.deviceId == deviceId) {
          return binding;
        }
      }
      return null;
    }
    return bindings.isEmpty ? null : bindings.first;
  }

  Future<void> saveDeviceBinding(DeviceBinding binding) async {
    await isar.writeTxn(() async {
      await isar.deviceBindings.put(binding);
    });
  }

  Future<void> clearDeviceBinding() async {
    await isar.writeTxn(() async {
      await isar.deviceBindings.clear();
    });
  }

  Future<void> saveOfflineBufferFrame(OfflineBufferFrame frame) async {
    await isar.writeTxn(() async {
      await isar.offlineBufferFrames.put(frame);
    });
  }

  Future<List<OfflineBufferFrame>> getUnsyncedOfflineFrames({
    String? sessionId,
    int limit = 50,
  }) async {
    final frames = await isar.offlineBufferFrames
        .where()
        .sortByTimestampMs()
        .findAll();
    return frames
        .where(
          (frame) =>
              !frame.synced &&
              (sessionId == null ||
                  sessionId.isEmpty ||
                  frame.sessionId == sessionId),
        )
        .take(limit)
        .toList();
  }

  Future<int> getUnsyncedOfflineFrameCount() {
    return isar.offlineBufferFrames.filter().syncedEqualTo(false).count();
  }

  Future<void> markOfflineFramesSynced(List<Id> ids) async {
    if (ids.isEmpty) return;
    await isar.writeTxn(() async {
      final frames = await isar.offlineBufferFrames.getAll(ids);
      for (final frame in frames.whereType<OfflineBufferFrame>()) {
        frame.synced = true;
      }
      await isar.offlineBufferFrames.putAll(
        frames.whereType<OfflineBufferFrame>().toList(),
      );
    });
  }

  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.ecgSessions.clear();
      await isar.anomalyClips.clear();
      await isar.securityAuditLogs.clear();
      await isar.connectionQualityLogs.clear();
      await isar.offlineBufferFrames.clear();
      await isar.userBaselines.clear();
      await isar.consentRecords.clear();
      await isar.deviceBindings.clear();
    });
  }
}

// 3. The Riverpod provider for the StorageService
final storageServiceProvider = Provider<StorageService>((ref) {
  final isar = ref.watch(isarProvider);
  return StorageService(isar);
});

// 4. FutureProviders for UI consumption (NOT autoDispose to prevent
// _dependents.isEmpty crash when invalidate() races with navigation)
final sessionsListProvider = FutureProvider<List<EcgSession>>((ref) {
  final service = ref.watch(storageServiceProvider);
  return service.getAllSessions();
});

final anomalyClipsListProvider = FutureProvider<List<AnomalyClip>>((ref) {
  final service = ref.watch(storageServiceProvider);
  return service.getAllAnomalyClips();
});

final securityAuditLogsProvider = FutureProvider<List<SecurityAuditLog>>((ref) {
  final service = ref.watch(storageServiceProvider);
  return service.getSecurityAuditLogs();
});

final userBaselineProvider = FutureProvider<UserBaseline?>((ref) {
  final service = ref.watch(storageServiceProvider);
  return service.getUserBaseline();
});

final consentRecordProvider = FutureProvider<ConsentRecord?>((ref) {
  final service = ref.watch(storageServiceProvider);
  return service.getConsentRecord();
});

final deviceBindingProvider = FutureProvider<DeviceBinding?>((ref) {
  final service = ref.watch(storageServiceProvider);
  return service.getDeviceBinding();
});

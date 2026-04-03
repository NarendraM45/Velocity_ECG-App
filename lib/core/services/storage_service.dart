import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../models/ecg_session.dart';
import '../../features/anomaly/models/anomaly_clip.dart';

// 1. The root database instance provider. Initialized synchronously in main.dart
final isarProvider = Provider<Isar>((ref) => throw UnimplementedError("isar initialized in main.dart"));

// 2. The service wrapper for clean architecture
class StorageService {
  final Isar isar;

  StorageService(this.isar);

  Future<void> saveSession(EcgSession session) async {
    await isar.writeTxn(() async {
      await isar.ecgSessions.put(session);
    });
  }

  Future<List<EcgSession>> getAllSessions() async {
    return isar.ecgSessions.where().sortByStartTimeDesc().findAll();
  }

  Future<List<AnomalyClip>> getAllAnomalyClips() async {
    return isar.anomalyClips.where().sortByTimestampDesc().findAll();
  }

  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.ecgSessions.clear();
      await isar.anomalyClips.clear();
    });
  }
}

// 3. The Riverpod provider for the StorageService
final storageServiceProvider = Provider<StorageService>((ref) {
  final isar = ref.watch(isarProvider);
  return StorageService(isar);
});

// 4. FutureProviders specifically for UI consumption
final sessionsListProvider = FutureProvider.autoDispose<List<EcgSession>>((ref) {
  final service = ref.watch(storageServiceProvider);
  return service.getAllSessions();
});

final anomalyClipsListProvider = FutureProvider.autoDispose<List<AnomalyClip>>((ref) {
  final service = ref.watch(storageServiceProvider);
  return service.getAllAnomalyClips();
});

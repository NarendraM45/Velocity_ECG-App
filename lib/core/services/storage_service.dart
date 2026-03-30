import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../models/ecg_session.dart';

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

  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.ecgSessions.clear();
    });
  }
}

// 3. The Riverpod provider for the StorageService
final storageServiceProvider = Provider<StorageService>((ref) {
  final isar = ref.watch(isarProvider);
  return StorageService(isar);
});

// 4. A FutureProvider specifically for UI consumption of the sessions list
final sessionsListProvider = FutureProvider.autoDispose<List<EcgSession>>((ref) {
  final service = ref.watch(storageServiceProvider);
  return service.getAllSessions();
});

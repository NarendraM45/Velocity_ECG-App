// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/models/ecg_annotation.dart';
import '../../../core/services/storage_service.dart';

class EcgAnnotationService {
  final Isar _isar;

  EcgAnnotationService(this._isar);

  Future<void> addAnnotation({
    required String deviceId,
    required DateTime timestamp,
    required int bufferIndex,
    required String note,
  }) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) return;

    final ann = EcgAnnotation()
      ..deviceId = deviceId
      ..timestamp = timestamp.toUtc()
      ..bufferIndex = bufferIndex
      ..note = trimmed;

    await _isar.writeTxn(() async {
      await _isar.ecgAnnotations.put(ann);
    });
  }

  Stream<List<EcgAnnotation>> watchRecentAnnotations({
    required String deviceId,
    required DateTime since,
    int limit = 50,
  }) {
    final query = _isar.ecgAnnotations
        .filter()
        .deviceIdEqualTo(deviceId)
        .timestampGreaterThan(since.toUtc())
        .sortByTimestampDesc()
        .build();

    // watch(fireImmediately:true) returns Stream<List<EcgAnnotation>>
    return query.watch(fireImmediately: true).map((items) {
      if (items.length <= limit) return items;
      return items.take(limit).toList(growable: false);
    });
  }
}

final ecgAnnotationServiceProvider = Provider<EcgAnnotationService>((ref) {
  final isar = ref.watch(isarProvider);
  return EcgAnnotationService(isar);
});


import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/ecg_annotation.dart';
import '../services/ecg_annotation_service.dart';

final ecgRecentAnnotationsProvider = StreamProvider.autoDispose
    .family<List<EcgAnnotation>, String>((ref, deviceId) {
  final svc = ref.watch(ecgAnnotationServiceProvider);
  final since = DateTime.now().toUtc().subtract(const Duration(minutes: 15));
  return svc.watchRecentAnnotations(deviceId: deviceId, since: since);
});


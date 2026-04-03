import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/services/mqtt_service.dart';
import '../../../core/services/storage_service.dart';
import '../models/anomaly_clip.dart';

final anomalyCaptureServiceProvider = Provider<AnomalyCaptureService>((ref) {
  final service = AnomalyCaptureService(ref);

  // Monitor vitals stream to maintain a rolling buffer
  final vitalsSub = ref.read(vitalsStreamProvider.stream).listen((frame) {
    service._addVitalFrame(frame.rawValue.toDouble(), frame.bpm);
  });

  // Monitor ML stream for trigger events
  final mlSub = ref.read(mlStreamProvider.stream).listen((mlResult) {
    if (mlResult.arrhythmia != 'Normal') {
      service._handleAnomalyTrigger(mlResult.arrhythmia);
    }
  });

  ref.onDispose(() {
    vitalsSub.cancel();
    mlSub.cancel();
  });

  return service;
});

class AnomalyCaptureService {
  final Ref ref;

  static const int _bufferSize = 300; // ~10 seconds of telemetry buffer
  final List<double> _ecgBuffer = [];
  int _latestBpm = 0;

  DateTime? _lastCaptureTime;

  AnomalyCaptureService(this.ref);

  void _addVitalFrame(double ecg, int bpm) {
    _latestBpm = bpm;
    _ecgBuffer.add(ecg);
    if (_ecgBuffer.length > _bufferSize) {
      _ecgBuffer.removeAt(0);
    }
  }

  void _handleAnomalyTrigger(String anomalyType) async {
    final now = DateTime.now();

    // Prevent clip spamming: Wait at least 15 seconds between clips
    if (_lastCaptureTime != null && now.difference(_lastCaptureTime!).inSeconds < 15) {
      return;
    }

    _lastCaptureTime = now;

    // Snapshot the current buffer
    final clipData = List<double>.from(_ecgBuffer);

    final clip = AnomalyClip()
      ..timestamp = now
      ..anomalyType = anomalyType
      ..peakBpm = _latestBpm
      ..ecgData = clipData;

    // Save to local DB
    final isar = ref.read(isarProvider);
    await isar.writeTxn(() async {
      await isar.anomalyClips.put(clip);
    });
  }
}

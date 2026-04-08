// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/vitals_frame.dart';
import '../core/providers/mqtt_provider.dart';
import '../core/services/mqtt_service.dart';
import '../core/services/storage_service.dart';
import '../models/offline_buffer_frame.dart';
import '../providers/app_state_providers.dart';

class OfflineBufferService {
  OfflineBufferService(this.ref) {
    _listenToConnectionState();
  }

  final Ref ref;
  StreamSubscription<VitalsFrame>? _vitalsSubscription;

  void _listenToConnectionState() {
    ref.listen<ConnectivityStatusState>(
      mqttStatusProvider,
      (previous, next) {
        final offline = next.connectionState == MqttConnectionState.disconnected ||
            next.connectionState == MqttConnectionState.reconnecting;
        ref.read(offlineBufferActiveProvider.notifier).state = offline;
        if (!offline) {
          unawaited(syncBufferedFrames());
        }
      },
      fireImmediately: true,
    );
  }

  void bindToStream() {
    _vitalsSubscription?.cancel();
    _vitalsSubscription =
        ref.read(mqttServiceProvider.notifier).vitalsStream.listen(_handleFrame);
  }

  Future<void> _handleFrame(VitalsFrame frame) async {
    final offline = ref.read(offlineBufferActiveProvider);
    if (!offline) return;

    final sessionId = ref.read(currentSessionIdProvider) ??
        'offline_${DateTime.now().millisecondsSinceEpoch}';
    ref.read(currentSessionIdProvider.notifier).state = sessionId;

    final offlineFrame = OfflineBufferFrame()
      ..sessionId = sessionId
      ..timestampMs = frame.timestampMs
      ..rawPoints = [frame.rawValue.toDouble()]
      ..bpm = frame.bpm
      ..synced = false;
    await ref.read(storageServiceProvider).saveOfflineBufferFrame(offlineFrame);
    final count = await ref.read(storageServiceProvider).getUnsyncedOfflineFrameCount();
    ref.read(bufferedFramesCountProvider.notifier).state = count;
  }

  Future<void> syncBufferedFrames() async {
    final service = ref.read(storageServiceProvider);
    final mqtt = ref.read(mqttServiceProvider.notifier);
    final sessionId = ref.read(currentSessionIdProvider);
    final frames = await service.getUnsyncedOfflineFrames(sessionId: sessionId);
    if (frames.isEmpty) return;

    for (var index = 0; index < frames.length; index += 50) {
      final batch = frames.skip(index).take(50).toList();
      for (final frame in batch) {
        mqtt.publishJson(
          topic: 'ecg/buffered/${frame.sessionId}',
          payload: {
            'timestamp_ms': frame.timestampMs,
            'bpm': frame.bpm,
            'raw_points': frame.rawPoints,
          },
        );
      }
      await service.markOfflineFramesSynced(batch.map((frame) => frame.id).toList());
    }

    final count = await service.getUnsyncedOfflineFrameCount();
    ref.read(bufferedFramesCountProvider.notifier).state = count;
  }

  void dispose() {
    _vitalsSubscription?.cancel();
  }
}

final offlineBufferServiceProvider = Provider<OfflineBufferService>((ref) {
  final service = OfflineBufferService(ref);
  service.bindToStream();
  ref.onDispose(service.dispose);
  return service;
});

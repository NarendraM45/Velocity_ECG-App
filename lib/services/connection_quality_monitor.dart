// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/services/storage_service.dart';
import '../models/connection_quality_log.dart';
import '../providers/app_state_providers.dart';

class ConnectionQualityMonitor extends AsyncNotifier<ConnectionQualityState> {
  final List<double> _latencySamples = <double>[];
  final List<bool> _messageWindow = <bool>[];
  DateTime? _throughputWindowStartedAt;
  int _messageCountInWindow = 0;
  Timer? _snapshotTimer;

  @override
  Future<ConnectionQualityState> build() async {
    _snapshotTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      unawaited(_persistSnapshot());
    });
    ref.onDispose(() => _snapshotTimer?.cancel());
    return const ConnectionQualityState();
  }

  void recordLatency(double latencyMs) {
    _latencySamples.add(latencyMs);
    if (_latencySamples.length > 20) {
      _latencySamples.removeAt(0);
    }
    _emit();
  }

  void recordMessage({required bool received}) {
    _messageWindow.add(received);
    if (_messageWindow.length > 100) {
      _messageWindow.removeAt(0);
    }

    _throughputWindowStartedAt ??= DateTime.now();
    _messageCountInWindow += 1;
    if (DateTime.now().difference(_throughputWindowStartedAt!) >
        const Duration(seconds: 5)) {
      _throughputWindowStartedAt = DateTime.now();
      _messageCountInWindow = received ? 1 : 0;
    }
    _emit();
  }

  void _emit() {
    final latency = _latencySamples.isEmpty
        ? 0.0
        : (_latencySamples.reduce((a, b) => a + b) / _latencySamples.length)
            .toDouble();
    final jitter = _standardDeviation(_latencySamples);
    final expected = _messageWindow.length;
    final receivedCount = _messageWindow.where((value) => value).length;
    final lossRate = expected == 0
        ? 0.0
        : (((expected - receivedCount) / expected) * 100).toDouble();

    final startedAt = _throughputWindowStartedAt ?? DateTime.now();
    final elapsed =
        max(DateTime.now().difference(startedAt).inMilliseconds / 1000, 1)
            .toDouble();
    final throughput = (_messageCountInWindow / elapsed).toDouble();
    final score = (100 - (lossRate * 2) - (jitter / 5) - (latency / 10))
        .clamp(0, 100)
        .toDouble();

    final next = ConnectionQualityState(
      latencyMs: latency,
      jitterMs: jitter,
      packetLossPercent: lossRate,
      throughputPerSecond: throughput,
      qualityScore: score,
    );
    state = AsyncData(next);
    ref.read(connectionQualityStateProvider.notifier).state = next;
  }

  double _standardDeviation(List<double> samples) {
    if (samples.length < 2) return 0;
    final mean = samples.reduce((a, b) => a + b) / samples.length;
    final variance = samples
            .map((sample) => pow(sample - mean, 2))
            .reduce((a, b) => a + b)
            .toDouble() /
        samples.length;
    return sqrt(variance).toDouble();
  }

  Future<void> _persistSnapshot() async {
    final current = state.valueOrNull;
    if (current == null) return;
    final log = ConnectionQualityLog()
      ..timestamp = DateTime.now().toUtc()
      ..latencyMs = current.latencyMs
      ..jitterMs = current.jitterMs
      ..packetLossPercent = current.packetLossPercent
      ..throughputPerSecond = current.throughputPerSecond
      ..qualityScore = current.qualityScore;
    await ref.read(storageServiceProvider).saveConnectionQualityLog(log);
  }
}

final connectionQualityMonitorProvider =
    AsyncNotifierProvider<ConnectionQualityMonitor, ConnectionQualityState>(
  ConnectionQualityMonitor.new,
);

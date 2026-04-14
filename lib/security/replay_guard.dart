// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/security_audit_log.dart';
import '../providers/app_state_providers.dart';
import 'security_audit_service.dart';

class ReplayAttackDetectedEvent {
  ReplayAttackDetectedEvent({
    required this.reason,
    required this.topic,
    required this.timestamp,
  });

  final String reason;
  final String topic;
  final DateTime timestamp;
}

class ReplayGuard {
  ReplayGuard(this.ref);

  final Ref ref;
  final Queue<String> _nonceQueue = Queue<String>();
  final Set<String> _seenNonces = <String>{};
  final StreamController<ReplayAttackDetectedEvent> _events =
      StreamController<ReplayAttackDetectedEvent>.broadcast();

  Stream<ReplayAttackDetectedEvent> get events => _events.stream;

  Future<bool> validate({
    required String topic,
    required Map<String, dynamic> message,
  }) async {
    final nonce = (message['nonce'] as String?) ?? message['seq']?.toString();
    final timestampMs = (message['timestamp_ms'] as num?)?.toInt() ?? (message['server_ts'] as num?)?.toInt();
    if (nonce == null || nonce.isEmpty || timestampMs == null) {
      await _reject(topic, 'missing nonce/timestamp');
      return false;
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if ((nowMs - timestampMs).abs() > 60000) {
      await _reject(topic, 'timestamp outside 60 second window');
      return false;
    }

    if (_seenNonces.contains(nonce)) {
      await _reject(topic, 'duplicate nonce');
      return false;
    }

    _seenNonces.add(nonce);
    _nonceQueue.addLast(nonce);
    while (_nonceQueue.length > 1000) {
      final evicted = _nonceQueue.removeFirst();
      _seenNonces.remove(evicted);
    }
    ref.read(replayGuardActiveProvider.notifier).state = true;
    return true;
  }

  Future<void> _reject(String topic, String reason) async {
    ref.read(blockedPacketsProvider.notifier).state++;
    final event = ReplayAttackDetectedEvent(
      reason: reason,
      topic: topic,
      timestamp: DateTime.now().toUtc(),
    );
    await ref.read(securityAuditServiceProvider).log(
      eventType: 'REPLAY_BLOCKED',
      severity: SecuritySeverity.warn,
      description: 'Replay guard blocked a packet: $reason.',
      metadata: {
        'topic': topic,
        'reason': reason,
      },
    );
    _events.add(event);
  }

  void dispose() {
    _events.close();
  }
}

final replayGuardProvider = Provider<ReplayGuard>((ref) {
  final guard = ReplayGuard(ref);
  ref.onDispose(guard.dispose);
  return guard;
});

final replayAttackEventsProvider =
    StreamProvider<ReplayAttackDetectedEvent>((ref) {
  return ref.watch(replayGuardProvider).events;
});

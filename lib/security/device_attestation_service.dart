// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:pointycastle/export.dart';

import '../core/services/storage_service.dart';
import '../models/device_binding.dart';
import '../models/security_audit_log.dart';
import '../providers/app_state_providers.dart';
import 'security_audit_service.dart';

class DeviceAttestationService {
  DeviceAttestationService(this.ref);

  final Ref ref;
  final Map<String, _PendingAttestation> _pending = <String, _PendingAttestation>{};

  Future<bool> verifyDevice({
    required MqttServerClient client,
    required String deviceId,
  }) async {
    final binding = await _loadOrCreateBinding(deviceId);
    final challenge = _generateChallenge();
    final topic = 'ecg/attestation/$deviceId';
    final completer = Completer<bool>();
    _pending[deviceId]?.timer.cancel();
    _pending[deviceId] = _PendingAttestation(
      challenge: challenge,
      binding: binding,
      completer: completer,
      timer: Timer(const Duration(seconds: 3), () async {
        if (completer.isCompleted) return;
        ref.read(deviceAttestedProvider.notifier).state = false;
        ref.read(deviceAttestationErrorProvider.notifier).state =
            'ESP32 attestation timeout. Connection blocked.';
        await ref.read(securityAuditServiceProvider).log(
          eventType: 'ATTESTATION_FAIL',
          severity: SecuritySeverity.critical,
          description: 'Device attestation timed out.',
          metadata: {'deviceId': deviceId},
        );
        completer.complete(false);
      }),
    );

    client.subscribe(topic, MqttQos.atLeastOnce);
    final builder = MqttClientPayloadBuilder()
      ..addString(jsonEncode(<String, dynamic>{
        'challenge': base64Encode(challenge),
        'timestamp_ms': DateTime.now().millisecondsSinceEpoch,
      }));
    client.publishMessage(
      'ecg/challenge/$deviceId',
      MqttQos.atLeastOnce,
      builder.payload!,
    );

    return completer.future;
  }

  Future<bool> handleAttestationMessage({
    required String topic,
    required String payload,
  }) async {
    final deviceId = topic.split('/').last;
    final pending = _pending[deviceId];
    if (pending == null) {
      return false;
    }

    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final signature = base64Decode(data['hmac'] as String);
      final expected = _buildHmac(
        pending.binding,
        Uint8List.fromList(<int>[
          ...pending.challenge,
          ...utf8.encode(deviceId),
        ]),
      );

      final isValid = _constantTimeEquals(signature, expected);
      if (isValid) {
        pending.binding.lastAttestedAt = DateTime.now().toUtc();
        await ref.read(storageServiceProvider).saveDeviceBinding(pending.binding);
        ref.read(deviceAttestedProvider.notifier).state = true;
        ref.read(attestationDevelopmentModeProvider.notifier).state =
            !pending.binding.isProductionEfuseProvisioned;
        ref.read(deviceAttestationErrorProvider.notifier).state = null;
        await ref.read(securityAuditServiceProvider).log(
          eventType: 'ATTESTATION_PASS',
          severity: SecuritySeverity.info,
          description: 'ESP32 hardware attestation verified.',
          metadata: {'deviceId': deviceId},
        );
      } else {
        ref.read(deviceAttestedProvider.notifier).state = false;
        ref.read(deviceAttestationErrorProvider.notifier).state =
            'Unverified device responded to challenge.';
        await ref.read(securityAuditServiceProvider).log(
          eventType: 'ATTESTATION_FAIL',
          severity: SecuritySeverity.critical,
          description: 'ESP32 attestation signature mismatch.',
          metadata: {'deviceId': deviceId},
        );
      }

      pending.timer.cancel();
      pending.completer.complete(isValid);
      _pending.remove(deviceId);
      return isValid;
    } catch (_) {
      pending.timer.cancel();
      pending.completer.complete(false);
      _pending.remove(deviceId);
      ref.read(deviceAttestationErrorProvider.notifier).state =
          'Malformed attestation payload blocked.';
      await ref.read(securityAuditServiceProvider).log(
        eventType: 'ATTESTATION_FAIL',
        severity: SecuritySeverity.critical,
        description: 'Malformed attestation payload received.',
        metadata: {'topic': topic},
      );
      return false;
    }
  }

  Future<DeviceBinding> _loadOrCreateBinding(String deviceId) async {
    final storage = ref.read(storageServiceProvider);
    final existing = await storage.getDeviceBinding(deviceId: deviceId);
    if (existing != null) {
      return existing;
    }

    final random = Random.secure();
    final secret = Uint8List.fromList(List<int>.generate(32, (_) => random.nextInt(256)));
    final binding = DeviceBinding()
      ..deviceId = deviceId
      ..displayName = deviceId
      ..attestationSecretBase64 = base64Encode(secret)
      ..isProductionEfuseProvisioned = false;
    await storage.saveDeviceBinding(binding);
    return binding;
  }

  Uint8List _generateChallenge() {
    final random = Random.secure();
    return Uint8List.fromList(List<int>.generate(32, (_) => random.nextInt(256)));
  }

  Uint8List _buildHmac(DeviceBinding binding, Uint8List input) {
    final mac = HMac(SHA256Digest(), 64)
      ..init(KeyParameter(base64Decode(binding.attestationSecretBase64)));
    mac.update(input, 0, input.length);
    final output = Uint8List(mac.macSize);
    mac.doFinal(output, 0);
    return output;
  }

  bool _constantTimeEquals(Uint8List left, Uint8List right) {
    if (left.length != right.length) {
      return false;
    }
    var diff = 0;
    for (var index = 0; index < left.length; index++) {
      diff |= left[index] ^ right[index];
    }
    return diff == 0;
  }
}

class _PendingAttestation {
  _PendingAttestation({
    required this.challenge,
    required this.binding,
    required this.completer,
    required this.timer,
  });

  final Uint8List challenge;
  final DeviceBinding binding;
  final Completer<bool> completer;
  final Timer timer;
}

final deviceAttestationErrorProvider = StateProvider<String?>((ref) => null);

final deviceAttestationServiceProvider = Provider<DeviceAttestationService>((ref) {
  return DeviceAttestationService(ref);
});

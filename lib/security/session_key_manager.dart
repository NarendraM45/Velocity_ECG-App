// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pointycastle/export.dart';

import '../models/device_binding.dart';
import '../models/security_audit_log.dart';
import '../providers/app_state_providers.dart';
import 'security_audit_service.dart';

class SessionKeyManager {
  SessionKeyManager(this.ref);

  final Ref ref;
  Uint8List? _currentSessionKey;
  Timer? _rotationTimer;

  Uint8List? get currentSessionKey => _currentSessionKey;

  void start(DeviceBinding? binding) {
    _rotationTimer?.cancel();
    _rotationTimer = Timer.periodic(
      const Duration(minutes: 30),
      (_) => rotateKey(binding: binding),
    );
  }

  Future<void> rotateKey({DeviceBinding? binding}) async {
    final now = DateTime.now().toUtc();
    final deviceBoundKey = _resolveDeviceBoundKey(binding);
    _currentSessionKey = _deriveSessionKey(
      deviceBoundKey: deviceBoundKey,
      salt: Uint8List.fromList(utf8.encode(now.millisecondsSinceEpoch.toString())),
      info: Uint8List.fromList(utf8.encode('ecg-suas-session')),
      length: 32,
    );
    ref.read(sessionKeyStartedAtProvider.notifier).state = now;
    await ref.read(securityAuditServiceProvider).log(
      eventType: 'KEY_ROTATION',
      severity: SecuritySeverity.info,
      description: 'Ephemeral AES session key rotated.',
      metadata: {
        'deviceId': binding?.deviceId,
        'rotatedAt': now.toIso8601String(),
      },
    );
  }

  Uint8List _resolveDeviceBoundKey(DeviceBinding? binding) {
    if (binding != null && binding.attestationSecretBase64.isNotEmpty) {
      return Uint8List.fromList(base64Decode(binding.attestationSecretBase64));
    }

    final random = Random.secure();
    return Uint8List.fromList(List<int>.generate(32, (_) => random.nextInt(256)));
  }

  Uint8List _deriveSessionKey({
    required Uint8List deviceBoundKey,
    required Uint8List salt,
    required Uint8List info,
    required int length,
  }) {
    final extractMac = HMac(SHA256Digest(), 64)..init(KeyParameter(salt));
    final prk = Uint8List(extractMac.macSize);
    extractMac.update(deviceBoundKey, 0, deviceBoundKey.length);
    extractMac.doFinal(prk, 0);

    final output = BytesBuilder(copy: false);
    Uint8List previous = Uint8List(0);
    var blockIndex = 1;

    while (output.length < length) {
      final expandMac = HMac(SHA256Digest(), 64)..init(KeyParameter(prk));
      if (previous.isNotEmpty) {
        expandMac.update(previous, 0, previous.length);
      }
      expandMac.update(info, 0, info.length);
      expandMac.update(Uint8List.fromList([blockIndex]), 0, 1);
      previous = Uint8List(expandMac.macSize);
      expandMac.doFinal(previous, 0);
      output.add(previous);
      blockIndex += 1;
    }

    return Uint8List.fromList(output.toBytes().sublist(0, length));
  }

  void dispose() {
    _rotationTimer?.cancel();
    _currentSessionKey = null;
  }
}

final sessionKeyManagerProvider = Provider<SessionKeyManager>((ref) {
  final manager = SessionKeyManager(ref);
  ref.onDispose(manager.dispose);
  return manager;
});

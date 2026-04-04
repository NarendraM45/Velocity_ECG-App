import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../models/security_audit_log.dart';
import '../../providers/app_state_providers.dart';
import '../../security/security_audit_service.dart';

enum BiometricResult { success, failure, notAvailable, notEnrolled }

class BiometricService {
  BiometricService(this.ref);

  final Ref ref;
  final LocalAuthentication _auth = LocalAuthentication();

  Future<BiometricResult> authenticate({required String reason}) async {
    final canCheck = await _auth.canCheckBiometrics;
    final available = await _auth.getAvailableBiometrics();

    if (!canCheck && available.isEmpty) {
      await ref.read(securityAuditServiceProvider).log(
        eventType: 'BIOMETRIC_FAIL',
        severity: SecuritySeverity.warn,
        description: 'Strong biometrics unavailable on this device.',
      );
      return BiometricResult.notAvailable;
    }

    if (available.isEmpty) {
      await ref.read(securityAuditServiceProvider).log(
        eventType: 'BIOMETRIC_FAIL',
        severity: SecuritySeverity.warn,
        description: 'No biometrics are enrolled on this device.',
      );
      return BiometricResult.notEnrolled;
    }

    final hasStrong = available.contains(BiometricType.strong);
    try {
      final didAuthenticate = await _auth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          biometricOnly: hasStrong,
          stickyAuth: true,
        ),
      );

      if (didAuthenticate) {
        ref.read(biometricAuthTimestampProvider.notifier).state =
            DateTime.now().toUtc();
        await ref.read(securityAuditServiceProvider).log(
          eventType: 'BIOMETRIC_AUTH',
          severity: SecuritySeverity.info,
          description: hasStrong
              ? 'Strong biometric authentication succeeded.'
              : 'Device credential fallback used because strong biometrics are unavailable.',
        );
        return BiometricResult.success;
      }
    } catch (_) {
      await ref.read(securityAuditServiceProvider).log(
        eventType: 'BIOMETRIC_FAIL',
        severity: SecuritySeverity.warn,
        description: 'Biometric authentication failed or was cancelled.',
      );
    }

    return BiometricResult.failure;
  }
}

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService(ref);
});

class BiometricGuard {
  static Future<bool> protect(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action, {
    String reason = 'Authenticate to continue.',
  }) async {
    final enabled = ref.read(biometricLockEnabledProvider);
    if (!enabled) {
      await action();
      return true;
    }

    final result = await ref.read(biometricServiceProvider).authenticate(
          reason: reason,
        );
    if (result == BiometricResult.success) {
      await action();
      return true;
    }

    return false;
  }
}

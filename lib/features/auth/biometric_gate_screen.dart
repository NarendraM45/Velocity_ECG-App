import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/app_state_providers.dart';
import '../../shared/theme/app_theme.dart';
import '../../widgets/hud_toast.dart';
import 'biometric_service.dart';

class BiometricGateScreen extends ConsumerStatefulWidget {
  const BiometricGateScreen({super.key});

  @override
  ConsumerState<BiometricGateScreen> createState() => _BiometricGateScreenState();
}

class _BiometricGateScreenState extends ConsumerState<BiometricGateScreen> {
  bool _busy = false;
  String _status = 'Authenticate to access ECG-SUAS';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
  }

  Future<void> _authenticate() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = 'Waiting for biometric confirmation...';
    });

    BiometricResult result = BiometricResult.failure;
    try {
      result = await ref.read(biometricServiceProvider).authenticate(
            reason: 'Authenticate to access ECG-SUAS',
          );
    } catch (e) {
      result = BiometricResult.failure;
    }
    
    if (!mounted) return;

    setState(() {
      _busy = false;
    });

    switch (result) {
      case BiometricResult.success:
        final router = GoRouter.of(context);
        final from = GoRouterState.of(context).uri.queryParameters['from'];
        router.go(from?.isNotEmpty == true ? from! : '/monitor');
        break;
      case BiometricResult.notEnrolled:
        setState(() {
          _status = 'No biometrics enrolled. Open device settings to continue.';
        });
        break;
      case BiometricResult.notAvailable:
        setState(() {
          _status = 'Strong biometrics unavailable. Device PIN/pattern was used.';
        });
        HudToast.show(
          context,
          message: 'Strong biometrics unavailable - PIN used',
          type: HudToastType.warning,
        );
        break;
      case BiometricResult.failure:
        setState(() {
          _status = 'Authentication failed or canceled. Try again.';
        });
        break;
    }
  }

  Future<void> _openSettings() async {
    HudToast.show(
      context,
      message: 'Please open your Device Settings > Security to manage biometrics.',
      type: HudToastType.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(biometricLockEnabledProvider);

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  enabled ? Icons.fingerprint_rounded : Icons.lock_open_rounded,
                  size: 88,
                  color: AppTheme.primary,
                )
                    .animate(onPlay: (controller) => controller.repeat(reverse: true))
                    .scaleXY(begin: 0.96, end: 1.04, duration: 900.ms),
                const SizedBox(height: 24),
                const Text(
                  'Authenticate to access ECG-SUAS',
                  style: TextStyle(
                    fontFamily: 'RobotoMono',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: AppTheme.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  _status,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontFamily: 'RobotoMono',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                if (!_busy)
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _authenticate,
                          icon: const Icon(Icons.verified_user_rounded),
                          label: const Text('Retry Authentication'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _openSettings,
                          icon: const Icon(Icons.settings_outlined),
                          label: const Text('Open Biometric Settings'),
                        ),
                      ),
                    ],
                  )
                else
                  const CircularProgressIndicator(color: AppTheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/auth_provider.dart';
import '../providers/app_state_providers.dart';

class AppLifecycleObserver extends WidgetsBindingObserver {
  AppLifecycleObserver({
    required this.ref,
    required this.router,
  });

  final WidgetRef ref;
  final GoRouter router;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = DateTime.now().toUtc();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      ref.read(backgroundedAtProvider.notifier).state = now;
      return;
    }

    if (state == AppLifecycleState.resumed) {
      final authState = ref.read(authProvider);
      if (authState.status != AuthStatus.authenticated) {
        return;
      }

      final enabled = ref.read(biometricLockEnabledProvider);
      final backgroundedAt = ref.read(backgroundedAtProvider);
      if (!enabled || backgroundedAt == null) {
        return;
      }

      if (now.difference(backgroundedAt) > const Duration(minutes: 5)) {
        final location = router.routeInformationProvider.value.uri.toString();
        if (!location.startsWith('/biometric-gate')) {
          router.push('/biometric-gate?from=$location');
        }
      }
    }
  }
}

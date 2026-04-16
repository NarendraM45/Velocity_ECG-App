// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_state_providers.dart';
import '../core/services/mqtt_service.dart';
import '../core/providers/auth_provider.dart';

class AppLifecycleObserver extends WidgetsBindingObserver {
  AppLifecycleObserver({required this.ref});

  final WidgetRef ref;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = DateTime.now().toUtc();
    final mqttNotifier = ref.read(mqttServiceProvider.notifier);
    final isAuth = ref.read(authProvider).status == AuthStatus.authenticated;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      ref.read(backgroundedAtProvider.notifier).state = now;
      if (isAuth) {
        mqttNotifier.disconnect();
      }
    } else if (state == AppLifecycleState.resumed) {
      ref.read(backgroundedAtProvider.notifier).state = null;
      if (isAuth) {
        mqttNotifier.connect();
      }
    }
  }
}

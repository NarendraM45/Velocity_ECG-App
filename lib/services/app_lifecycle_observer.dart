import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_state_providers.dart';

class AppLifecycleObserver extends WidgetsBindingObserver {
  AppLifecycleObserver({required this.ref});

  final WidgetRef ref;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = DateTime.now().toUtc();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      ref.read(backgroundedAtProvider.notifier).state = now;
    }
  }
}

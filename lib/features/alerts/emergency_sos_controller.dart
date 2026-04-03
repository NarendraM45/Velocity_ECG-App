import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class EmergencySosEvent {
  final String deviceId;
  final int bpm;
  final DateTime triggeredAt;

  EmergencySosEvent({
    required this.deviceId,
    required this.bpm,
    required this.triggeredAt,
  });
}

class EmergencySosController extends AutoDisposeNotifier<EmergencySosEvent?> {
  Timer? _autoClear;

  @override
  EmergencySosEvent? build() {
    ref.onDispose(() => _autoClear?.cancel());
    return null;
  }

  void trigger(EmergencySosEvent event) {
    state = event;
    _autoClear?.cancel();
    // keep event sticky for a bit; overlay handles dismissal too
    _autoClear = Timer(const Duration(minutes: 10), () {
      if (state == event) state = null;
    });
  }

  void clear() {
    _autoClear?.cancel();
    state = null;
  }
}

final emergencySosControllerProvider =
    NotifierProvider.autoDispose<EmergencySosController, EmergencySosEvent?>(() {
  return EmergencySosController();
});

final sosDebugSimulationProvider = StateProvider<bool>((ref) => false);


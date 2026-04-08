// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:isar/isar.dart';

import '../../core/models/vitals_frame.dart';
import '../../core/services/mqtt_service.dart';
import '../../core/services/storage_service.dart';
import 'alert_threshold_model.dart';
import 'emergency_sos_controller.dart';

class AlertTriggeredEvent {
  final int bpm;
  final String reason; // e.g. "TACHYCARDIA" or "BRADYCARDIA"
  final DateTime timestamp;

  AlertTriggeredEvent(this.bpm, this.reason, this.timestamp);
}

// Global provider for the FlutterLocalNotificationsPlugin
final localNotificationsProvider = Provider<FlutterLocalNotificationsPlugin>((ref) {
  return FlutterLocalNotificationsPlugin();
});

// Provides the current active thresholds
final alertThresholdsProvider = StreamProvider<AlertThresholdModel>((ref) async* {
  final isar = ref.watch(isarProvider);
  // Yield the initial value
  final initial = await isar.alertThresholdModels.where().findFirst() ?? AlertThresholdModel();
  yield initial;
  // Yield changes
  yield* isar.alertThresholdModels.watchLazy().asyncMap((_) async {
    return await isar.alertThresholdModels.where().findFirst() ?? AlertThresholdModel();
  });
});

final alertEventStreamProvider = StreamProvider<AlertTriggeredEvent>((ref) {
  return ref.watch(alertServiceProvider).eventStream;
});

final alertServiceProvider = Provider<AlertService>((ref) {
  final service = AlertService(ref);
  
  // Safely listen directly to the underlying raw stream to avoid ProviderScope
  // re-evaluation bugs when the tree is unmounted. 
  final subscription = ref.read(mqttServiceProvider.notifier).vitalsStream.listen((frame) {
    service.checkThresholds(frame);
  });

  ref.onDispose(() {
    subscription.cancel();
    service.dispose();
  });

  return service;
});

class AlertService {
  final Ref ref;
  final _eventController = StreamController<AlertTriggeredEvent>.broadcast();

  // Throttling constraints
  DateTime? _lastAlertTime;

  // SOS persistence logic (>180 BPM for 30 seconds)
  DateTime? _sosHighStart;
  bool _sosTriggeredForIncident = false;

  AlertService(this.ref);

  Stream<AlertTriggeredEvent> get eventStream => _eventController.stream;

  void dispose() {
    _eventController.close();
  }

  Future<void> checkThresholds(VitalsFrame frame) async {
    // Safety check: if the stream invokes us after dispose, abort
    if (_eventController.isClosed) return;

    _checkEmergencySos(frame);

    final thresholds = await ref.read(alertThresholdsProvider.future).catchError((_) => AlertThresholdModel());
    final baseline = await ref.read(storageServiceProvider).getUserBaseline();

    String? alertReason;
    final lower = baseline?.isCalibrated == true
        ? (baseline!.restingHR * 0.8).round()
        : thresholds.lowerBpm;
    final upper = baseline?.isCalibrated == true
        ? (baseline!.restingHR * 1.2).round()
        : thresholds.upperBpm;

    if (frame.bpm > upper) {
      alertReason = "TACHYCARDIA";
    } else if (frame.bpm < lower && frame.bpm > 0) {
      alertReason = "BRADYCARDIA";
    }

    if (alertReason != null) {
      final now = DateTime.now();
      // Throttle alerts to max 1 every 5 seconds to avoid spam
      if (_lastAlertTime == null || now.difference(_lastAlertTime!).inSeconds > 5) {
        _lastAlertTime = now;
        _triggerAlert(frame.bpm, alertReason, thresholds);
      }
    }
  }

  void _checkEmergencySos(VitalsFrame frame) {
    final now = DateTime.now().toUtc();
    final isHigh = frame.bpm > 180;

    if (!isHigh) {
      _sosHighStart = null;
      _sosTriggeredForIncident = false;
      return;
    }

    _sosHighStart ??= now;
    final elapsed = now.difference(_sosHighStart!);
    if (!_sosTriggeredForIncident && elapsed >= const Duration(seconds: 30)) {
      _sosTriggeredForIncident = true;
      ref.read(emergencySosControllerProvider.notifier).trigger(
            EmergencySosEvent(
              deviceId: frame.deviceId,
              bpm: frame.bpm,
              triggeredAt: now,
            ),
          );
    }
  }

  Future<void> _triggerAlert(int bpm, String reason, AlertThresholdModel thresholds) async {
    if (thresholds.vibrationEnabled) {
      HapticFeedback.heavyImpact();
    }

    if (thresholds.notificationsEnabled) {
      final plugin = ref.read(localNotificationsProvider);
      const androidDetails = AndroidNotificationDetails(
        'medical_alerts',
        'Medical Alerts',
        channelDescription: 'Critical ECG and BPM alerts',
        importance: Importance.max,
        priority: Priority.high,
        color: Color(0xFFFF453A),
      );
      const details = NotificationDetails(android: androidDetails);
      plugin.show(
        DateTime.now().millisecond,
        'CRITICAL: $reason DETECTED',
        'BPM is currently $bpm. Please check telemetry immediately.',
        details,
      );
    }

    _eventController.add(AlertTriggeredEvent(bpm, reason, DateTime.now()));
  }

  Future<void> updateThresholds(AlertThresholdModel newConfig) async {
    final isar = ref.read(isarProvider);
    await isar.writeTxn(() async {
      await isar.alertThresholdModels.clear();
      await isar.alertThresholdModels.put(newConfig);
    });
  }

}

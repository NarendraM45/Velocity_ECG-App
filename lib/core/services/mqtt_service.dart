import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/vitals_frame.dart';
import '../models/ml_result.dart';
import '../models/seq_gap_event.dart';
import '../providers/security_provider.dart';
import '../providers/settings_provider.dart';
import 'mock_data_service.dart';

enum MqttConnectionState { disconnected, connecting, connected, reconnecting }

class MQTTService extends AsyncNotifier<MqttConnectionState> {
  MqttServerClient? _client;
  
  final _vitalsController = StreamController<VitalsFrame>.broadcast();
  final _mlController = StreamController<MLResult>.broadcast();
  final _statusController = StreamController<String>.broadcast();

  Stream<VitalsFrame> get vitalsStream => _vitalsController.stream;
  Stream<MLResult> get mlStream => _mlController.stream;
  Stream<String> get statusStream => _statusController.stream;

  Timer? _reconnectTimer;
  int _reconnectDelaySeconds = 1;
  static const int _maxReconnectDelay = 30;

  // Security & Latency tracking state
  int _lastSeq = -1;
  final List<int> _latencyBuffer = [];
  
  @override
  Future<MqttConnectionState> build() async {
    connect();
    return MqttConnectionState.disconnected;
  }

  Future<void> connect() async {
    if (state.value == MqttConnectionState.connected || state.value == MqttConnectionState.connecting) {
      return;
    }
    
    state = const AsyncValue.data(MqttConnectionState.connecting);

    final prefs = await SharedPreferences.getInstance();
    final broker = prefs.getString('mqtt_broker_ip') ?? '10.0.2.15';
    final port = prefs.getInt('mqtt_broker_port') ?? 1883;

    final randomId = "flutter_ecg_${Random().nextInt(999999).toString().padLeft(6, '0')}";
    _client = MqttServerClient.withPort(broker, randomId, port);
    
    _client!.logging(on: false);
    _client!.keepAlivePeriod = 20;
    _client!.autoReconnect = false; 
    _client!.onDisconnected = _onDisconnected;
    _client!.onConnected = _onConnected;

    final connMessage = MqttConnectMessage()
        .withClientIdentifier(randomId)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);
    
    _client!.connectionMessage = connMessage;

    try {
      debugPrint("Connecting to MQTT broker at $broker:$port...");
      await _client!.connect();
    } catch (e) {
      debugPrint("MQTT Connection Exception: $e");
      _client!.disconnect();
      _scheduleReconnect();
    }
  }

  void _onConnected() {
    debugPrint("MQTT Connected successfully.");
    state = const AsyncValue.data(MqttConnectionState.connected);
    
    _reconnectDelaySeconds = 1;
    _reconnectTimer?.cancel();

    _client!.subscribe("ecg/device/+/vitals", MqttQos.atMostOnce); 
    _client!.subscribe("ecg/device/+/ml", MqttQos.atMostOnce);     
    _client!.subscribe("ecg/device/+/status_relay", MqttQos.atLeastOnce); 

    _client!.updates!.listen(_onMessageReceived);
  }

  void _onDisconnected() {
    if (state.value == MqttConnectionState.disconnected) return; // Intentional force disconnect
    debugPrint("MQTT Disconnected.");
    state = const AsyncValue.data(MqttConnectionState.disconnected);
    _scheduleReconnect();
  }

  void forceDisconnect() {
    _reconnectTimer?.cancel();
    _client?.disconnect();
    state = const AsyncValue.data(MqttConnectionState.disconnected);
  }

  Future<void> reconnect() async {
    forceDisconnect();
    await Future.delayed(const Duration(milliseconds: 500));
    await connect();
  }

  void _scheduleReconnect() {
    state = const AsyncValue.data(MqttConnectionState.reconnecting);
    _reconnectTimer?.cancel();
    
    final jitter = (Random().nextDouble() * 1000) - 500;
    final delayMs = (_reconnectDelaySeconds * 1000) + jitter.toInt();

    debugPrint("Scheduling MQTT reconnect in ${delayMs}ms...");
    
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () {
      connect();
    });

    if (_reconnectDelaySeconds < _maxReconnectDelay) {
      _reconnectDelaySeconds = min(_reconnectDelaySeconds * 2, _maxReconnectDelay);
    }
  }

  void _onMessageReceived(List<MqttReceivedMessage<MqttMessage>> messages) {
    if (messages.isEmpty) return;
    
    final message = messages.first;
    final topic = message.topic;
    final payloadMessage = message.payload as MqttPublishMessage;
    final payloadString = MqttPublishPayload.bytesToStringAsString(payloadMessage.payload.message);

    try {
      final json = jsonDecode(payloadString) as Map<String, dynamic>;

      if (topic.endsWith('/vitals')) {
        final frame = VitalsFrame.fromJson(json);
        _processVitalsSecurityLayer(frame);
        _vitalsController.add(frame);
        
      } else if (topic.endsWith('/ml')) {
        final result = MLResult.fromJson(json);
        _mlController.add(result);
        
      } else if (topic.endsWith('/status_relay')) {
        _statusController.add(payloadString);
      }
      
    } catch (e) {
      debugPrint("Error parsing MQTT payload on $topic: $e");
    }
  }

  void _processVitalsSecurityLayer(VitalsFrame frame) {
    final currentBoundId = ref.read(boundDeviceIdProvider);

    if (currentBoundId == null) {
      ref.read(boundDeviceIdProvider.notifier).state = frame.deviceId;
      _lastSeq = frame.seq;
    } 
    else if (currentBoundId != frame.deviceId) {
      final warning = SeqGapEvent(
        deviceId: frame.deviceId,
        expectedSeq: -1,
        receivedSeq: frame.seq,
        reason: "DEVICE_MISMATCH",
        timestamp: DateTime.now(),
      );
      ref.read(seqGapEventProvider.notifier).state = warning;
      return; 
    }
    
    if (_lastSeq != -1) {
      final expected = _lastSeq + 1;
      if (frame.seq != expected) {
        final gap = (frame.seq - expected).abs();
        if (gap > 5) {
           final gapEvent = SeqGapEvent(
             deviceId: frame.deviceId,
             expectedSeq: expected,
             receivedSeq: frame.seq,
             reason: "SEQUENCE_GAP",
             timestamp: DateTime.now(),
           );
           
           ref.read(seqGapEventProvider.notifier).state = gapEvent;
           ref.read(seqGapCountProvider.notifier).state++;
        }
      }
    }
    _lastSeq = frame.seq;

    final lt = frame.totalLatency.inMilliseconds;
    _latencyBuffer.add(lt);
    if (_latencyBuffer.length > 20) {
      _latencyBuffer.removeAt(0);
    }
    final avgLatency = _latencyBuffer.reduce((a, b) => a + b) ~/ _latencyBuffer.length;
    ref.read(latencyMsProvider.notifier).state = avgLatency;
  }

  void resetBinding() {
    ref.read(boundDeviceIdProvider.notifier).state = null;
    ref.read(seqGapCountProvider.notifier).state = 0;
    _lastSeq = -1;
    _latencyBuffer.clear();
  }

  void disconnect() {
    _client?.disconnect();
    state = const AsyncValue.data(MqttConnectionState.disconnected);
  }
}

final mqttServiceProvider = AsyncNotifierProvider<MQTTService, MqttConnectionState>(() {
  return MQTTService();
});

// ── Mock Data Service Provider ────────────────────────────────────────────────
final mockDataServiceProvider = Provider<MockDataService>((ref) {
  final service = MockDataService();
  service.start();
  ref.onDispose(() => service.dispose());
  return service;
});

// ── Decoupled Stream Providers (switch between Mock and Live) ─────────────────
final vitalsStreamProvider = StreamProvider<VitalsFrame>((ref) {
  final useMock = ref.watch(useMockDataProvider);
  if (useMock) {
    return ref.watch(mockDataServiceProvider).vitalsStream;
  }
  return ref.watch(mqttServiceProvider.notifier).vitalsStream;
});

final mlStreamProvider = StreamProvider<MLResult>((ref) {
  final useMock = ref.watch(useMockDataProvider);
  if (useMock) {
    return ref.watch(mockDataServiceProvider).mlStream;
  }
  return ref.watch(mqttServiceProvider.notifier).mlStream;
});

final statusStreamProvider = StreamProvider<String>((ref) {
  return ref.watch(mqttServiceProvider.notifier).statusStream;
});


// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_state_providers.dart';
import '../services/mqtt_service.dart';
import 'security_provider.dart';
import 'settings_provider.dart';

class ConnectivityStatusState {
  final MqttConnectionState connectionState;
  final int latencyMs;
  final String activeCipher;
  final String brokerIp;
  final int brokerPort;
  final bool tlsVerified;

  ConnectivityStatusState({
    required this.connectionState,
    required this.latencyMs,
    required this.activeCipher,
    required this.brokerIp,
    required this.brokerPort,
    required this.tlsVerified,
  });
}

class ConnectivityStatusBarController extends Notifier<ConnectivityStatusState> {
  @override
  ConnectivityStatusState build() {
    // Watch relevant dependent providers to rebuild state automatically
    final mqttState = ref.watch(mqttServiceProvider).valueOrNull ?? MqttConnectionState.disconnected;
    final latency = ref.watch(latencyMsProvider);
    final brokerIp = ref.watch(mqttBrokerIpProvider);
    final brokerPort = ref.watch(mqttBrokerPortProvider);
    final tlsVerified = ref.watch(tlsVerifiedProvider);

    return ConnectivityStatusState(
      connectionState: mqttState,
      latencyMs: latency,
      activeCipher: 'AES-256-GCM + ASCON-128', // Currently fixed for phase 2
      brokerIp: brokerIp,
      brokerPort: brokerPort,
      tlsVerified: tlsVerified,
    );
  }
}

final mqttStatusProvider = NotifierProvider<ConnectivityStatusBarController, ConnectivityStatusState>(() {
  return ConnectivityStatusBarController();
});
